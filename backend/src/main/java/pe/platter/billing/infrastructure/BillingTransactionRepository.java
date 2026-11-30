package pe.platter.billing.infrastructure;

import java.util.List;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import pe.platter.billing.domain.BillingTransaction;

public interface BillingTransactionRepository extends JpaRepository<BillingTransaction, UUID> {

    List<BillingTransaction> findByRestaurantIdOrderByCreatedAtDesc(UUID restaurantId);
}
