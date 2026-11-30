package pe.platter.billing.domain;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** Registro de cobro simulado por cambio o renovación de suscripción (US20). */
@Entity
@Table(name = "billing_transactions")
public class BillingTransaction {

    @Id
    private UUID id;

    @Column(name = "restaurant_id", nullable = false)
    private UUID restaurantId;

    @Enumerated(EnumType.STRING)
    @Column(name = "plan_code", nullable = false, length = 30)
    private Plan planCode;

    @Column(name = "amount_pen", nullable = false, precision = 10, scale = 2)
    private BigDecimal amountPen;

    @Column(nullable = false, length = 10)
    private String currency;

    @Column(nullable = false, length = 20)
    private String status;

    @Column(name = "card_brand", length = 30)
    private String cardBrand;

    @Column(name = "card_last4", length = 4)
    private String cardLast4;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected BillingTransaction() {
    }

    public BillingTransaction(UUID restaurantId, Plan planCode, BigDecimal amountPen, String currency, String status,
            String cardBrand, String cardLast4) {
        this.id = UUID.randomUUID();
        this.restaurantId = restaurantId;
        this.planCode = planCode;
        this.amountPen = amountPen;
        this.currency = currency;
        this.status = status;
        this.cardBrand = cardBrand;
        this.cardLast4 = cardLast4;
        this.createdAt = Instant.now();
    }

    public UUID getId() {
        return id;
    }

    public UUID getRestaurantId() {
        return restaurantId;
    }

    public Plan getPlanCode() {
        return planCode;
    }

    public BigDecimal getAmountPen() {
        return amountPen;
    }

    public String getCurrency() {
        return currency;
    }

    public String getStatus() {
        return status;
    }

    public String getCardBrand() {
        return cardBrand;
    }

    public String getCardLast4() {
        return cardLast4;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }
}
