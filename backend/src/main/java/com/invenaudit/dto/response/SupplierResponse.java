package com.invenaudit.dto.response;

import com.invenaudit.entity.Supplier;
import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class SupplierResponse {
    private Long id;
    private String name;
    private String code;
    private String taxCode;
    private String phone;
    private String email;
    private String address;
    private String contactName;
    private Boolean isActive;

    public static SupplierResponse from(Supplier s) {
        return SupplierResponse.builder()
                .id(s.getId())
                .name(s.getName())
                .code(s.getCode())
                .taxCode(s.getTaxCode())
                .phone(s.getPhone())
                .email(s.getEmail())
                .address(s.getAddress())
                .contactName(s.getContactName())
                .isActive(s.getIsActive())
                .build();
    }
}
