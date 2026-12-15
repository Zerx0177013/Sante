package health.app.repositories;

import org.springframework.data.jpa.repository.JpaRepository;

import health.app.entity.Parametre;

public interface ParametreRepository extends JpaRepository<Parametre, Integer> {
    
}
