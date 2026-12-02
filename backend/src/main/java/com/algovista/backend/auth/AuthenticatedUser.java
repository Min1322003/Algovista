package com.algovista.backend.auth;

public record AuthenticatedUser(String id, String displayName, String email, boolean guest) {
}
