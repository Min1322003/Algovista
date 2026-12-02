package com.algovista.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.algovista.backend.config.ApiException;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.oauth2.client.authentication.OAuth2AuthenticationToken;
import org.springframework.security.oauth2.core.user.DefaultOAuth2User;

class CurrentUserServiceTest {

    @Test
    void mapsGoogleSubjectToStableInternalIdentity() {
        var principal = new DefaultOAuth2User(
                List.of(new SimpleGrantedAuthority("ROLE_USER")),
                Map.of("sub", "google-subject", "name", "Ada", "email", "ada@example.com"),
                "sub");
        var authentication = new OAuth2AuthenticationToken(
                principal, principal.getAuthorities(), "google");

        assertThat(new CurrentUserService(false).resolve(authentication))
                .contains(new AuthenticatedUser("google:google-subject", "Ada", "ada@example.com", false));
    }

    @Test
    void localGuestIdentityIsAcceptedOnlyWhenExplicitlyEnabled() {
        var authentication = UsernamePasswordAuthenticationToken.authenticated(
                "learner-1",
                null,
                List.of(new SimpleGrantedAuthority("ROLE_LOCAL_GUEST")));

        assertThat(new CurrentUserService(false).resolve(authentication)).isEmpty();
        assertThat(new CurrentUserService(true).resolve(authentication))
                .contains(new AuthenticatedUser("learner-1", "Local guest", null, true));
    }

    @Test
    void anonymousAuthenticationCannotResolveToAUser() {
        var authentication = new AnonymousAuthenticationToken(
                "test-key", "anonymousUser", List.of(new SimpleGrantedAuthority("ROLE_ANONYMOUS")));

        assertThat(new CurrentUserService(true).resolve(authentication)).isEmpty();
        assertThatThrownBy(() -> new CurrentUserService(true).requireUserId(authentication))
                .isInstanceOf(ApiException.class)
                .hasMessage("Sign in to save lesson progress");
    }
}
