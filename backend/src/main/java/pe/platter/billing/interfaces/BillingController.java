package pe.platter.billing.interfaces;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import pe.platter.billing.application.BillingService;
import pe.platter.billing.domain.BillingTransaction;
import pe.platter.billing.domain.PaymentMethod;
import pe.platter.billing.domain.Plan;
import pe.platter.restaurants.application.RestaurantService;
import pe.platter.restaurants.domain.Restaurant;
import pe.platter.shared.security.CurrentOwner;

import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;

@Tag(name = "Billing", description = "Suscripción, método de pago enmascarado e historial de cobros (US20).")
@SecurityRequirement(name = "bearerAuth")
@RestController
@RequestMapping("/api/v1/restaurant/billing")
class BillingController {

    private final BillingService billing;
    private final RestaurantService restaurants;

    BillingController(BillingService billing, RestaurantService restaurants) {
        this.billing = billing;
        this.restaurants = restaurants;
    }

    @GetMapping
    BillingOverviewResource getBilling(CurrentOwner owner) {
        Restaurant restaurant = restaurants.get(owner.restaurantId());
        Plan plan = restaurant.getPlan();
        PaymentMethodResource method = billing.getPaymentMethod(owner.restaurantId())
                .map(PaymentMethodResource::from)
                .orElse(null);
        List<BillingTransactionResource> transactions = billing.listTransactions(owner.restaurantId()).stream()
                .map(BillingTransactionResource::from)
                .toList();
        return new BillingOverviewResource(plan.name(), plan.displayName(), plan.priceSoles(), method, transactions);
    }

    @PutMapping("/payment-method")
    PaymentMethodResource updatePaymentMethod(CurrentOwner owner, @Valid @RequestBody PaymentMethodRequest request) {
        PaymentMethod saved = billing.savePaymentMethod(owner.restaurantId(), request.holderName(), request.cardNumber(),
                request.brand(), request.expMonth(), request.expYear());
        return PaymentMethodResource.from(saved);
    }

    record PaymentMethodRequest(
            @NotBlank @Size(max = 120) String holderName,
            @NotBlank @Size(min = 4, max = 32) String cardNumber,
            @Size(max = 30) String brand,
            @NotNull @Min(1) @Max(12) Integer expMonth,
            @NotNull @Min(2024) @Max(2099) Integer expYear) {
    }

    record BillingOverviewResource(
            String planCode,
            String planName,
            BigDecimal monthlyPricePen,
            PaymentMethodResource paymentMethod,
            List<BillingTransactionResource> transactions) {
    }

    record PaymentMethodResource(String brand, String last4, String holderName, int expMonth, int expYear) {

        static PaymentMethodResource from(PaymentMethod method) {
            return new PaymentMethodResource(method.getBrand(), method.getLast4(), method.getHolderName(),
                    method.getExpMonth(), method.getExpYear());
        }
    }

    record BillingTransactionResource(
            UUID id,
            UUID restaurantId,
            String planCode,
            BigDecimal amountPen,
            String currency,
            String status,
            String cardBrand,
            String cardLast4,
            Instant createdAt) {

        static BillingTransactionResource from(BillingTransaction tx) {
            return new BillingTransactionResource(tx.getId(), tx.getRestaurantId(), tx.getPlanCode().name(),
                    tx.getAmountPen(), tx.getCurrency(), tx.getStatus(), tx.getCardBrand(), tx.getCardLast4(),
                    tx.getCreatedAt());
        }
    }
}
