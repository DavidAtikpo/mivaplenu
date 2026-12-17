package tg.lacs.mivaplenu.security;

import java.util.UUID;
import tg.lacs.mivaplenu.user.AccountStatus;
import tg.lacs.mivaplenu.user.UserRole;

public record AuthUser(UUID id, UserRole role, AccountStatus status) {
}
