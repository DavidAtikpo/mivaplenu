package tg.lacs.mivaplenu.user;

import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import tg.lacs.mivaplenu.security.AuthUser;
import tg.lacs.mivaplenu.security.CurrentUser;
import tg.lacs.mivaplenu.user.AuthDtos.AuthResponse;
import tg.lacs.mivaplenu.user.AuthDtos.LoginRequest;
import tg.lacs.mivaplenu.user.AuthDtos.RefreshRequest;
import tg.lacs.mivaplenu.user.AuthDtos.RegisterRequest;
import tg.lacs.mivaplenu.user.AuthDtos.UserResponse;

@RestController
@RequestMapping("/api/v1/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    public AuthResponse register(@Valid @RequestBody RegisterRequest request) {
        return authService.register(request);
    }

    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @PostMapping("/refresh")
    public AuthResponse refresh(@Valid @RequestBody RefreshRequest request) {
        return authService.refresh(request.refreshToken());
    }

    @PostMapping("/logout")
    public void logout(@Valid @RequestBody RefreshRequest request) {
        authService.logout(request.refreshToken());
    }

    @GetMapping("/me")
    public UserResponse me(@CurrentUser AuthUser user) {
        return authService.current(user.id());
    }
}
