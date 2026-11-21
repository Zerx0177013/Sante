package health.app.repositories;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import health.app.entity.Utilisateur;

public interface UtilisateurRepository extends JpaRepository<Utilisateur, Integer> {

    Optional<Utilisateur> findByEmail(String email);

    boolean existsByEmail(String email);

    Optional<Utilisateur> findByPatientId(Integer patientId);

    boolean existsByMotDePasse(String password);
}
