package com.invenaudit.dto.response;

import com.invenaudit.entity.WarehouseLocation;
import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class WarehouseLocationResponse {
    private Long id;
    private String code;
    private String description;

    public static WarehouseLocationResponse from(WarehouseLocation l) {
        return WarehouseLocationResponse.builder()
                .id(l.getId())
                .code(l.getCode())
                .description(l.getDescription())
                .build();
    }
}
