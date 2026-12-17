package tg.lacs.mivaplenu.config;

import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

@Component
public class ProductionSecretsGuard implements ApplicationRunner {

    private final Environment environment;
    private final AppProperties properties;

    public ProductionSecretsGuard(Environment environment, AppProperties properties) {
        this.environment = environment;
        this.properties = properties;
    }

    @Override
    public void run(ApplicationArguments args) {
        boolean prod = false;
        for (String profile : environment.getActiveProfiles()) {
            if ("prod".equals(profile)) {
                prod = true;
                break;
            }
        }
        if (!prod) {
            return;
        }
        String secret = properties.getJwt().getSecret();
        String password = properties.getAdmin().getPassword();
        if (secret == null || secret.startsWith("dev-only") || secret.length() < 32
                || password == null || password.startsWith("ChangeMe")) {
            throw new IllegalStateException(
                    "Profil prod : définissez JWT_SECRET et ADMIN_PASSWORD en dehors des valeurs de développement.");
        }
    }
}
