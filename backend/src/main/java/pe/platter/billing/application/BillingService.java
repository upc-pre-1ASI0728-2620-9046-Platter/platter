package pe.platter.billing.application;

import java.math.BigDecimal;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import pe.platter.billing.domain.BillingTransaction;
import pe.platter.billing.domain.PaymentMethod;
import pe.platter.billing.domain.Plan;
import pe.platter.billing.infrastructure.BillingTransactionRepository;
import pe.platter.billing.infrastructure.PaymentMethodRepository;
import pe.platter.shared.api.PlatterException;

/** Gestión de métodos de pago enmascarados e historial de cobros simulados (US20). */
@Service
public class BillingService {

    private static final String DEFAULT_CURRENCY = "PEN";
    private static final String STATUS_PAID = "PAID";

    private final PaymentMethodRepository paymentMethods;
    private final BillingTransactionRepository transactions;

    BillingService(PaymentMethodRepository paymentMethods, BillingTransactionRepository transactions) {
        this.paymentMethods = paymentMethods;
        this.transactions = transactions;
    }

    @Transactional(readOnly = true)
    public Optional<PaymentMethod> getPaymentMethod(UUID restaurantId) {
        return paymentMethods.findByRestaurantId(restaurantId);
    }

    @Transactional(readOnly = true)
    public List<BillingTransaction> listTransactions(UUID restaurantId) {
        return transactions.findByRestaurantIdOrderByCreatedAtDesc(restaurantId);
    }

    @Transactional
    public PaymentMethod savePaymentMethod(UUID restaurantId, String holderName, String cardNumber, String brand,
            int expMonth, int expYear) {
        String digits = extractDigits(cardNumber);
        if (digits.length() < 4 || digits.length() > 19) {
            throw new PlatterException(HttpStatus.BAD_REQUEST, "VALIDATION_ERROR",
                    "Invalid card number", Map.of("cardNumber", "Must contain between 4 and 19 digits"));
        }
        String last4 = digits.substring(digits.length() - 4);
        String resolvedBrand = resolveBrand(brand, digits);
        String cleanHolder = holderName.trim();

        PaymentMethod method = paymentMethods.findByRestaurantId(restaurantId)
                .map(existing -> {
                    existing.update(resolvedBrand, last4, cleanHolder, expMonth, expYear);
                    return existing;
                })
                .orElseGet(() -> new PaymentMethod(restaurantId, resolvedBrand, last4, cleanHolder, expMonth, expYear));
        return paymentMethods.save(method);
    }

    @Transactional
    public BillingTransaction recordSimulatedCharge(UUID restaurantId, Plan plan, PaymentMethod paymentMethod) {
        BigDecimal amount = plan.priceSoles() == null ? BigDecimal.ZERO : plan.priceSoles();
        String cardBrand = paymentMethod == null ? null : paymentMethod.getBrand();
        String cardLast4 = paymentMethod == null ? null : paymentMethod.getLast4();
        BillingTransaction tx = new BillingTransaction(restaurantId, plan, amount, DEFAULT_CURRENCY, STATUS_PAID,
                cardBrand, cardLast4);
        return transactions.save(tx);
    }

    private static String extractDigits(String cardNumber) {
        if (cardNumber == null) {
            return "";
        }
        StringBuilder digits = new StringBuilder(cardNumber.length());
        for (int i = 0; i < cardNumber.length(); i++) {
            char c = cardNumber.charAt(i);
            if (Character.isDigit(c)) {
                digits.append(c);
            }
        }
        return digits.toString();
    }

    private static String resolveBrand(String brand, String digits) {
        if (brand != null && !brand.isBlank()) {
            return brand.trim().toUpperCase(Locale.ROOT);
        }
        if (digits.startsWith("4")) {
            return "VISA";
        }
        if (digits.startsWith("5") || digits.startsWith("2")) {
            return "MASTERCARD";
        }
        if (digits.startsWith("3")) {
            return "AMEX";
        }
        return "CARD";
    }
}
