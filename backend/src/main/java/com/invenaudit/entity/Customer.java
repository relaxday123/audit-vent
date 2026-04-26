package com.invenaudit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(name = "customers", uniqueConstraints = {
 @UniqueConstraint(columnNames = {"tenant_id", "phone"})
})
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Customer {

 @Id
 @GeneratedValue(strategy = GenerationType.IDENTITY)
 private Long id;

 @Column(name = "external_id", nullable = false, unique = true, updatable = false)
 @Builder.Default
 private UUID externalId = UUID.randomUUID();

 @ManyToOne(fetch = FetchType.LAZY)
 @JoinColumn(name = "tenant_id", nullable = false)
 private Tenant tenant;

 @Column(nullable = false)
 private String name;

 @Column(length = 20)
 private String phone;

 @Column(length = 255)
 private String email;

 @Column(columnDefinition = "TEXT")
 private String address;

 @Column(name = "debt_limit", precision = 15, scale = 2)
 @Builder.Default
 private BigDecimal debtLimit = BigDecimal.ZERO;

 @Column(name = "is_active")
 @Builder.Default
 private Boolean isActive = true;

 @Column(name = "is_deleted")
 @Builder.Default
 private Boolean isDeleted = false;

 @Column(name = "created_at")
 @Builder.Default
 private LocalDateTime createdAt = LocalDateTime.now();
}
