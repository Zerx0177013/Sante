package health.app.service;

import java.util.List;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import health.app.entity.Parametre;
import health.app.repositories.ParametreRepository;

@Service
public class ParametreService {
    private final ParametreRepository parametreRepository;

    public ParametreService(ParametreRepository parametreRepository) {
        this.parametreRepository = parametreRepository;
    }

    public List<Parametre> getAllParametre() {
        return parametreRepository.findAll(Sort.by("nom"));
    }
}
