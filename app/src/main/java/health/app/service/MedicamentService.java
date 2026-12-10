package health.app.service;

import java.util.List;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import health.app.entity.Medicament;
import health.app.repositories.MedicamentRepository;

@Service
public class MedicamentService {
    private final MedicamentRepository medicamentRepository;

    public MedicamentService(MedicamentRepository medicamentRepository) {
        this.medicamentRepository = medicamentRepository;
    }

    public List<Medicament> getAllMedicament() {
        return medicamentRepository.findAll(Sort.by("nom"));
    }
}
