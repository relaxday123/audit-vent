package com.invenaudit.security;

import com.invenaudit.repository.UserRepository;
import io.jsonwebtoken.ExpiredJwtException;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

@Component
@RequiredArgsConstructor
public class JwtAuthFilter extends OncePerRequestFilter {

    private static final Logger log = LoggerFactory.getLogger(JwtAuthFilter.class);

    private final JwtTokenProvider tokenProvider;
    private final UserRepository userRepository;
    private final RestAuthenticationEntryPoint authenticationEntryPoint;

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {
        String token = extractToken(request);

        if (StringUtils.hasText(token)) {
            try {
                Long userId = tokenProvider.getUserIdFromAccessToken(token);
                var user = userRepository.findById(userId).orElse(null);

                if (user != null && user.getIsActive() && !user.getIsDeleted()) {
                    UserPrincipal principal = UserPrincipal.from(user);
                    var auth = new UsernamePasswordAuthenticationToken(
                            principal, null, principal.getAuthorities());
                    auth.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
                    SecurityContextHolder.getContext().setAuthentication(auth);
                    log.debug("JWT authenticated: method={}, path={}, userId={}, email={}",
                            request.getMethod(), request.getRequestURI(), user.getId(), user.getEmail());
                } else {
                    SecurityContextHolder.clearContext();
                    log.warn("JWT rejected: method={}, path={}, userId={}, reason={}",
                            request.getMethod(), request.getRequestURI(), userId,
                            user == null ? "user not found" : "inactive or deleted user");
                }
            } catch (ExpiredJwtException ex) {
                log.warn("JWT rejected: method={}, path={}, reason=expired access token",
                        request.getMethod(), request.getRequestURI());
                authenticationEntryPoint.commence(
                        request,
                        response,
                        new JwtAuthenticationException("ACCESS_TOKEN_EXPIRED", "Access token expired")
                );
                return;
            } catch (JwtException | IllegalArgumentException ex) {
                log.warn("JWT rejected: method={}, path={}, reason=invalid access token, error={}",
                        request.getMethod(), request.getRequestURI(), ex.getMessage());
                authenticationEntryPoint.commence(
                        request,
                        response,
                        new JwtAuthenticationException("INVALID_ACCESS_TOKEN", "Invalid access token")
                );
                return;
            }
        } else {
            SecurityContextHolder.clearContext();
            log.debug("No JWT supplied: method={}, path={}", request.getMethod(), request.getRequestURI());
        }

        filterChain.doFilter(request, response);
    }

    private String extractToken(HttpServletRequest request) {
        String header = request.getHeader("Authorization");
        if (StringUtils.hasText(header) && header.startsWith("Bearer ")) {
            return header.substring(7);
        }
        return null;
    }
}
