package com.invenaudit.service;

import com.invenaudit.entity.Category;
import com.invenaudit.entity.Tenant;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.CategoryRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class CategoryService {

    private final CategoryRepository categoryRepository;

    @Transactional(readOnly = true)
    public List<Category> getRootCategories(Long tenantId) {
        return categoryRepository.findByTenantIdAndParentIdIsNullAndIsDeletedFalse(tenantId);
    }

    @Transactional(readOnly = true)
    public List<Category> getAllCategories(Long tenantId) {
        return categoryRepository.findByTenantIdAndIsDeletedFalse(tenantId);
    }

    @Transactional(readOnly = true)
    public Category getById(Long id) {
        return categoryRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Category not found"));
    }

    @Transactional
    public Category create(String name, String code, Long parentId, Tenant tenant) {
        Category parent = null;
        if (parentId != null) {
            parent = categoryRepository.findById(parentId)
                    .orElseThrow(() -> new BadRequestException("Parent category not found"));
        }

        Category category = Category.builder()
                .tenant(tenant)
                .name(name)
                .code(code)
                .parent(parent)
                .build();

        return categoryRepository.save(category);
    }

    @Transactional
    public Category update(Long id, String name, String code, Long parentId) {
        Category category = getById(id);

        if (parentId != null && parentId.equals(id)) {
            throw new BadRequestException("Category cannot be its own parent");
        }

        if (parentId != null) {
            Category parent = categoryRepository.findById(parentId)
                    .orElseThrow(() -> new BadRequestException("Parent category not found"));
            category.setParent(parent);
        } else {
            category.setParent(null);
        }

        category.setName(name);
        category.setCode(code);
        return categoryRepository.save(category);
    }

    @Transactional
    public void delete(Long id) {
        Category category = getById(id);
        category.setIsDeleted(true);
        categoryRepository.save(category);
    }
}
