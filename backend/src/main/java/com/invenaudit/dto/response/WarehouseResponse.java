package com.invenaudit.dto.response;

import com.invenaudit.entity.Warehouse;
import lombok.Builder;
import lombok.Data;

import java.util.UUID;

@Data
@Builder
public class WarehouseResponse {
    private UUID id;
    private String name;
    private String code;
    private String address;
    private String managerName;
    private Boolean isActive;

    public static WarehouseResponse from(Warehouse w) {
        return WarehouseResponse.builder()
                .id(w.getExternalId())
                .name(w.getName())
                .code(w.getCode())
                .address(w.getAddress())
                .managerName(w.getManager() != null ? w.getManager().getFullName() : null)
                .isActive(w.getIsActive())
                .build();
    }
}
