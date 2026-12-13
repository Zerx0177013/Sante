package health.app.service;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import health.app.dto.ConsultationDetailDto;
import health.app.dto.ConsultationFormDto;
import health.app.dto.OrdonnanceLigne;
import health.app.dto.ParametreLigne;
import health.app.entity.ConsultationFille;
import health.app.entity.ConsultationMere;
import health.app.entity.Etablissement;
import health.app.entity.Medecin;
import health.app.entity.Medicament;
import health.app.entity.OrdonnanceFille;
import health.app.entity.OrdonnanceMere;
import health.app.entity.Parametre;
import health.app.entity.Patient;
import health.app.entity.Utilisateur;
import health.app.repositories.ConsultationMereRepository;
import health.app.repositories.EtablissementRepository;
import health.app.repositories.MedecinRepository;
import health.app.repositories.MedicamentRepository;
import health.app.repositories.OrdonnanceMereRepository;
import health.app.repositories.ParametreRepository;
import health.app.repositories.PatientRepository;
import health.app.repositories.UtilisateurRepository;

@Service
public class ConsultationService {
    private final ConsultationMereRepository consultationMereRepository;
    private final OrdonnanceMereRepository ordonnanceMereRepository;
    private final PatientRepository patientRepository;
    private final EtablissementRepository etablissementRepository;
    private final MedecinRepository medecinRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final ParametreRepository parametreRepository;
    private final MedicamentRepository medicamentRepository;

    public ConsultationService(ConsultationMereRepository consultationMereRepository,
            OrdonnanceMereRepository ordonnanceMereRepository,
            PatientRepository patientRepository,
            EtablissementRepository etablissementRepository,
            MedecinRepository medecinRepository,
            UtilisateurRepository utilisateurRepository,
            ParametreRepository parametreRepository,
            MedicamentRepository medicamentRepository) {
        this.consultationMereRepository = consultationMereRepository;
        this.ordonnanceMereRepository = ordonnanceMereRepository;
        this.patientRepository = patientRepository;
        this.etablissementRepository = etablissementRepository;
        this.medecinRepository = medecinRepository;
        this.utilisateurRepository = utilisateurRepository;
        this.parametreRepository = parametreRepository;
        this.medicamentRepository = medicamentRepository;
    }

    public List<ConsultationMere> getConsultations(Patient patient) {
        if (patient == null) {
            throw new IllegalArgumentException("Le patient est obligatoire");
        }
        return consultationMereRepository.findByPatientIdOrderByDateConsultationDesc(patient.getId());
    }

    public ConsultationDetailDto getConsultationDetailById(Integer id) {
        // return consultationMereRepository.findById(id)
        //         .orElseThrow(() -> new IllegalArgumentException("Consultation introuvable"));

        ConsultationMere consultation = consultationMereRepository.findById(id).orElse(null);
        if (consultation == null) {
            throw new IllegalArgumentException("Consultation introuvable");
        }
        ConsultationDetailDto dto = new ConsultationDetailDto();
        dto.setId(consultation.getId());
        dto.setDateConsultation(consultation.getDateConsultation());
        dto.setPatient(consultation.getPatient());
        dto.setMedecin(consultation.getMedecin());
        dto.setEtablissement(consultation.getEtablissement());
        dto.setOrdonnanceMere(consultation.getOrdonnanceMere());
        dto.setMesuresParametres(consultation.getConsultationFilles());
        return dto;
    }

    public List<ConsultationMere> getAllConsultation() {
        return consultationMereRepository.findAll(Sort.by(Sort.Direction.DESC, "dateConsultation"));
    }

    @Transactional
    public ConsultationMere creerConsultation(ConsultationFormDto form, String emailMedecin) {
        valider(form);

        Medecin medecin = getMedecinByEmail(emailMedecin);
        Patient patient = patientRepository.findById(form.getIdPatient())
                .orElseThrow(() -> new IllegalArgumentException("Patient introuvable"));
        Etablissement etablissement = etablissementRepository.findById(form.getIdEtablissement())
                .orElseThrow(() -> new IllegalArgumentException("Établissement introuvable"));

        ConsultationMere consultation = new ConsultationMere();
        consultation.setPatient(patient);
        consultation.setMedecin(medecin);
        consultation.setEtablissement(etablissement);

        List<ConsultationFille> filles = new ArrayList<>();
        for (ParametreLigne ligne : form.getParametres()) {
            Parametre parametre = parametreRepository.findById(ligne.getIdParametre())
                    .orElseThrow(() -> new IllegalArgumentException("Paramètre introuvable"));
            ConsultationFille fille = new ConsultationFille();
            fille.setConsultationMere(consultation);
            fille.setParametre(parametre);
            fille.setValeur(ligne.getValeur());
            filles.add(fille);
        }
        consultation.setConsultationFilles(filles);
        consultation = consultationMereRepository.save(consultation);

        // ordonnance seulement s'il y a au moins une ligne
        if (!form.getOrdonnances().isEmpty()) {
            OrdonnanceMere ordonnance = new OrdonnanceMere();
            ordonnance.setConsultationMere(consultation);

            List<OrdonnanceFille> lignes = new ArrayList<>();
            for (OrdonnanceLigne ligne : form.getOrdonnances()) {
                Medicament medicament = medicamentRepository.findById(ligne.getIdMedicament())
                        .orElseThrow(() -> new IllegalArgumentException("Médicament introuvable"));
                OrdonnanceFille fille = new OrdonnanceFille();
                fille.setOrdonnanceMere(ordonnance);
                fille.setMedicament(medicament);
                fille.setPosologie(ligne.getPosologie());
                fille.setNbJours(ligne.getNbJours());
                lignes.add(fille);
            }
            ordonnance.setOrdonnanceFilles(lignes);
            ordonnanceMereRepository.save(ordonnance);
        }

        return consultation;
    }

