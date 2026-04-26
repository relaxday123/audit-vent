package com.invenaudit.repository;

import com.invenaudit.entity.OrderReturnItem;
import org.springframework.data.jpa.repository.JpaRepository;

public interface OrderReturnItemRepository extends JpaRepository<OrderReturnItem, Long> {
}
