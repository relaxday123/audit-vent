package com.invenaudit.repository;

import com.invenaudit.entity.DebtPayment;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DebtPaymentRepository extends JpaRepository<DebtPayment, Long> {
 Page<DebtPayment> findByCustomerIdOrderByPaidAtDesc(Long customerId, Pageable pageable);
}
