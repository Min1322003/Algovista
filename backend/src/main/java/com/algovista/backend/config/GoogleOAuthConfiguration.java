package com.algovista.backend.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.oauth2.client.CommonOAuth2Provider;
import org.springframework.security.oauth2.client.registration.ClientRegistration;
import org.springframework.security.oauth2.client.registration.ClientRegistrationRepository;
import org.springframework.security.oauth2.client.registration.InMemoryClientRegistrationRepository;
import org.springframework.util.StringUtils;

@Configuration
public class GoogleOAuthConfiguration {

    @Bean
    public GoogleOAuthAvailability googleOAuthAvailability(
            @Value("${GOOGLE_CLIENT_ID:}") String clientId,
            @Value("${GOOGLE_CLIENT_SECRET:}") String clientSecret) {
        boolean hasClientId = StringUtils.hasText(clientId);
        boolean hasClientSecret = StringUtils.hasText(clientSecret);
        if (hasClientId != hasClientSecret) {
            throw new IllegalStateException("Set both GOOGLE_CLIENT_ID and GOOGLE_CLIENT_SECRET");
        }
        return new GoogleOAuthAvailability(hasClientId);
    }

    @Bean
    public ClientRegistrationRepository clientRegistrationRepository(
            GoogleOAuthAvailability availability,
            @Value("${GOOGLE_CLIENT_ID:}") String clientId,
            @Value("${GOOGLE_CLIENT_SECRET:}") String clientSecret) {
        if (!availability.enabled()) {
            return registrationId -> null;
        }
        ClientRegistration google = CommonOAuth2Provider.GOOGLE.getBuilder("google")
                .clientId(clientId)
                .clientSecret(clientSecret)
                .scope("openid", "profile", "email")
                .build();
        return new InMemoryClientRegistrationRepository(google);
    }

    public record GoogleOAuthAvailability(boolean enabled) {
    }
}
