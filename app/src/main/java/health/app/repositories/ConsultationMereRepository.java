package health.app.repositories;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import health.app.entity.ConsultationMere;

public interface ConsultationMereRepository extends JpaRepository<ConsultationMere, Integer> {
    List<ConsultationMere> findByPatientIdOrderByDateConsultationDesc(Integer patientId);
}
