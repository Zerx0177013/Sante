package health.app.service;

import java.util.List;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import health.app.entity.Etablissement;
import health.app.repositories.EtablissementRepository;

@Service
public class EtablissementService {
    private final EtablissementRepository etablissementRepository;

    public EtablissementService(EtablissementRepository etablissementRepository) {
        this.etablissementRepository = etablissementRepository;
    }

    public List<Etablissement> getAllEtablissement() {
        return etablissementRepository.findAll(Sort.by("nom"));
    }
}
