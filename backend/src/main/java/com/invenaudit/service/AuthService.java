package com.invenaudit.service;

import com.invenaudit.dto.request.LoginRequest;
import com.invenaudit.dto.request.RefreshTokenRequest;
import com.invenaudit.dto.response.AuthResponse;
import com.invenaudit.dto.response.UserResponse;
import com.invenaudit.entity.RefreshToken;
import com.invenaudit.entity.User;
import com.invenaudit.exception.BadRequestException;
import com.invenaudit.exception.UnauthorizedException;
import com.invenaudit.repository.RefreshTokenRepository;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.JwtTokenProvider;
import com.invenaudit.security.UserPrincipal;
import io.jsonwebtoken.ExpiredJwtException;
import io.jsonwebtoken.JwtException;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.HexFormat;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AuthService {

    private static final Logger log = LoggerFactory.getLogger(AuthService.class);

    private final UserRepository userRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final JwtTokenProvider tokenProvider;
    private final PasswordEncoder passwordEncoder;

    @Transactional
    public AuthResponse login(LoginRequest request) {
        String loginInput = request.getEmail() != null ? request.getEmail().trim() : "";
        String normalizedLoginInput = loginInput.toLowerCase();
        String fallbackEmail = normalizedLoginInput.contains("@") ? null : normalizedLoginInput + "@invenaudit.com";

        log.info("Login attempt: input='{}', normalized='{}', fallbackEmail='{}'",
                loginInput, normalizedLoginInput, fallbackEmail);

        User user = userRepository.findByEmail(normalizedLoginInput)
                .or(() -> fallbackEmail == null
                        ? java.util.Optional.empty()
                        : userRepository.findByEmail(fallbackEmail))
                .orElseThrow(() -> {
                    log.warn("Login failed: user not found for input='{}', fallbackEmail='{}'",
                            normalizedLoginInput, fallbackEmail);
                    return new BadRequestException("Invalid email or password");
                });

        log.info("Login user found: userId={}, email={}, active={}, deleted={}, roles={}",
                user.getId(), user.getEmail(), user.getIsActive(), user.getIsDeleted(),
                user.getRoles().stream().map(role -> role.getName()).toList());

        if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            log.warn("Login failed: password mismatch for userId={}, email={}", user.getId(), user.getEmail());
            throw new BadRequestException("Invalid email or password");
        }

        if (!user.getIsActive() || user.getIsDeleted()) {
            log.warn("Login failed: disabled account userId={}, email={}, active={}, deleted={}",
                    user.getId(), user.getEmail(), user.getIsActive(), user.getIsDeleted());
            throw new BadRequestException("Account is disabled");
        }

        UserPrincipal principal = UserPrincipal.from(user);
        UUID sessionId = UUID.randomUUID();
        String accessToken = tokenProvider.generateAccessToken(principal);
        String refreshToken = tokenProvider.generateRefreshToken(principal, sessionId);

        saveRefreshToken(user, refreshToken, sessionId);

        log.info("Login successful: userId={}, email={}, sessionId={}", user.getId(), user.getEmail(), sessionId);

        return AuthResponse.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .tokenType("Bearer")
                .user(UserResponse.from(user))
                .build();
    }

    @Transactional
    public AuthResponse refresh(RefreshTokenRequest request) {
        JwtTokenProvider.RefreshTokenPayload payload = parseRefreshTokenOrThrow(request.getRefreshToken());
        String tokenHash = hashToken(request.getRefreshToken());
        RefreshToken stored = refreshTokenRepository.findByTokenHash(tokenHash)
                .orElseThrow(() -> new UnauthorizedException("INVALID_REFRESH_TOKEN", "Invalid refresh token"));

        if (Boolean.TRUE.equals(stored.getIsRevoked())) {
            throw new UnauthorizedException("REFRESH_TOKEN_REVOKED", "Refresh token revoked");
        }

        if (stored.getExpiresAt().isBefore(LocalDateTime.now())) {
            throw new UnauthorizedException("REFRESH_TOKEN_EXPIRED", "Refresh token expired");
        }

        if (stored.getSessionId() == null || !stored.getSessionId().equals(payload.sessionId())) {
            throw new UnauthorizedException("INVALID_REFRESH_TOKEN", "Invalid refresh token");
        }

        User user = stored.getUser();
        if (!user.getIsActive() || user.getIsDeleted() || !user.getId().equals(payload.userId())) {
            throw new UnauthorizedException("UNAUTHORIZED", "Account is disabled");
        }

        stored.setIsRevoked(true);
        stored.setLastUsedAt(LocalDateTime.now());
        refreshTokenRepository.save(stored);

        UserPrincipal principal = UserPrincipal.from(user);
        String newAccessToken = tokenProvider.generateAccessToken(principal);
        String newRefreshToken = tokenProvider.generateRefreshToken(principal, stored.getSessionId());
        saveRefreshToken(user, newRefreshToken, stored.getSessionId());

        return AuthResponse.builder()
                .accessToken(newAccessToken)
                .refreshToken(newRefreshToken)
                .tokenType("Bearer")
                .user(UserResponse.from(user))
                .build();
    }

    @Transactional
    public void logout(RefreshTokenRequest request) {
        try {
            JwtTokenProvider.RefreshTokenPayload payload = parseRefreshTokenOrThrow(request.getRefreshToken());
            refreshTokenRepository.revokeAllBySessionId(payload.sessionId());
        } catch (UnauthorizedException ex) {
            if (!"REFRESH_TOKEN_EXPIRED".equals(ex.getErrorCode())
                    && !"INVALID_REFRESH_TOKEN".equals(ex.getErrorCode())) {
                throw ex;
            }
        }
    }

    private JwtTokenProvider.RefreshTokenPayload parseRefreshTokenOrThrow(String refreshToken) {
        try {
            return tokenProvider.parseRefreshToken(refreshToken);
        } catch (ExpiredJwtException ex) {
            throw new UnauthorizedException("REFRESH_TOKEN_EXPIRED", "Refresh token expired");
        } catch (JwtException | IllegalArgumentException ex) {
            throw new UnauthorizedException("INVALID_REFRESH_TOKEN", "Invalid refresh token");
        }
    }

    private void saveRefreshToken(User user, String refreshToken, UUID sessionId) {
        RefreshToken refreshTokenEntity = RefreshToken.builder()
                .user(user)
                .tokenHash(hashToken(refreshToken))
                .sessionId(sessionId)
                .expiresAt(LocalDateTime.now().plus(Duration.ofMillis(tokenProvider.getRefreshTokenExpiryMs())))
                .lastUsedAt(LocalDateTime.now())
                .build();
        refreshTokenRepository.save(refreshTokenEntity);
    }

    private String hashToken(String token) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(token.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(hash);
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 not available", e);
        }
    }
}
