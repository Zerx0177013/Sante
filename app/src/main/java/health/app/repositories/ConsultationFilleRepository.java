package health.app.repositories;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import health.app.entity.ConsultationFille;

public interface ConsultationFilleRepository extends JpaRepository<ConsultationFille, Integer> {

    List<ConsultationFille> findByConsultationMereId(Integer consultationMereId);
}
