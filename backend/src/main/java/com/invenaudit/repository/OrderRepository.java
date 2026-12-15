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
import java.util.List;

public interface OrderRepository extends JpaRepository<Order, Long> {
 Optional<Order> findByExternalId(UUID externalId);
 Page<Order> findByTenantId(Long tenantId, Pageable pageable);
 Page<Order> findByTenantIdAndStatus(Long tenantId, OrderStatus status, Pageable pageable);
 Page<Order> findByCreatedById(Long userId, Pageable pageable);
 Page<Order> findByCustomerIdOrderByOrderDateDesc(Long customerId, Pageable pageable);
 @Query("SELECT COALESCE(SUM(o.paidAmount), 0) FROM Order o " +
 "WHERE o.createdBy.id = :userId " +
 "AND o.orderDate BETWEEN :start AND :end " +
 "AND o.status <> 'CANCELLED' " +
 "AND o.paymentStatus IN ('PAID', 'PARTIAL')")
 BigDecimal sumPaidRevenueByUserAndPeriod(
 @Param("userId") Long userId,
 @Param("start") LocalDateTime start,
 @Param("end") LocalDateTime end);
 @Query("SELECT COALESCE(SUM(o.paidAmount), 0) FROM Order o " +
 "WHERE o.tenant.id = :tenantId " +
 "AND o.status <> 'CANCELLED' " +
 "AND o.orderDate >= :start " +
 "AND o.orderDate < :end")
 BigDecimal sumTodayRevenue(@Param("tenantId") Long tenantId,
 @Param("start") LocalDateTime start,
 @Param("end") LocalDateTime end);
	@Query("SELECT COUNT(o) FROM Order o " +
	"WHERE o.tenant.id = :tenantId " +
	"AND o.status <> 'CANCELLED' " +
	"AND o.orderDate >= :start " +
	"AND o.orderDate < :end")
	long countTodaySales(@Param("tenantId") Long tenantId,
	@Param("start") LocalDateTime start,
	@Param("end") LocalDateTime end);

	@Query(value = """
		SELECT o.id AS orderId,
		       o.order_date AS orderDateTime,
		       MAX(dp.paid_at) AS paidAt,
		       o.total_amount AS grossAmount,
		       COALESCE(r.total_return, 0) AS returnAmount,
		       GREATEST(o.total_amount - COALESCE(r.total_return, 0), 0) AS netAmount
		FROM orders o
		JOIN debt_payments dp ON dp.order_id = o.id
		LEFT JOIN (
		    SELECT orr.order_id, SUM(ori.quantity * ori.unit_price) AS total_return
		    FROM order_returns orr
		    JOIN order_return_items ori ON ori.return_id = orr.id
		    WHERE orr.return_date BETWEEN :start AND :end
		    GROUP BY orr.order_id
		) r ON r.order_id = o.id
		WHERE o.tenant_id = :tenantId
		  AND o.created_by = :userId
		  AND o.payment_status = 'PAID'
		  AND o.status <> 'CANCELLED'
		  AND dp.paid_at BETWEEN :start AND :end
		GROUP BY o.id, o.order_date, o.total_amount, r.total_return
		ORDER BY MAX(dp.paid_at)
		""", nativeQuery = true)
	List<OrderRevenueRow> findPayrollRevenueRows(@Param("tenantId") Long tenantId,
	                                           @Param("userId") Long userId,
	                                           @Param("start") LocalDateTime start,
	                                           @Param("end") LocalDateTime end);
}