    private Medecin getMedecinByEmail(String email) {
        if (estVide(email)) {
            throw new IllegalStateException("Aucun médecin connecté");
        }
        Utilisateur utilisateur = utilisateurRepository.findByEmail(email)
                .orElseThrow(() -> new IllegalStateException("Utilisateur introuvable"));
        return medecinRepository.findByUtilisateurId(utilisateur.getId())
                .orElseThrow(() -> new IllegalStateException("Ce compte n'est pas lié à un médecin"));
    }

    public void valider(ConsultationFormDto form) {
        if (form.getIdPatient() == null) {
            throw new IllegalArgumentException("Le patient est obligatoire");
        }
        if (form.getIdEtablissement() == null) {
            throw new IllegalArgumentException("L'établissement est obligatoire");
        }
        validerParametres(form);
        validerOrdonnances(form);
    }

    // -> ConsultationFille
    private void validerParametres(ConsultationFormDto form) {
        List<ParametreLigne> saisis = new ArrayList<>();
        Set<Integer> vus = new HashSet<>();

        if (form.getParametres() != null) {
            for (ParametreLigne ligne : form.getParametres()) {
                if (ligne == null || ligne.getValeur() == null) {
                    continue;
                }
                if (ligne.getIdParametre() == null) {
                    throw new IllegalArgumentException("Paramètre invalide");
                }
                if (ligne.getValeur().isNaN() || ligne.getValeur().isInfinite() || ligne.getValeur() < 0) {
                    throw new IllegalArgumentException("La valeur d'un paramètre doit être un nombre positif");
                }
                if (ligne.getValeur() >= 100_000_000) {
                    throw new IllegalArgumentException("La valeur d'un paramètre est trop grande");
                }
                if (!vus.add(ligne.getIdParametre())) {
                    throw new IllegalArgumentException("Un paramètre est saisi deux fois");
                }
                saisis.add(ligne);
            }
        }

        if (saisis.isEmpty()) {
            throw new IllegalArgumentException("Saisissez au moins un paramètre");
        }
        form.setParametres(saisis);
    }

    // -> OrdonnanceFille; an empty prescription is allowed
    private void validerOrdonnances(ConsultationFormDto form) {
        List<OrdonnanceLigne> lignes = new ArrayList<>();
        Set<Integer> vus = new HashSet<>();

        if (form.getOrdonnances() != null) {
            int numero = 0;
            for (OrdonnanceLigne ligne : form.getOrdonnances()) {
                if (ligne == null) {
                    continue;
                }
                numero++;
                String numeroLigne = "Ordonnance, ligne " + numero + " : ";

                if (ligne.getIdMedicament() == null) {
                    throw new IllegalArgumentException(numeroLigne + "le médicament est obligatoire");
                }
                if (estVide(ligne.getPosologie())) {
                    throw new IllegalArgumentException(numeroLigne + "la posologie est obligatoire");
                }
                if (ligne.getPosologie().trim().length() > 255) {
                    throw new IllegalArgumentException(numeroLigne + "la posologie est trop longue (255 caractères maximum)");
                }
                if (ligne.getNbJours() == null || ligne.getNbJours() < 1) {
                    throw new IllegalArgumentException(numeroLigne + "le nombre de jours doit être au moins 1");
                }
                if (!vus.add(ligne.getIdMedicament())) {
                    throw new IllegalArgumentException(numeroLigne + "ce médicament est déjà prescrit");
                }

                ligne.setPosologie(ligne.getPosologie().trim());
                lignes.add(ligne);
            }
        }

        form.setOrdonnances(lignes);
    }

    private boolean estVide(String s) {
        return s == null || s.isBlank();
    }
}
