package tg.lacs.mivaplenu.security;

import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import org.springframework.stereotype.Component;
import tg.lacs.mivaplenu.common.ApiException;

@Component
public class LoginGuard {

    private static final int MAX_FAILURES = 8;
    private static final Duration WINDOW = Duration.ofMinutes(15);
    private final Map<String, Failure> failures = new ConcurrentHashMap<>();

    public void assertAllowed(String key) {
        Failure failure = failures.get(key);
        if (failure != null
                && failure.count >= MAX_FAILURES
                && failure.start.plus(WINDOW).isAfter(Instant.now())) {
            throw new ApiException(429, "RATE_LIMIT", "Trop de tentatives. Réessayez dans quelques minutes.");
        }
    }

    public void failure(String key) {
        Instant now = Instant.now();
        failures.compute(key, (ignored, current) -> {
            if (current == null || current.start.plus(WINDOW).isBefore(now)) {
                return new Failure(now, 1);
            }
            current.count++;
            return current;
        });
    }

    public void success(String key) {
        failures.remove(key);
    }

    private static final class Failure {
        private final Instant start;
        private int count;

        private Failure(Instant start, int count) {
            this.start = start;
            this.count = count;
        }
    }
}
