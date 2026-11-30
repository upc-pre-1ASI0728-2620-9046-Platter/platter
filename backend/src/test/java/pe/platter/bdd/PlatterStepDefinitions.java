package pe.platter.bdd;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import com.jayway.jsonpath.JsonPath;

import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;

public class PlatterStepDefinitions {

    @Autowired
    private MockMvc mvc;

    private String ownerToken;
    private String demoToken;
    private MvcResult lastResult;
    private String lastGlbPath;
    private String lastEtag;

    // ---- US20: Subscription & Payments ----

    @Given("a newly registered restaurant owner")
    public void aNewlyRegisteredRestaurantOwner() throws Exception {
        String email = "bdd-owner-" + UUID.randomUUID() + "@test.pe";
        MvcResult result = mvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"ownerName":"Rosa Perez","email":"%s","password":"secreto123",
                                 "restaurantName":"La Picantería BDD","address":"Lima"}""".formatted(email)))
                .andExpect(status().isCreated())
                .andReturn();
        ownerToken = JsonPath.read(body(result), "$.token");
        lastResult = result;
    }

    @When("the owner fetches their billing overview")
    public void theOwnerFetchesTheirBillingOverview() throws Exception {
        lastResult = mvc.perform(get("/api/v1/restaurant/billing")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + ownerToken))
                .andExpect(status().isOk())
                .andReturn();
    }

    @Then("the billing plan code is {string}")
    public void theBillingPlanCodeIs(String expectedPlan) {
        String actual = JsonPath.read(body(lastResult), "$.planCode");
        assertThat(actual).isEqualTo(expectedPlan);
    }

    @Then("no payment method is saved yet")
    public void noPaymentMethodIsSavedYet() {
        Object paymentMethod = JsonPath.read(body(lastResult), "$.paymentMethod");
        assertThat(paymentMethod).isNull();
    }

    @Then("the billing transaction history is empty")
    public void theBillingTransactionHistoryIsEmpty() {
        List<?> txs = JsonPath.read(body(lastResult), "$.transactions");
        assertThat(txs).isEmpty();
    }

    @When("the owner saves a payment method with holder {string}, card {string}, brand {string}, expMonth {int}, expYear {int}")
    public void theOwnerSavesAPaymentMethod(String holder, String card, String brand, int expMonth, int expYear)
            throws Exception {
        String payload = """
                {"holderName":"%s","cardNumber":"%s","brand":"%s","expMonth":%d,"expYear":%d}"""
                .formatted(holder, card, brand, expMonth, expYear);
        lastResult = mvc.perform(put("/api/v1/restaurant/billing/payment-method")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + ownerToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(payload))
                .andExpect(status().isOk())
                .andReturn();
    }

    @Then("the saved payment method has brand {string} and last4 {string}")
    public void theSavedPaymentMethodHasBrandAndLast4(String brand, String last4) {
        String json = body(lastResult);
        assertThat((String) JsonPath.read(json, "$.brand")).isEqualTo(brand);
        assertThat((String) JsonPath.read(json, "$.last4")).isEqualTo(last4);
    }

    @Then("the response does not expose the full card number {string}")
    public void theResponseDoesNotExposeTheFullCardNumber(String fullCard) {
        assertThat(body(lastResult)).doesNotContain(fullCard);
    }

    @When("the owner upgrades to plan {string} with holder {string}, card {string}, brand {string}, expMonth {int}, expYear {int}")
    public void theOwnerUpgradesToPlanWithCard(String planCode, String holder, String card, String brand,
            int expMonth, int expYear) throws Exception {
        String payload = """
                {"planCode":"%s","holderName":"%s","cardNumber":"%s","brand":"%s","expMonth":%d,"expYear":%d}"""
                .formatted(planCode, holder, card, brand, expMonth, expYear);
        lastResult = mvc.perform(put("/api/v1/restaurant/plan")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + ownerToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(payload))
                .andExpect(status().isOk())
                .andReturn();
    }

    @Then("the restaurant plan code is {string}")
    public void theRestaurantPlanCodeIs(String expectedPlan) {
        String actual = JsonPath.read(body(lastResult), "$.plan.code");
        assertThat(actual).isEqualTo(expectedPlan);
    }

    @Then("the billing payment method has brand {string} and last4 {string}")
    public void theBillingPaymentMethodHasBrandAndLast4(String brand, String last4) {
        String json = body(lastResult);
        assertThat((String) JsonPath.read(json, "$.paymentMethod.brand")).isEqualTo(brand);
        assertThat((String) JsonPath.read(json, "$.paymentMethod.last4")).isEqualTo(last4);
    }

    @Then("the billing transaction history has at least {int} {string} transaction for plan {string} with amount {double}")
    public void theBillingTransactionHistoryHasAtLeastTransaction(int minCount, String status, String planCode,
            double amount) {
        List<Map<String, Object>> txs = JsonPath.read(body(lastResult), "$.transactions");
        assertThat(txs.size()).isGreaterThanOrEqualTo(minCount);
        boolean match = txs.stream().anyMatch(tx ->
                status.equals(tx.get("status"))
                        && planCode.equals(tx.get("planCode"))
                        && Math.abs(((Number) tx.get("amountPen")).doubleValue() - amount) < 0.01);
        assertThat(match).isTrue();
    }

    // ---- T19.3: Analytics CSV Export ----

    @Given("the demo restaurant has logged QR scan, dish view, and AR launch events")
    public void theDemoRestaurantHasLoggedEvents() throws Exception {
        MvcResult tableRes = mvc.perform(get("/api/v1/public/tables/demo"))
                .andExpect(status().isOk())
                .andReturn();
        String restaurantId = JsonPath.read(body(tableRes), "$.restaurant.id");

        MvcResult menuRes = mvc.perform(get("/api/v1/public/restaurants/" + restaurantId + "/menu"))
                .andExpect(status().isOk())
                .andReturn();
        String dishId = JsonPath.read(body(menuRes), "$.categories[0].dishes[0].id");

        for (String eventBody : List.of(
                "{\"type\":\"QR_SCAN\",\"tableToken\":\"demo\"}",
                "{\"type\":\"DISH_VIEW\",\"tableToken\":\"demo\",\"dishId\":\"" + dishId + "\"}",
                "{\"type\":\"AR_LAUNCH\",\"tableToken\":\"demo\",\"dishId\":\"" + dishId + "\"}",
                "{\"type\":\"AR_SESSION_END\",\"dishId\":\"" + dishId + "\",\"durationSeconds\":15}")) {
            mvc.perform(post("/api/v1/public/events")
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(eventBody))
                    .andExpect(status().isAccepted());
        }

        MvcResult loginRes = mvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"email\":\"demo@platter.pe\",\"password\":\"demo12345\"}"))
                .andExpect(status().isOk())
                .andReturn();
        demoToken = JsonPath.read(body(loginRes), "$.token");
    }

    @When("the demo owner exports analytics CSV for {int} days")
    public void theDemoOwnerExportsAnalyticsCsv(int days) throws Exception {
        lastResult = mvc.perform(get("/api/v1/analytics/export.csv")
                        .param("days", String.valueOf(days))
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + demoToken))
                .andReturn();
    }

    @Then("the response content type starts with {string}")
    public void theResponseContentTypeStartsWith(String prefix) {
        assertThat(lastResult.getResponse().getContentType()).startsWith(prefix);
    }

    @Then("the response Content-Disposition header contains {string}")
    public void theResponseContentDispositionContains(String filename) {
        assertThat(lastResult.getResponse().getHeader(HttpHeaders.CONTENT_DISPOSITION)).contains(filename);
    }

    @Then("the CSV body contains header {string}")
    public void theCsvBodyContainsHeader(String header) {
        assertThat(body(lastResult)).startsWith(header);
    }

    @Then("the CSV body contains a {string} row and a {string} row")
    public void theCsvBodyContainsRows(String firstSection, String secondSection) {
        String csv = body(lastResult);
        assertThat(csv).contains("\n" + firstSection + ",");
        assertThat(csv).contains("\n" + secondSection + ",");
    }

    // ---- i18n, 3D Assets, and OpenAPI ----

    @When("an unauthenticated client requests {string} with no Accept-Language header")
    public void unauthenticatedClientRequestsNoLocale(String path) throws Exception {
        lastResult = mvc.perform(get(path)).andReturn();
    }

    @When("an unauthenticated client requests {string} with Accept-Language {string}")
    public void unauthenticatedClientRequestsWithLocale(String path, String locale) throws Exception {
        lastResult = mvc.perform(get(path).header(HttpHeaders.ACCEPT_LANGUAGE, locale)).andReturn();
    }

    @When("an unauthenticated client requests protected {string} with no Accept-Language header")
    public void unauthenticatedClientRequestsProtectedNoLocale(String path) throws Exception {
        lastResult = mvc.perform(get(path)).andReturn();
    }

    @When("an unauthenticated client requests protected {string} with Accept-Language {string}")
    public void unauthenticatedClientRequestsProtectedWithLocale(String path, String locale) throws Exception {
        lastResult = mvc.perform(get(path).header(HttpHeaders.ACCEPT_LANGUAGE, locale)).andReturn();
    }

    @Then("the response status is {int}")
    public void theResponseStatusIs(int statusCode) {
        assertThat(lastResult.getResponse().getStatus()).isEqualTo(statusCode);
    }

    @Then("allergen {string} has label {string}")
    public void allergenHasLabel(String code, String expectedLabel) {
        List<Map<String, String>> allergens = JsonPath.read(body(lastResult), "$");
        String actual = allergens.stream()
                .filter(a -> code.equals(a.get("code")))
                .map(a -> a.get("label"))
                .findFirst()
                .orElse(null);
        assertThat(actual).isEqualTo(expectedLabel);
    }

    @Then("the error message is {string}")
    public void theErrorMessageIs(String expectedMessage) {
        String actual = JsonPath.read(body(lastResult), "$.message");
        assertThat(actual).isEqualTo(expectedMessage);
    }

    @When("a client requests the first 3D model GLB asset")
    public void clientRequestsFirstGlbAsset() throws Exception {
        MvcResult models = mvc.perform(get("/api/v1/models"))
                .andExpect(status().isOk())
                .andReturn();
        String glbUrl = JsonPath.read(body(models), "$[0].glbUrl");
        lastGlbPath = glbUrl.substring(glbUrl.indexOf("/api/"));
        lastResult = mvc.perform(get(lastGlbPath)).andReturn();
        lastEtag = lastResult.getResponse().getHeader(HttpHeaders.ETAG);
    }

    @Then("the response header {string} is {string}")
    public void theResponseHeaderIs(String headerName, String expectedValue) {
        assertThat(lastResult.getResponse().getHeader(headerName)).isEqualTo(expectedValue);
    }

    @Then("the response header {string} is present")
    public void theResponseHeaderIsPresent(String headerName) {
        assertThat(lastResult.getResponse().getHeader(headerName)).isNotBlank();
    }

    @When("the client re-requests the same GLB asset with If-None-Match set to the ETag")
    public void clientReRequestsWithIfNoneMatch() throws Exception {
        lastResult = mvc.perform(get(lastGlbPath).header(HttpHeaders.IF_NONE_MATCH, lastEtag)).andReturn();
    }

    @When("a client requests OpenAPI docs at {string}")
    public void clientRequestsOpenApiDocs(String path) throws Exception {
        lastResult = mvc.perform(get(path)).andReturn();
    }

    @Then("the OpenAPI document lists path {string}")
    public void openApiDocumentListsPath(String path) {
        Map<String, Object> paths = JsonPath.read(body(lastResult), "$.paths");
        assertThat(paths).containsKey(path);
    }

    private static String body(MvcResult result) {
        return new String(result.getResponse().getContentAsByteArray(), StandardCharsets.UTF_8);
    }
}
