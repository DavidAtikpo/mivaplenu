package tg.lacs.mivaplenu.user;

import java.time.Instant;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service
public class TokenRevocationService {

    private final RefreshTokenRepository tokens;

    public TokenRevocationService(RefreshTokenRepository tokens) {
        this.tokens = tokens;
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void revokeAll(UUID userId) {
        tokens.revokeActiveForUser(userId, Instant.now());
    }
}
