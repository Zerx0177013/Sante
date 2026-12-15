package health.app.repositories;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import health.app.entity.OrdonnanceMere;

public interface OrdonnanceMereRepository extends JpaRepository<OrdonnanceMere, Integer> {

    Optional<OrdonnanceMere> findByConsultationMereId(Integer consultationMereId);
}
