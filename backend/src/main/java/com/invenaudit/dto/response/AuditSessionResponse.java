package com.invenaudit.dto.response;

import com.invenaudit.entity.AuditSession;
import lombok.Builder;
import lombok.Data;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Data @Builder
public class AuditSessionResponse {
    private UUID id;
    private String name;
    private String status;
    private String warehouseName;
    private LocalDate startDate;
    private LocalDate endDate;
    private String notes;
    private String createdByName;
    private String approvedByName;
    private LocalDateTime createdAt;
    private int totalLines;
    private int countedLines;
    private List<AuditLineResponse> lines;

    public static AuditSessionResponse from(AuditSession s) {
        return AuditSessionResponse.builder()
                .id(s.getExternalId())
                .name(s.getName())
                .status(s.getStatus().name())
                .warehouseName(s.getWarehouse().getName())
                .startDate(s.getStartDate())
                .endDate(s.getEndDate())
                .notes(s.getNotes())
                .createdByName(s.getCreatedBy().getFullName())
                .approvedByName(s.getApprovedBy() != null ? s.getApprovedBy().getFullName() : null)
                .createdAt(s.getCreatedAt())
                .totalLines(s.getLines().size())
                .countedLines((int) s.getLines().stream()
                        .filter(l -> l.getActualQty() != null).count())
                .lines(s.getLines().stream().map(AuditLineResponse::from).collect(Collectors.toList()))
                .build();
    }

    public static AuditSessionResponse summary(AuditSession s) {
        return AuditSessionResponse.builder()
                .id(s.getExternalId())
                .name(s.getName())
                .status(s.getStatus().name())
                .warehouseName(s.getWarehouse().getName())
                .startDate(s.getStartDate())
                .endDate(s.getEndDate())
                .createdByName(s.getCreatedBy().getFullName())
                .createdAt(s.getCreatedAt())
                .totalLines(s.getLines().size())
                .countedLines((int) s.getLines().stream()
                        .filter(l -> l.getActualQty() != null).count())
                .build();
    }
}
