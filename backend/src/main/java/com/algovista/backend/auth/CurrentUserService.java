package com.algovista.backend.auth;

import com.algovista.backend.config.ApiException;
import java.util.Optional;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.oauth2.client.authentication.OAuth2AuthenticationToken;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

@Component
public class CurrentUserService {

    private final boolean localGuestEnabled;

    public CurrentUserService(
            @Value("${algovista.auth.local-guest-enabled:false}") boolean localGuestEnabled) {
        this.localGuestEnabled = localGuestEnabled;
    }

    public Optional<AuthenticatedUser> resolve(Authentication authentication) {
        if (authentication == null
                || !authentication.isAuthenticated()
                || authentication instanceof AnonymousAuthenticationToken) {
            return Optional.empty();
        }

        if (authentication instanceof OAuth2AuthenticationToken oauth
                && "google".equals(oauth.getAuthorizedClientRegistrationId())) {
            OAuth2User principal = oauth.getPrincipal();
            String subject = principal.getAttribute("sub");
            if (!StringUtils.hasText(subject)) {
                return Optional.empty();
            }
            return Optional.of(new AuthenticatedUser(
                    "google:" + subject,
                    principal.getAttribute("name"),
                    principal.getAttribute("email"),
                    false));
        }

        if (localGuestEnabled && hasLocalGuestAuthority(authentication)) {
            return Optional.of(new AuthenticatedUser(authentication.getName(), "Local guest", null, true));
        }

        return Optional.empty();
    }

    public String requireUserId(Authentication authentication) {
        return resolve(authentication)
                .map(AuthenticatedUser::id)
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Sign in to save lesson progress"));
    }

    private static boolean hasLocalGuestAuthority(Authentication authentication) {
        return authentication.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .anyMatch("ROLE_LOCAL_GUEST"::equals);
    }
}
