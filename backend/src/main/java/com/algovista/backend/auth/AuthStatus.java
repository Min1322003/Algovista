package com.algovista.backend.auth;

public record AuthStatus(
        boolean authenticated,
        boolean guest,
        boolean googleLoginEnabled,
        String displayName,
        String email) {
}
