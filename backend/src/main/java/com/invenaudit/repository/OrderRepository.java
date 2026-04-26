package com.invenaudit.repository;

import com.invenaudit.entity.Order;
import com.invenaudit.entity.OrderStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Optional;
import java.util.UUID;

public interface OrderRepository extends JpaRepository<Order, Long> {
 Optional<Order> findByExternalId(UUID externalId);
 Page<Order> findByTenantId(Long tenantId, Pageable pageable);
 Page<Order> findByTenantIdAndStatus(Long tenantId, OrderStatus status, Pageable pageable);
 Page<Order> findByCreatedById(Long userId, Pageable pageable);
 Page<Order> findByCustomerIdOrderByOrderDateDesc(Long customerId, Pageable pageable);
 @Query("SELECT COALESCE(SUM(o.totalAmount), 0) FROM Order o " +
 "WHERE o.createdBy.id = :userId " +
 "AND o.orderDate BETWEEN :start AND :end " +
 "AND o.paymentStatus IN ('PAID', 'PARTIAL')")
 BigDecimal sumTotalAmountByUserAndPeriod(
 @Param("userId") Long userId,
 @Param("start") LocalDateTime start,
 @Param("end") LocalDateTime end);
 @Query("SELECT COALESCE(SUM(o.totalAmount), 0) FROM Order o " +
 "WHERE o.tenant.id = :tenantId " +
 "AND o.orderDate >= :start " +
 "AND o.orderDate < :end")
 BigDecimal sumTodayRevenue(@Param("tenantId") Long tenantId,
 @Param("start") LocalDateTime start,
 @Param("end") LocalDateTime end);
}
