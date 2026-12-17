package tg.lacs.mivaplenu.common;

public final class PasswordPolicy {

    private PasswordPolicy() {
    }

    public static void check(String password) {
        if (password == null || password.length() < 8 || password.length() > 72
                || password.chars().noneMatch(Character::isLetter)
                || password.chars().noneMatch(Character::isDigit)) {
            throw new ApiException(
                    400,
                    "VALIDATION",
                    "Le mot de passe doit contenir au moins 8 caractères, une lettre et un chiffre.");
        }
    }
}
