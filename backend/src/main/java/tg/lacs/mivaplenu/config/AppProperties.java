package tg.lacs.mivaplenu.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "app")
public class AppProperties {

    private final Jwt jwt = new Jwt();
    private final Admin admin = new Admin();

    public Jwt getJwt() {
        return jwt;
    }

    public Admin getAdmin() {
        return admin;
    }

    public static class Jwt {
        private String secret;
        private int accessMinutes = 30;
        private int refreshDays = 14;

        public String getSecret() {
            return secret;
        }

        public void setSecret(String secret) {
            this.secret = secret;
        }

        public int getAccessMinutes() {
            return accessMinutes;
        }

        public void setAccessMinutes(int accessMinutes) {
            this.accessMinutes = accessMinutes;
        }

        public int getRefreshDays() {
            return refreshDays;
        }

        public void setRefreshDays(int refreshDays) {
            this.refreshDays = refreshDays;
        }
    }

    public static class Admin {
        private String email;
        private String phone;
        private String password;
        private String firstName = "Admin";
        private String lastName = "Mivaplenu";

        public String getEmail() {
            return email;
        }

        public void setEmail(String email) {
            this.email = email;
        }

        public String getPhone() {
            return phone;
        }

        public void setPhone(String phone) {
            this.phone = phone;
        }

        public String getPassword() {
            return password;
        }

        public void setPassword(String password) {
            this.password = password;
        }

        public String getFirstName() {
            return firstName;
        }

        public void setFirstName(String firstName) {
            this.firstName = firstName;
        }

        public String getLastName() {
            return lastName;
        }

        public void setLastName(String lastName) {
            this.lastName = lastName;
        }
    }
}
