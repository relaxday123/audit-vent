package com.invenaudit.dto.response;

import com.invenaudit.entity.User;
import lombok.Builder;
import lombok.Data;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Data @Builder
public class UserResponse {
    private UUID id;
    private String email;
    private String fullName;
    private String phone;
    private String bankCode;
    private String bankBin;
    private String bankName;
    private String bankAccountNumber;
    private String bankAccountName;
    private Boolean isActive;
    private Set<String> roles;

    public static UserResponse from(User user) {
        return UserResponse.builder()
                .id(user.getExternalId())
                .email(user.getEmail())
                .fullName(user.getFullName())
                .phone(user.getPhone())
                .bankCode(user.getBankCode())
                .bankBin(user.getBankBin())
                .bankName(user.getBankName())
                .bankAccountNumber(user.getBankAccountNumber())
                .bankAccountName(user.getBankAccountName())
                .isActive(user.getIsActive())
                .roles(user.getRoles().stream().map(r -> r.getName()).collect(Collectors.toSet()))
                .build();
    }
}
