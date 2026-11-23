package health.app.service;

import org.springframework.stereotype.Service;

import health.app.entity.Utilisateur;
import health.app.repositories.UtilisateurRepository;

@Service 
public class UtilisateurService {
    private final UtilisateurRepository utilisateurRepository;

    public UtilisateurService(UtilisateurRepository utilisateurRepository) {
        this.utilisateurRepository = utilisateurRepository;
    }

    public Utilisateur getUtilisateurByEmail(String email) {
        return utilisateurRepository.findByEmail(email).orElse(null);
    }

}
