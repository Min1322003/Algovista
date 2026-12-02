package com.algovista.backend.controller;

import com.algovista.backend.auth.AuthStatus;
import com.algovista.backend.auth.CurrentUserService;
import com.algovista.backend.config.GoogleOAuthConfiguration.GoogleOAuthAvailability;
import org.springframework.security.core.Authentication;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final CurrentUserService currentUserService;
    private final GoogleOAuthAvailability googleOAuthAvailability;

    public AuthController(
            CurrentUserService currentUserService,
            GoogleOAuthAvailability googleOAuthAvailability) {
        this.currentUserService = currentUserService;
        this.googleOAuthAvailability = googleOAuthAvailability;
    }

    @GetMapping("/me")
    public AuthStatus currentUser(Authentication authentication) {
        return currentUserService.resolve(authentication)
                .map(user -> new AuthStatus(
                        true,
                        user.guest(),
                        googleOAuthAvailability.enabled(),
                        user.displayName(),
                        user.email()))
                .orElseGet(() -> new AuthStatus(
                        false, false, googleOAuthAvailability.enabled(), null, null));
    }

    @GetMapping("/csrf")
    public CsrfResponse csrf(CsrfToken csrfToken) {
        return new CsrfResponse(csrfToken.getToken(), csrfToken.getHeaderName());
    }

    public record CsrfResponse(String token, String headerName) {
    }
}
