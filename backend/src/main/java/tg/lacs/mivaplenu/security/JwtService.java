package tg.lacs.mivaplenu.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Date;
import java.util.UUID;
import javax.crypto.SecretKey;
import org.springframework.stereotype.Service;
import tg.lacs.mivaplenu.config.AppProperties;
import tg.lacs.mivaplenu.user.AccountStatus;
import tg.lacs.mivaplenu.user.UserAccount;
import tg.lacs.mivaplenu.user.UserRole;

@Service
public class JwtService {

    private final SecretKey key;
    private final int accessMinutes;

    public JwtService(AppProperties properties) {
        String secret = properties.getJwt().getSecret();
        if (secret == null || secret.length() < 32) {
            throw new IllegalStateException("app.jwt.secret doit contenir au moins 32 caractères.");
        }
        this.key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.accessMinutes = properties.getJwt().getAccessMinutes();
    }

    public String issue(UserAccount user) {
        Instant now = Instant.now();
        Instant exp = now.plusSeconds(accessMinutes * 60L);
        return Jwts.builder()
                .subject(user.getId().toString())
                .claim("role", user.getRole().name())
                .claim("status", user.getStatus().name())
                .issuedAt(Date.from(now))
                .expiration(Date.from(exp))
                .signWith(key)
                .compact();
    }

    public AuthUser parse(String token) {
        Claims claims = Jwts.parser()
                .verifyWith(key)
                .build()
                .parseSignedClaims(token)
                .getPayload();
        return new AuthUser(
                UUID.fromString(claims.getSubject()),
                UserRole.valueOf(claims.get("role", String.class)),
                AccountStatus.valueOf(claims.get("status", String.class)));
    }
}
