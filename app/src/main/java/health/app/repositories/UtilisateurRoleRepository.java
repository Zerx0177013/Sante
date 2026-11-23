package health.app.repositories;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import health.app.entity.UtilisateurRole;

public interface UtilisateurRoleRepository extends JpaRepository<UtilisateurRole, Integer> {
    Optional<UtilisateurRole> findByLibelle(String libelle);
}
