package com.ecommerce.backend.modules.order.repository;

import com.ecommerce.backend.modules.order.entity.OrderEmailOutbox;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import java.time.Instant;
import java.util.*;

public interface OrderEmailOutboxRepository extends JpaRepository<OrderEmailOutbox, Long> {
    List<OrderEmailOutbox> findTop20ByDeliveredAtIsNullAndAttemptsLessThanAndNextAttemptAtLessThanEqualOrderByCreatedAtAsc(int attempts, Instant now);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select e from OrderEmailOutbox e where e.id = :id")
    Optional<OrderEmailOutbox> findForUpdate(@Param("id") Long id);

    void deleteByDeliveredAtBefore(Instant before);
}
