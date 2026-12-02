package com.algovista.backend;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest(properties = "algovista.auth.local-guest-enabled=false")
@AutoConfigureMockMvc
class SecurityAccessIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void lessonCatalogIsPublic() throws Exception {
        mockMvc.perform(get("/api/lessons"))
                .andExpect(status().isOk());
    }

    @Test
    void lessonContentIsPublic() throws Exception {
        mockMvc.perform(get("/api/lessons/dijkstra/activities/0"))
                .andExpect(status().isOk());
    }

    @Test
    void loopbackFrontendCanPreflightCredentialedProgressRequests() throws Exception {
        mockMvc.perform(options("/api/lessons/dijkstra/start")
                        .header("Origin", "http://127.0.0.1:5173")
                        .header("Access-Control-Request-Method", "POST")
                        .header("Access-Control-Request-Headers",
                                "content-type,x-local-guest,x-user-id,x-csrf-token"))
                .andExpect(status().isOk())
                .andExpect(header().string(
                        "Access-Control-Allow-Origin", "http://127.0.0.1:5173"));
    }

    @Test
    void clientSuppliedUserIdDoesNotAuthorizeProgressChanges() throws Exception {
        mockMvc.perform(post("/api/lessons/dijkstra/start")
                        .header("X-User-Id", "learner-from-client")
                        .with(csrf()))
                .andExpect(status().isUnauthorized());
    }
}
