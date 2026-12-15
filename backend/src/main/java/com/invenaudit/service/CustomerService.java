package com.invenaudit.service;

import com.invenaudit.dto.request.CustomerRequest;
import com.invenaudit.dto.response.CustomerResponse;
import com.invenaudit.entity.Customer;
import com.invenaudit.entity.DebtRecord;
import com.invenaudit.entity.Tenant;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.CustomerRepository;
import com.invenaudit.repository.DebtRecordRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CustomerService {

 private final CustomerRepository customerRepository;
 private final DebtRecordRepository debtRecordRepository;

 @Transactional(readOnly = true)
 public List<CustomerResponse> getCustomers(Long tenantId) {
 return customerRepository.findByTenantIdAndIsDeletedFalse(tenantId).stream()
 .map(c -> {
 CustomerResponse resp = CustomerResponse.from(c);
 DebtRecord dr = debtRecordRepository.findByTenantIdAndCustomerId(tenantId, c.getId()).orElse(null);
 BigDecimal debt = dr != null ? dr.getTotalDebt() : BigDecimal.ZERO;
 return resp.withDebt(debt);
 }).collect(Collectors.toList());
 }

 @Transactional(readOnly = true)
 public CustomerResponse getCustomer(UUID externalId, Long tenantId) {
 Customer c = customerRepository.findByExternalId(externalId)
 .orElseThrow(() -> new ResourceNotFoundException("Customer not found"));
 if (!c.getTenant().getId().equals(tenantId)) {
 throw new ResourceNotFoundException("Customer not found");
 }
 CustomerResponse resp = CustomerResponse.from(c);
 DebtRecord dr = debtRecordRepository.findByCustomerId(c.getId()).orElse(null);
 return resp.withDebt(dr != null ? dr.getTotalDebt() : BigDecimal.ZERO);
 }

 @Transactional
 public CustomerResponse createCustomer(CustomerRequest request, Tenant tenant) {
 if (request.getPhone() != null && !request.getPhone().isBlank()
 && customerRepository.existsByTenantIdAndPhone(tenant.getId(), request.getPhone())) {
 throw new BadRequestException("Phone number already exists for this tenant");
 }
 Customer c = Customer.builder()
 .tenant(tenant)
 .name(request.getName())
 .phone(request.getPhone())
 .email(request.getEmail())
 .address(request.getAddress())
 .debtLimit(request.getDebtLimit() != null ? request.getDebtLimit() : BigDecimal.ZERO)
 .build();
 Customer saved = customerRepository.save(c);
 // Initialize debt record
 debtRecordRepository.save(DebtRecord.builder()
 .customer(saved)
 .tenant(tenant)
 .totalDebt(BigDecimal.ZERO)
 .build());
 return CustomerResponse.from(saved).withDebt(BigDecimal.ZERO);
 }

 @Transactional
 public CustomerResponse updateCustomer(UUID externalId, CustomerRequest request, Tenant tenant) {
 Customer c = customerRepository.findByExternalId(externalId)
 .orElseThrow(() -> new ResourceNotFoundException("Customer not found"));
 if (!c.getTenant().getId().equals(tenant.getId())) {
 throw new ResourceNotFoundException("Customer not found");
 }
 if (request.getPhone() != null && !request.getPhone().isBlank()) {
 boolean duplicate = customerRepository.findByTenantIdAndIdAndIsDeletedFalse(tenant.getId(), c.getId())
 .stream().anyMatch(existing ->
 !existing.getId().equals(c.getId()) &&
 existing.getPhone() != null && existing.getPhone().equals(request.getPhone()));
 if (duplicate) throw new BadRequestException("Phone number already exists");
 }
 c.setName(request.getName());
 c.setPhone(request.getPhone());
 c.setEmail(request.getEmail());
 c.setAddress(request.getAddress());
 if (request.getDebtLimit() != null) c.setDebtLimit(request.getDebtLimit());
 DebtRecord dr = debtRecordRepository.findByTenantIdAndCustomerId(tenant.getId(), c.getId()).orElse(null);
 BigDecimal debt = dr != null ? dr.getTotalDebt() : BigDecimal.ZERO;
 return CustomerResponse.from(customerRepository.save(c)).withDebt(debt);
 }

 @Transactional
 public void deactivateCustomer(UUID externalId, Tenant tenant) {
 Customer c = customerRepository.findByExternalId(externalId)
 .orElseThrow(() -> new ResourceNotFoundException("Customer not found"));
 if (!c.getTenant().getId().equals(tenant.getId())) {
 throw new ResourceNotFoundException("Customer not found");
 }
 c.setIsDeleted(true);
 customerRepository.save(c);
 }
}
