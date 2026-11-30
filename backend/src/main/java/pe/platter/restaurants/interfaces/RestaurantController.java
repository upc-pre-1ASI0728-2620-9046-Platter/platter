package pe.platter.restaurants.interfaces;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.Map;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import pe.platter.billing.application.BillingService;
import pe.platter.billing.domain.PaymentMethod;
import pe.platter.billing.domain.Plan;
import pe.platter.restaurants.application.RestaurantService;
import pe.platter.restaurants.interfaces.RestaurantResourceAssembler.RestaurantResource;
import pe.platter.shared.api.PlatterException;
import pe.platter.shared.security.CurrentOwner;

import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;

@Tag(name = "Restaurant & Plan", description = "Datos del restaurante del dueño autenticado y cambio de plan.")
@SecurityRequirement(name = "bearerAuth")
@RestController
@RequestMapping("/api/v1/restaurant")
class RestaurantController {

    private final RestaurantService restaurants;
    private final RestaurantResourceAssembler assembler;
    private final BillingService billing;

    RestaurantController(RestaurantService restaurants, RestaurantResourceAssembler assembler,
            BillingService billing) {
        this.restaurants = restaurants;
        this.assembler = assembler;
        this.billing = billing;
    }

    @GetMapping
    RestaurantResource get(CurrentOwner owner) {
        return assembler.toResource(owner.restaurantId());
    }

    @PutMapping
    RestaurantResource update(CurrentOwner owner, @Valid @RequestBody UpdateRestaurantRequest request) {
        restaurants.updateProfile(owner.restaurantId(), request.name().trim(), request.address(), request.logoUrl());
        return assembler.toResource(owner.restaurantId());
    }

    @PutMapping("/plan")
    RestaurantResource changePlan(CurrentOwner owner, @Valid @RequestBody ChangePlanRequest request) {
        PaymentMethod method = null;
        if (request.hasPaymentDetails()) {
            validatePaymentDetails(request);
            method = billing.savePaymentMethod(owner.restaurantId(), request.holderName(), request.cardNumber(),
                    request.brand(), request.expMonth(), request.expYear());
        } else {
            method = billing.getPaymentMethod(owner.restaurantId()).orElse(null);
        }

        restaurants.changePlan(owner.restaurantId(), request.planCode());

        if (request.planCode().priceSoles() != null
                && request.planCode().priceSoles().compareTo(BigDecimal.ZERO) > 0) {
            billing.recordSimulatedCharge(owner.restaurantId(), request.planCode(), method);
        }
        return assembler.toResource(owner.restaurantId());
    }

    private static void validatePaymentDetails(ChangePlanRequest request) {
        Map<String, String> errors = new LinkedHashMap<>();
        if (request.holderName() == null || request.holderName().isBlank()) {
            errors.put("holderName", "Required when updating payment method");
        }
        if (request.cardNumber() == null || request.cardNumber().isBlank()) {
            errors.put("cardNumber", "Required when updating payment method");
        }
        if (request.expMonth() == null) {
            errors.put("expMonth", "Required when updating payment method");
        }
        if (request.expYear() == null) {
            errors.put("expYear", "Required when updating payment method");
        }
        if (!errors.isEmpty()) {
            throw new PlatterException(HttpStatus.BAD_REQUEST, "VALIDATION_ERROR",
                    "Incomplete payment method details", errors);
        }
    }

    record UpdateRestaurantRequest(@NotBlank @Size(max = 120) String name, @Size(max = 255) String address,
            @Size(max = 500) String logoUrl) {
    }

    record ChangePlanRequest(
            @NotNull Plan planCode,
            @Size(max = 120) String holderName,
            @Size(max = 32) String cardNumber,
            @Size(max = 30) String brand,
            @Min(1) @Max(12) Integer expMonth,
            @Min(2024) @Max(2099) Integer expYear) {

        boolean hasPaymentDetails() {
            return (cardNumber != null && !cardNumber.isBlank())
                    || (holderName != null && !holderName.isBlank())
                    || expMonth != null
                    || expYear != null;
        }
    }
}
