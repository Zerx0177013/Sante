package health.app.repositories;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import health.app.entity.OrdonnanceFille;

public interface OrdonnanceFilleRepository extends JpaRepository<OrdonnanceFille, Integer> {

    List<OrdonnanceFille> findByOrdonnanceMereId(Integer ordonnanceMereId);

    long countByMedicamentId(Integer medicamentId);
}
