package health.app.repositories;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import health.app.entity.Medecin;

public interface MedecinRepository extends JpaRepository<Medecin, Integer> {

    Optional<Medecin> findByUtilisateurId(Integer utilisateurId);
}
