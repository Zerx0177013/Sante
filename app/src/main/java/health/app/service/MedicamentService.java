package health.app.service;

import java.util.List;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import health.app.dto.MedicamentFormDto;
import health.app.entity.Medicament;
import health.app.repositories.MedicamentRepository;
import health.app.repositories.OrdonnanceFilleRepository;

@Service
public class MedicamentService {
    private final MedicamentRepository medicamentRepository;
    private final OrdonnanceFilleRepository ordonnanceFilleRepository;

    public MedicamentService(MedicamentRepository medicamentRepository,
            OrdonnanceFilleRepository ordonnanceFilleRepository) {
        this.medicamentRepository = medicamentRepository;
        this.ordonnanceFilleRepository = ordonnanceFilleRepository;
    }

    public List<Medicament> getAllMedicament() {
        return medicamentRepository.findAll(Sort.by("nom"));
    }

    public Medicament getMedicamentById(Integer id) {
        if (id == null) {
            return null;
        }
        return medicamentRepository.findById(id).orElse(null);
    }

    // nombre de lignes d'ordonnance qui prescrivent ce medicament
    public long nombrePrescriptions(Integer idMedicament) {
        return ordonnanceFilleRepository.countByMedicamentId(idMedicament);
    }

    public MedicamentFormDto toFormDto(Medicament medicament) {
        MedicamentFormDto dto = new MedicamentFormDto();
        dto.setId(medicament.getId());
        dto.setNom(medicament.getNom());
        dto.setDescription(medicament.getDescription());
        return dto;
    }

    @Transactional
    public Medicament creerMedicament(MedicamentFormDto form) {
        valider(form, true);
        verifierNomLibre(form.getNom(), null);

        Medicament medicament = new Medicament();
        remplirMedicament(medicament, form);
        return medicamentRepository.save(medicament);
    }

    @Transactional
    public Medicament modifierMedicament(MedicamentFormDto form) {
        valider(form, false);

        Medicament medicament = medicamentRepository.findById(form.getId())
                .orElseThrow(() -> new IllegalArgumentException("Médicament introuvable"));
        verifierNomLibre(form.getNom(), medicament.getId());

        remplirMedicament(medicament, form);
        return medicamentRepository.save(medicament);
    }

    @Transactional
    public void supprimerMedicament(Integer id) {
        Medicament medicament = getMedicamentById(id);
        if (medicament == null) {
            throw new IllegalArgumentException("Médicament introuvable");
        }
        // la FK ordonnanceFille.idMedicament bloquerait la suppression
        if (nombrePrescriptions(id) > 0) {
            throw new IllegalArgumentException(
                    "Ce médicament figure sur des ordonnances : il ne peut pas être supprimé");
        }
        medicamentRepository.delete(medicament);
    }

    private void verifierNomLibre(String nom, Integer idActuel) {
        medicamentRepository.findByNomIgnoreCase(nom).ifPresent(existant -> {
            if (!existant.getId().equals(idActuel)) {
                throw new IllegalArgumentException("Un médicament porte déjà ce nom");
            }
        });
    }

    private void remplirMedicament(Medicament medicament, MedicamentFormDto form) {
        medicament.setNom(form.getNom());
        medicament.setDescription(estVide(form.getDescription()) ? null : form.getDescription().trim());
    }

    private void valider(MedicamentFormDto form, boolean creation) {
        if (!creation && form.getId() == null) {
            throw new IllegalArgumentException("Médicament introuvable");
        }
        if (estVide(form.getNom())) {
            throw new IllegalArgumentException("Le nom est obligatoire");
        }
        form.setNom(form.getNom().trim());
        if (form.getNom().length() > 255) {
            throw new IllegalArgumentException("Le nom ne doit pas dépasser 255 caractères");
        }
    }

    private boolean estVide(String s) {
        return s == null || s.isBlank();
    }
}
