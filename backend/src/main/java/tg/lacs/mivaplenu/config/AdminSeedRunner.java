package tg.lacs.mivaplenu.config;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import tg.lacs.mivaplenu.common.PhoneNumbers;
import tg.lacs.mivaplenu.user.AccountStatus;
import tg.lacs.mivaplenu.user.UserAccount;
import tg.lacs.mivaplenu.user.UserRepository;
import tg.lacs.mivaplenu.user.UserRole;

@Component
public class AdminSeedRunner implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(AdminSeedRunner.class);

    private final UserRepository users;
    private final PasswordEncoder passwordEncoder;
    private final AppProperties properties;

    public AdminSeedRunner(UserRepository users, PasswordEncoder passwordEncoder, AppProperties properties) {
        this.users = users;
        this.passwordEncoder = passwordEncoder;
        this.properties = properties;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (users.existsByRole(UserRole.ADMIN)) {
            return;
        }
        AppProperties.Admin admin = properties.getAdmin();
        UserAccount account = new UserAccount();
        account.setPhone(PhoneNumbers.normalize(admin.getPhone()));
        account.setEmail(admin.getEmail().trim().toLowerCase());
        account.setPasswordHash(passwordEncoder.encode(admin.getPassword()));
        account.setFirstName(admin.getFirstName());
        account.setLastName(admin.getLastName());
        account.setRole(UserRole.ADMIN);
        account.setStatus(AccountStatus.ACTIVE);
        users.save(account);
        log.info("Compte administrateur initial créé pour {}", account.getEmail());
    }
}
