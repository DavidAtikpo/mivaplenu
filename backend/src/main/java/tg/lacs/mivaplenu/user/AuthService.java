package tg.lacs.mivaplenu.user;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Base64;
import java.util.HexFormat;
import java.util.Locale;
import java.util.Optional;
import java.util.UUID;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tg.lacs.mivaplenu.audit.AuditService;
import tg.lacs.mivaplenu.common.ApiException;
import tg.lacs.mivaplenu.common.PasswordPolicy;
import tg.lacs.mivaplenu.common.PhoneNumbers;
import tg.lacs.mivaplenu.config.AppProperties;
import tg.lacs.mivaplenu.security.JwtService;
import tg.lacs.mivaplenu.security.LoginGuard;
import tg.lacs.mivaplenu.user.AuthDtos.AuthResponse;
import tg.lacs.mivaplenu.user.AuthDtos.LoginRequest;
import tg.lacs.mivaplenu.user.AuthDtos.RegisterRequest;
import tg.lacs.mivaplenu.user.AuthDtos.UserResponse;

@Service
public class AuthService {

    private static final SecureRandom RANDOM = new SecureRandom();

    private final UserRepository users;
    private final RefreshTokenRepository tokens;
    private final TokenRevocationService revocation;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final AuditService audit;
    private final LoginGuard loginGuard;
    private final AppProperties properties;

    public AuthService(
            UserRepository users,
            RefreshTokenRepository tokens,
            TokenRevocationService revocation,
            PasswordEncoder passwordEncoder,
            JwtService jwtService,
            AuditService audit,
            LoginGuard loginGuard,
            AppProperties properties) {
        this.users = users;
        this.tokens = tokens;
        this.revocation = revocation;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.audit = audit;
        this.loginGuard = loginGuard;
        this.properties = properties;
    }

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        if (request.role() == UserRole.ADMIN) {
            throw new ApiException(403, "FORBIDDEN", "Ce rôle ne peut pas être choisi à l'inscription.");
        }
        String phone = PhoneNumbers.normalize(request.phone());
        String email = normalizeEmail(request.email());
        PasswordPolicy.check(request.password());
        requireName(request.firstName(), "prénom");
        requireName(request.lastName(), "nom");
        if (users.existsByPhone(phone) || (email != null && users.existsByEmailIgnoreCase(email))) {
            throw new ApiException(409, "CONFLICT", "Un compte existe déjà avec ces coordonnées.");
        }

        UserAccount user = new UserAccount();
        user.setPhone(phone);
        user.setEmail(email);
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        user.setFirstName(request.firstName().trim());
        user.setLastName(request.lastName().trim());
        user.setRole(request.role());
        user.setStatus(opensImmediately(request.role())
                ? AccountStatus.ACTIVE
                : AccountStatus.PENDING_VALIDATION);
        users.saveAndFlush(user);
        audit.record(user.getId(), "USER_REGISTERED", "User", user.getId(), "role=" + user.getRole().name());
        return issue(user);
    }

    @Transactional
    public AuthResponse login(LoginRequest request) {
        String key = request.identifier().trim().toLowerCase(Locale.ROOT);
        loginGuard.assertAllowed(key);
        Optional<UserAccount> found = findByIdentifier(request.identifier());
        if (found.isEmpty() || !passwordEncoder.matches(request.password(), found.get().getPasswordHash())) {
            loginGuard.failure(key);
            audit.recordFailure("USER_LOGIN_FAILED");
            throw new ApiException(401, "AUTH", "Identifiants incorrects.");
        }
        UserAccount user = found.get();
        assertCanAuthenticate(user);
        loginGuard.success(key);
        audit.record(user.getId(), "USER_LOGIN", "User", user.getId(), null);
        return issue(user);
    }

    @Transactional
    public AuthResponse refresh(String rawRefreshToken) {
        RefreshToken stored = tokens.findWithUserByTokenHash(sha256(rawRefreshToken))
                .orElseThrow(() -> new ApiException(401, "SESSION", "Session expirée. Reconnectez-vous."));
        if (stored.getRevokedAt() != null) {
            revocation.revokeAll(stored.getUser().getId());
            throw new ApiException(401, "SESSION", "Session expirée. Reconnectez-vous.");
        }
        if (stored.getExpiresAt().isBefore(Instant.now())) {
            throw new ApiException(401, "SESSION", "Session expirée. Reconnectez-vous.");
        }
        assertCanAuthenticate(stored.getUser());
        stored.setRevokedAt(Instant.now());
        return issue(stored.getUser());
    }

    @Transactional
    public void logout(String rawRefreshToken) {
        tokens.findWithUserByTokenHash(sha256(rawRefreshToken)).ifPresent(token -> {
            token.setRevokedAt(Instant.now());
            audit.record(token.getUser().getId(), "USER_LOGOUT", "User", token.getUser().getId(), null);
        });
    }

    @Transactional(readOnly = true)
    public UserResponse current(UUID userId) {
        UserAccount user = users.findById(userId)
                .orElseThrow(() -> new ApiException(401, "AUTH", "Authentification requise."));
        assertCanAuthenticate(user);
        return UserResponse.from(user);
    }

    private AuthResponse issue(UserAccount user) {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        String raw = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        Instant now = Instant.now();
        RefreshToken token = new RefreshToken();
        token.setId(UUID.randomUUID());
        token.setUser(user);
        token.setTokenHash(sha256(raw));
        token.setCreatedAt(now);
        token.setExpiresAt(now.plus(properties.getJwt().getRefreshDays(), ChronoUnit.DAYS));
        tokens.save(token);
        return new AuthResponse(
                jwtService.issue(user),
                raw,
                properties.getJwt().getAccessMinutes() * 60L,
                UserResponse.from(user));
    }

    private Optional<UserAccount> findByIdentifier(String identifier) {
        String trimmed = identifier.trim();
        if (trimmed.contains("@")) {
            return users.findByEmailIgnoreCase(trimmed.toLowerCase(Locale.ROOT));
        }
        try {
            return users.findByPhone(PhoneNumbers.normalize(trimmed));
        } catch (ApiException ex) {
            return Optional.empty();
        }
    }

    private static void assertCanAuthenticate(UserAccount user) {
        if (user.getStatus() == AccountStatus.SUSPENDED) {
            throw new ApiException(403, "FORBIDDEN", "Ce compte est suspendu.");
        }
        if (user.getStatus() == AccountStatus.REJECTED) {
            throw new ApiException(403, "FORBIDDEN", "Ce compte a été refusé.");
        }
    }

    private static boolean opensImmediately(UserRole role) {
        return role == UserRole.CLIENT || role == UserRole.APPRENTICE;
    }

    private static String normalizeEmail(String email) {
        if (email == null || email.isBlank()) {
            return null;
        }
        String value = email.trim().toLowerCase(Locale.ROOT);
        if (!value.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) {
            throw new ApiException(400, "VALIDATION", "L'adresse e-mail n'est pas valable.");
        }
        return value;
    }

    private static void requireName(String value, String label) {
        String trimmed = value == null ? "" : value.trim();
        if (!trimmed.matches("^[\\p{L}][\\p{L} '\\-]{1,79}$")) {
            throw new ApiException(400, "VALIDATION", "Le " + label + " contient des caractères non acceptés.");
        }
    }

    static String sha256(String raw) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(raw.getBytes(java.nio.charset.StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException(ex);
        }
    }
}
