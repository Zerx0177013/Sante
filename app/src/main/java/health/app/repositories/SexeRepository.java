package health.app.repositories;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import health.app.entity.Sexe;

public interface SexeRepository extends JpaRepository<Sexe, Integer> {

    Optional<Sexe> findByLibelle(String libelle);
}
