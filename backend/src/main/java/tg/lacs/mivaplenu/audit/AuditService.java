package tg.lacs.mivaplenu.audit;

import java.time.Instant;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuditService {

    private final AuditRepository audits;

    public AuditService(AuditRepository audits) {
        this.audits = audits;
    }

    @Transactional
    public void record(UUID actorId, String action, String targetType, UUID targetId, String details) {
        save(actorId, action, targetType, targetId, details);
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void recordFailure(String action) {
        save(null, action, "User", null, null);
    }

    private void save(UUID actorId, String action, String targetType, UUID targetId, String details) {
        AuditLog log = new AuditLog();
        log.setId(UUID.randomUUID());
        log.setActorId(actorId);
        log.setAction(action);
        log.setTargetType(targetType);
        log.setTargetId(targetId);
        log.setDetails(details);
        log.setCreatedAt(Instant.now());
        audits.save(log);
    }
}
