package com.invenaudit.service;

import com.invenaudit.entity.Supplier;
import com.invenaudit.entity.Tenant;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.SupplierRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class SupplierService {

    private final SupplierRepository supplierRepository;

    @Transactional(readOnly = true)
    public List<Supplier> getSuppliers(Long tenantId) {
        return supplierRepository.findByTenantIdAndIsDeletedFalse(tenantId);
    }

    @Transactional(readOnly = true)
    public Supplier getById(Long id) {
        return supplierRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Supplier not found"));
    }

    @Transactional
    public Supplier create(Supplier supplier) {
        return supplierRepository.save(supplier);
    }

    @Transactional
    public Supplier update(Long id, Supplier updated) {
        Supplier supplier = getById(id);
        supplier.setName(updated.getName());
        supplier.setCode(updated.getCode());
        supplier.setTaxCode(updated.getTaxCode());
        supplier.setPhone(updated.getPhone());
        supplier.setEmail(updated.getEmail());
        supplier.setAddress(updated.getAddress());
        supplier.setContactName(updated.getContactName());
        return supplierRepository.save(supplier);
    }

    @Transactional
    public void delete(Long id) {
        Supplier supplier = getById(id);
        supplier.setIsDeleted(true);
        supplierRepository.save(supplier);
    }
}
