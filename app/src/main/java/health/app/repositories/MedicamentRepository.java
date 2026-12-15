package health.app.repositories;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import health.app.entity.Medicament;

public interface MedicamentRepository extends JpaRepository<Medicament, Integer> {

    Optional<Medicament> findByNomIgnoreCase(String nom);
}
