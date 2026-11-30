package pe.platter.billing.domain;

import java.time.Instant;
import java.util.UUID;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** Método de pago enmascarado del restaurante (nunca almacena el PAN completo). */
@Entity
@Table(name = "payment_methods")
public class PaymentMethod {

    @Id
    private UUID id;

    @Column(name = "restaurant_id", nullable = false, unique = true)
    private UUID restaurantId;

    @Column(nullable = false, length = 30)
    private String brand;

    @Column(nullable = false, length = 4)
    private String last4;

    @Column(name = "holder_name", nullable = false, length = 120)
    private String holderName;

    @Column(name = "exp_month", nullable = false)
    private int expMonth;

    @Column(name = "exp_year", nullable = false)
    private int expYear;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    protected PaymentMethod() {
    }

    public PaymentMethod(UUID restaurantId, String brand, String last4, String holderName, int expMonth, int expYear) {
        this.id = UUID.randomUUID();
        this.restaurantId = restaurantId;
        this.brand = brand;
        this.last4 = last4;
        this.holderName = holderName;
        this.expMonth = expMonth;
        this.expYear = expYear;
        this.updatedAt = Instant.now();
    }

    public void update(String brand, String last4, String holderName, int expMonth, int expYear) {
        this.brand = brand;
        this.last4 = last4;
        this.holderName = holderName;
        this.expMonth = expMonth;
        this.expYear = expYear;
        this.updatedAt = Instant.now();
    }

    public UUID getId() {
        return id;
    }

    public UUID getRestaurantId() {
        return restaurantId;
    }

    public String getBrand() {
        return brand;
    }

    public String getLast4() {
        return last4;
    }

    public String getHolderName() {
        return holderName;
    }

    public int getExpMonth() {
        return expMonth;
    }

    public int getExpYear() {
        return expYear;
    }

    public Instant getUpdatedAt() {
        return updatedAt;
    }
}
