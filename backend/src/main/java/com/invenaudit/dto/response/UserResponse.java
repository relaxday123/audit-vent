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
    private Boolean isActive;
    private Set<String> roles;

    public static UserResponse from(User user) {
        return UserResponse.builder()
                .id(user.getExternalId())
                .email(user.getEmail())
                .fullName(user.getFullName())
                .phone(user.getPhone())
                .isActive(user.getIsActive())
                .roles(user.getRoles().stream().map(r -> r.getName()).collect(Collectors.toSet()))
                .build();
    }
}
