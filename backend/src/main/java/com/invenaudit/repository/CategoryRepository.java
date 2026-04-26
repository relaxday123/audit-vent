package com.invenaudit.repository;

import com.invenaudit.entity.Category;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface CategoryRepository extends JpaRepository<Category, Long> {
    List<Category> findByTenantIdAndIsDeletedFalse(Long tenantId);
    List<Category> findByTenantIdAndParentIdIsNullAndIsDeletedFalse(Long tenantId);
}
