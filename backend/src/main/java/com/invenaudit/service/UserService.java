package com.invenaudit.service;

import com.invenaudit.dto.request.CreateUserRequest;
import com.invenaudit.dto.request.UserBankAccountRequest;
import com.invenaudit.dto.response.UserResponse;
import com.invenaudit.entity.Role;
import com.invenaudit.entity.Tenant;
import com.invenaudit.entity.User;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.exception.ResourceNotFoundException;
import com.invenaudit.repository.RoleRepository;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.UserPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;

    @Transactional(readOnly = true)
    public List<UserResponse> getAllUsers(Long tenantId) {
        return userRepository.findByTenantIdAndIsDeletedFalse(tenantId).stream()
                .map(UserResponse::from)
                .collect(Collectors.toList());
    }

    @Transactional
    public UserResponse createUser(CreateUserRequest request, Tenant tenant) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new BadRequestException("Email already registered");
        }

        Set<Role> roles = new HashSet<>();
        for (String roleName : request.getRoles()) {
            Role role = roleRepository.findByName(roleName.toUpperCase())
                    .orElseThrow(() -> new BadRequestException("Invalid role: " + roleName));
            roles.add(role);
        }

        User user = User.builder()
                .tenant(tenant)
                .email(request.getEmail())
                .passwordHash(passwordEncoder.encode(request.getPassword()))
                .fullName(request.getFullName())
                .phone(request.getPhone())
                .bankCode(normalizeBankCode(request.getBankCode()))
                .bankBin(blankToNull(request.getBankBin()))
                .bankName(blankToNull(request.getBankName()))
                .bankAccountNumber(blankToNull(request.getBankAccountNumber()))
                .bankAccountName(blankToNull(request.getBankAccountName()))
                .roles(roles)
                .build();

        return UserResponse.from(userRepository.save(user));
    }

    @Transactional
    public UserResponse updateUser(UUID externalId, CreateUserRequest request) {
        User user = userRepository.findByExternalId(externalId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        user.setFullName(request.getFullName());
        user.setPhone(request.getPhone());
        user.setBankCode(normalizeBankCode(request.getBankCode()));
        user.setBankBin(blankToNull(request.getBankBin()));
        user.setBankName(blankToNull(request.getBankName()));
        user.setBankAccountNumber(blankToNull(request.getBankAccountNumber()));
        user.setBankAccountName(blankToNull(request.getBankAccountName()));

        if (request.getRoles() != null && !request.getRoles().isEmpty()) {
            Set<Role> roles = new HashSet<>();
            for (String roleName : request.getRoles()) {
                Role role = roleRepository.findByName(roleName.toUpperCase())
                        .orElseThrow(() -> new BadRequestException("Invalid role: " + roleName));
                roles.add(role);
            }
            user.setRoles(roles);
        }

        return UserResponse.from(userRepository.save(user));
    }

    @Transactional
    public UserResponse updateBankAccount(UUID externalId, UserBankAccountRequest request) {
        User user = userRepository.findByExternalId(externalId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        user.setBankCode(normalizeBankCode(request.getBankCode()));
        user.setBankBin(blankToNull(request.getBankBin()));
        user.setBankName(blankToNull(request.getBankName()));
        user.setBankAccountNumber(blankToNull(request.getBankAccountNumber()));
        user.setBankAccountName(blankToNull(request.getBankAccountName()));
        return UserResponse.from(userRepository.save(user));
    }

    @Transactional
    public void deactivateUser(UUID externalId) {
        User user = userRepository.findByExternalId(externalId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        user.setIsActive(false);
        userRepository.save(user);
    }

    private String normalizeBankCode(String value) {
        String normalized = blankToNull(value);
        return normalized == null ? null : normalized.toUpperCase();
    }

    private String blankToNull(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        return value.trim();
    }
}
