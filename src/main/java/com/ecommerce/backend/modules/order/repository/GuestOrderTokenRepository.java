package com.ecommerce.backend.modules.order.repository;

import com.ecommerce.backend.modules.order.entity.GuestOrderToken;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import java.time.Instant;
import java.util.Optional;

public interface GuestOrderTokenRepository extends JpaRepository<GuestOrderToken, String> {
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select t from GuestOrderToken t where t.tokenHash = :hash")
    Optional<GuestOrderToken> findForUpdate(@Param("hash") String hash);

    void deleteByExpiresAtBefore(Instant before);
}
