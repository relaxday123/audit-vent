package com.invenaudit.service;

import com.invenaudit.dto.request.RefreshTokenRequest;
import com.invenaudit.dto.response.AuthResponse;
import com.invenaudit.entity.RefreshToken;
import com.invenaudit.entity.Tenant;
import com.invenaudit.entity.User;
import com.invenaudit.exception.UnauthorizedException;
import com.invenaudit.repository.RefreshTokenRepository;
import com.invenaudit.repository.UserRepository;
import com.invenaudit.security.JwtTokenProvider;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.time.LocalDateTime;
import java.util.Optional;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AuthServiceTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private RefreshTokenRepository refreshTokenRepository;

    @Mock
    private JwtTokenProvider tokenProvider;

    @Mock
    private PasswordEncoder passwordEncoder;

    private AuthService authService;

    @BeforeEach
    void setUp() {
        authService = new AuthService(userRepository, refreshTokenRepository, tokenProvider, passwordEncoder);
    }

    @Test
    void refreshShouldRotateTokenAndReuseSessionId() {
        UUID sessionId = UUID.randomUUID();
        User user = user();
        RefreshTokenRequest request = new RefreshTokenRequest();
        request.setRefreshToken("refresh-token-old");

        RefreshToken stored = RefreshToken.builder()
                .id(10L)
                .user(user)
                .tokenHash("stored-hash")
                .sessionId(sessionId)
                .expiresAt(LocalDateTime.now().plusDays(1))
                .isRevoked(false)
                .build();

        when(tokenProvider.parseRefreshToken("refresh-token-old"))
                .thenReturn(new JwtTokenProvider.RefreshTokenPayload(user.getId(), sessionId));
        when(refreshTokenRepository.findByTokenHash(anyString())).thenReturn(Optional.of(stored));
        when(tokenProvider.generateAccessToken(any())).thenReturn("access-token-new");
        when(tokenProvider.generateRefreshToken(any(), eq(sessionId))).thenReturn("refresh-token-new");
        when(tokenProvider.getRefreshTokenExpiryMs()).thenReturn(604_800_000L);

        AuthResponse response = authService.refresh(request);

        assertEquals("access-token-new", response.getAccessToken());
        assertEquals("refresh-token-new", response.getRefreshToken());
        assertTrue(stored.getIsRevoked());
        assertNotNull(stored.getLastUsedAt());

        ArgumentCaptor<RefreshToken> captor = ArgumentCaptor.forClass(RefreshToken.class);
        verify(refreshTokenRepository, times(2)).save(captor.capture());

        RefreshToken savedNewToken = captor.getAllValues().get(1);
        assertEquals(sessionId, savedNewToken.getSessionId());
        assertEquals(user, savedNewToken.getUser());
        assertNotNull(savedNewToken.getLastUsedAt());
    }

    @Test
    void refreshShouldRejectRevokedToken() {
        UUID sessionId = UUID.randomUUID();
        User user = user();
        RefreshTokenRequest request = new RefreshTokenRequest();
        request.setRefreshToken("refresh-token-old");

        RefreshToken stored = RefreshToken.builder()
                .id(11L)
                .user(user)
                .tokenHash("stored-hash")
                .sessionId(sessionId)
                .expiresAt(LocalDateTime.now().plusDays(1))
                .isRevoked(true)
                .build();

        when(tokenProvider.parseRefreshToken("refresh-token-old"))
                .thenReturn(new JwtTokenProvider.RefreshTokenPayload(user.getId(), sessionId));
        when(refreshTokenRepository.findByTokenHash(anyString())).thenReturn(Optional.of(stored));

        UnauthorizedException exception = assertThrows(
                UnauthorizedException.class,
                () -> authService.refresh(request)
        );

        assertEquals("REFRESH_TOKEN_REVOKED", exception.getErrorCode());
        verify(refreshTokenRepository, never()).revokeAllBySessionId(any());
    }

    @Test
    void logoutShouldRevokeAllTokensInCurrentSession() {
        UUID sessionId = UUID.randomUUID();
        RefreshTokenRequest request = new RefreshTokenRequest();
        request.setRefreshToken("refresh-token-current");

        when(tokenProvider.parseRefreshToken("refresh-token-current"))
                .thenReturn(new JwtTokenProvider.RefreshTokenPayload(1L, sessionId));

        authService.logout(request);

        verify(refreshTokenRepository).revokeAllBySessionId(sessionId);
    }

    private User user() {
        Tenant tenant = Tenant.builder()
                .id(1L)
                .name("Tenant")
                .build();

        return User.builder()
                .id(1L)
                .tenant(tenant)
                .email("admin@invenaudit.com")
                .passwordHash("secret")
                .fullName("Admin")
                .isActive(true)
                .isDeleted(false)
                .build();
    }
}
