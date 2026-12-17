package tg.lacs.mivaplenu.user;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.UUID;

public final class AuthDtos {

    private AuthDtos() {
    }

    public record RegisterRequest(
            @NotBlank(message = "Le prénom est obligatoire.")
            @Size(min = 2, max = 80, message = "Le prénom doit contenir entre 2 et 80 caractères.")
            String firstName,
            @NotBlank(message = "Le nom est obligatoire.")
            @Size(min = 2, max = 80, message = "Le nom doit contenir entre 2 et 80 caractères.")
            String lastName,
            @NotBlank(message = "Le numéro de téléphone est obligatoire.")
            String phone,
            String email,
            @NotBlank(message = "Le mot de passe est obligatoire.")
            String password,
            @NotNull(message = "Le rôle est obligatoire.")
            UserRole role
    ) {
    }

    public record LoginRequest(
            @NotBlank(message = "Indiquez votre téléphone ou votre e-mail.")
            String identifier,
            @NotBlank(message = "Le mot de passe est obligatoire.")
            String password
    ) {
    }

    public record RefreshRequest(
            @NotBlank(message = "Le jeton de session est obligatoire.")
            String refreshToken
    ) {
    }

    public record UserResponse(
            UUID id,
            String firstName,
            String lastName,
            String phone,
            String email,
            UserRole role,
            AccountStatus status
    ) {
        public static UserResponse from(UserAccount user) {
            return new UserResponse(
                    user.getId(),
                    user.getFirstName(),
                    user.getLastName(),
                    user.getPhone(),
                    user.getEmail(),
                    user.getRole(),
                    user.getStatus());
        }
    }

    public record AuthResponse(
            String accessToken,
            String refreshToken,
            long expiresInSeconds,
            UserResponse user
    ) {
    }
}
