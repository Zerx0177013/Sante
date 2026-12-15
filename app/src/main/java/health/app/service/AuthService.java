package health.app.service;

import java.util.Optional;

import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

import health.app.dto.LoginFormDto;
import health.app.entity.Utilisateur;
import health.app.repositories.UtilisateurRepository;

@Service
public class AuthService {
    private final UtilisateurRepository utilisateurRepository;
    private final BCryptPasswordEncoder encoder;

    public AuthService(UtilisateurRepository utilisateurRepository) {
        this.utilisateurRepository = utilisateurRepository;
        this.encoder = new BCryptPasswordEncoder();
    }

    public boolean isEmailRegistered(String email) {
        return utilisateurRepository.existsByEmail(email);
    }

    public boolean isPasswordTrue(String typedPassword, String storedPassword) {
        if (typedPassword == null || storedPassword == null) {
            return false;
        }
        if (storedPassword.startsWith("$2")) {
            return encoder.matches(typedPassword, storedPassword);
        }
        return storedPassword.equals(typedPassword);
    }

    public boolean auth(LoginFormDto loginFormDto) {
        if (loginFormDto.getEmail() == null) {
            return false;
        }
        // même format qu'à l'enregistrement (cf. PatientService.valider) ;
        // le dto est modifié pour que AuthController recharge l'utilisateur avec le même email
        loginFormDto.setEmail(loginFormDto.getEmail().trim().toLowerCase());

        Optional<Utilisateur> u = utilisateurRepository.findByEmail(loginFormDto.getEmail());

        if (u.isEmpty()) {
            return false;
        }

        Utilisateur utilisateur = u.get();
        return isPasswordTrue(loginFormDto.getPassword(), utilisateur.getMotDePasse());
    }

    public String hash(String rawPassword) {
        return encoder.encode(rawPassword);
    }
}
