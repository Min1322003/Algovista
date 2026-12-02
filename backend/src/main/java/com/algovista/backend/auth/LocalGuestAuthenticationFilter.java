package com.algovista.backend.auth;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.filter.OncePerRequestFilter;

@Component
public class LocalGuestAuthenticationFilter extends OncePerRequestFilter {

    private final boolean enabled;

    public LocalGuestAuthenticationFilter(
            @Value("${algovista.auth.local-guest-enabled:false}") boolean enabled) {
        this.enabled = enabled;
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain) throws ServletException, IOException {
        var current = SecurityContextHolder.getContext().getAuthentication();
        if (enabled
                && (current == null || current instanceof AnonymousAuthenticationToken)
                && "true".equalsIgnoreCase(request.getHeader("X-Local-Guest"))
                && validUserId(request.getHeader("X-User-Id"))) {
            String userId = request.getHeader("X-User-Id").trim();
            var authentication = UsernamePasswordAuthenticationToken.authenticated(
                    userId,
                    null,
                    List.of(new SimpleGrantedAuthority("ROLE_LOCAL_GUEST")));
            authentication.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
            SecurityContextHolder.getContext().setAuthentication(authentication);
        }
        filterChain.doFilter(request, response);
    }

    private static boolean validUserId(String userId) {
        return StringUtils.hasText(userId) && userId.trim().length() <= 64;
    }
}
