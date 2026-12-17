package tg.lacs.mivaplenu;

import static org.assertj.core.api.Assertions.assertThat;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.BeforeEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.client.TestRestTemplate;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class AuthFlowTest {

    @DynamicPropertySource
    static void datasource(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", () -> "jdbc:postgresql://localhost:5433/mivaplenu_test");
        registry.add("spring.datasource.username", () -> "mivaplenu");
        registry.add("spring.datasource.password", () -> "mivaplenu");
        registry.add("app.admin.password", () -> "Admin-Dev-2026");
        registry.add("app.jwt.secret", () -> "test-only-secret-key-must-be-32b");
    }

    @Autowired
    private JdbcTemplate jdbc;

    @BeforeEach
    void cleanAccounts() {
        jdbc.update("DELETE FROM refresh_tokens");
        jdbc.update("DELETE FROM audit_logs");
        jdbc.update("DELETE FROM users WHERE role <> 'ADMIN'");
    }

    @Autowired
    private TestRestTemplate rest;

    @Autowired
    private ObjectMapper json;

    @Test
    void healthAndPilotCommunesArePublic() throws Exception {
        ResponseEntity<String> health = rest.getForEntity("/api/v1/health", String.class);
        assertThat(health.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(json.readTree(health.getBody()).get("status").asText()).isEqualTo("ok");

        ResponseEntity<String> communes = rest.getForEntity("/api/v1/reference/communes", String.class);
        assertThat(communes.getStatusCode()).isEqualTo(HttpStatus.OK);
        JsonNode list = json.readTree(communes.getBody());
        assertThat(list.isArray()).isTrue();
        assertThat(list).hasSize(2);
    }

    @Test
    void homeFeedIsPublic() throws Exception {
        ResponseEntity<String> home = rest.getForEntity("/api/v1/home", String.class);
        assertThat(home.getStatusCode()).isEqualTo(HttpStatus.OK);
        JsonNode body = json.readTree(home.getBody());
        assertThat(body.get("posts").isArray()).isTrue();
        assertThat(body.get("news").isArray()).isTrue();
        assertThat(body.get("events").isArray()).isTrue();
    }

    @Test
    void clientRegistersLogsInAndCannotListUsers() throws Exception {
        JsonNode session = register("Ama", "Koffi", "90111111", "ama@example.com", "CLIENT");
        assertThat(session.get("user").get("status").asText()).isEqualTo("ACTIVE");

        ResponseEntity<String> me = rest.exchange(
                "/api/v1/auth/me",
                HttpMethod.GET,
                bearer(session.get("accessToken").asText()),
                String.class);
        assertThat(me.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(json.readTree(me.getBody()).get("phone").asText()).isEqualTo("+22890111111");

        ResponseEntity<String> forbidden = rest.exchange(
                "/api/v1/admin/users",
                HttpMethod.GET,
                bearer(session.get("accessToken").asText()),
                String.class);
        assertThat(forbidden.getStatusCode()).isEqualTo(HttpStatus.FORBIDDEN);

        ResponseEntity<String> duplicate = rest.postForEntity(
                "/api/v1/auth/register",
                registerBody("Ama", "Koffi", "90111111", "other@example.com", "CLIENT"),
                String.class);
        assertThat(duplicate.getStatusCode()).isEqualTo(HttpStatus.CONFLICT);
    }

    @Test
    void artisanStaysPendingUntilAnAdminExists() throws Exception {
        JsonNode artisan = register("Kossi", "Mensah", "90222222", null, "ARTISAN");
        assertThat(artisan.get("user").get("status").asText()).isEqualTo("PENDING_VALIDATION");

        ResponseEntity<String> badPassword = rest.postForEntity(
                "/api/v1/auth/login",
                Map.of("identifier", "90222222", "password", "Wrong-999"),
                String.class);
        assertThat(badPassword.getStatusCode()).isEqualTo(HttpStatus.UNAUTHORIZED);

        ResponseEntity<String> adminLogin = rest.postForEntity(
                "/api/v1/auth/login",
                Map.of("identifier", "+22800000000", "password", "Admin-Dev-2026"),
                String.class);
        assertThat(adminLogin.getStatusCode()).isEqualTo(HttpStatus.OK);
        String adminToken = json.readTree(adminLogin.getBody()).get("accessToken").asText();

        ResponseEntity<String> users = rest.exchange(
                "/api/v1/admin/users",
                HttpMethod.GET,
                bearer(adminToken),
                String.class);
        assertThat(users.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(users.getBody()).contains("Kossi");
    }

    @Test
    void reusedRefreshTokenIsRejected() throws Exception {
        JsonNode session = register("Afi", "Lawson", "90333333", null, "APPRENTICE");
        String refresh = session.get("refreshToken").asText();

        ResponseEntity<String> rotated = rest.postForEntity(
                "/api/v1/auth/refresh",
                Map.of("refreshToken", refresh),
                String.class);
        assertThat(rotated.getStatusCode()).isEqualTo(HttpStatus.OK);

        ResponseEntity<String> reused = rest.postForEntity(
                "/api/v1/auth/refresh",
                Map.of("refreshToken", refresh),
                String.class);
        assertThat(reused.getStatusCode()).isEqualTo(HttpStatus.UNAUTHORIZED);
    }

    private JsonNode register(String first, String last, String phone, String email, String role) throws Exception {
        ResponseEntity<String> response = rest.postForEntity(
                "/api/v1/auth/register",
                registerBody(first, last, phone, email, role),
                String.class);
        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        return json.readTree(response.getBody());
    }

    private static Map<String, String> registerBody(
            String first, String last, String phone, String email, String role) {
        java.util.LinkedHashMap<String, String> body = new java.util.LinkedHashMap<>();
        body.put("firstName", first);
        body.put("lastName", last);
        body.put("phone", phone);
        if (email != null) {
            body.put("email", email);
        }
        body.put("password", "Secret123");
        body.put("role", role);
        return body;
    }

    private static HttpEntity<Void> bearer(String token) {
        HttpHeaders headers = new HttpHeaders();
        headers.setBearerAuth(token);
        return new HttpEntity<>(headers);
    }
}
