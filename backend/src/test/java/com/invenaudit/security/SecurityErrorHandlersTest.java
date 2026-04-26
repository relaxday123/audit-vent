package com.invenaudit.security;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.InsufficientAuthenticationException;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;

class SecurityErrorHandlersTest {

    private final ObjectMapper objectMapper = new ObjectMapper();
    private RestAuthenticationEntryPoint authenticationEntryPoint;
    private RestAccessDeniedHandler accessDeniedHandler;

    @BeforeEach
    void setUp() {
        authenticationEntryPoint = new RestAuthenticationEntryPoint(objectMapper);
        accessDeniedHandler = new RestAccessDeniedHandler(objectMapper);
    }

    @Test
    void authenticationEntryPointShouldReturnJson401() throws Exception {
        MockHttpServletRequest request = new MockHttpServletRequest("GET", "/api/v1/products");
        MockHttpServletResponse response = new MockHttpServletResponse();

        authenticationEntryPoint.commence(
                request,
                response,
                new InsufficientAuthenticationException("Missing token")
        );

        Map<?, ?> body = objectMapper.readValue(response.getContentAsByteArray(), Map.class);

        assertEquals(401, response.getStatus());
        assertEquals("UNAUTHORIZED", body.get("errorCode"));
        assertEquals("/api/v1/products", body.get("path"));
    }

    @Test
    void authenticationEntryPointShouldReturnSpecificJwtErrorCode() throws Exception {
        MockHttpServletRequest request = new MockHttpServletRequest("GET", "/api/v1/products");
        MockHttpServletResponse response = new MockHttpServletResponse();

        authenticationEntryPoint.commence(
                request,
                response,
                new JwtAuthenticationException("ACCESS_TOKEN_EXPIRED", "Access token expired")
        );

        Map<?, ?> body = objectMapper.readValue(response.getContentAsByteArray(), Map.class);

        assertEquals(401, response.getStatus());
        assertEquals("ACCESS_TOKEN_EXPIRED", body.get("errorCode"));
        assertEquals("Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.", body.get("message"));
    }

    @Test
    void accessDeniedHandlerShouldReturnJson403() throws Exception {
        MockHttpServletRequest request = new MockHttpServletRequest("POST", "/api/v1/products");
        MockHttpServletResponse response = new MockHttpServletResponse();

        accessDeniedHandler.handle(
                request,
                response,
                new AccessDeniedException("Forbidden")
        );

        Map<?, ?> body = objectMapper.readValue(response.getContentAsByteArray(), Map.class);

        assertEquals(403, response.getStatus());
        assertEquals("FORBIDDEN", body.get("errorCode"));
        assertEquals("/api/v1/products", body.get("path"));
    }
}
