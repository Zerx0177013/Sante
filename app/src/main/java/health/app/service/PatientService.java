package health.app.service;

import java.util.List;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import health.app.dto.PatientFormDto;
import health.app.entity.Patient;
import health.app.entity.Sexe;
import health.app.entity.Utilisateur;
import health.app.entity.UtilisateurRole;
import health.app.repositories.PatientRepository;
import health.app.repositories.SexeRepository;
import health.app.repositories.UtilisateurRepository;
import health.app.repositories.UtilisateurRoleRepository;
import health.app.util.ConstanteRole;

@Service
public class PatientService {
    private final PatientRepository patientRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final UtilisateurRoleRepository utilisateurRoleRepository;
    private final SexeRepository sexeRepository;
    private final AuthService authService;

    public PatientService(PatientRepository patientRepository,
            UtilisateurRepository utilisateurRepository,
            UtilisateurRoleRepository utilisateurRoleRepository,
            SexeRepository sexeRepository,
            AuthService authService) {
        this.patientRepository = patientRepository;
        this.utilisateurRepository = utilisateurRepository;
        this.utilisateurRoleRepository = utilisateurRoleRepository;
        this.sexeRepository = sexeRepository;
        this.authService = authService;
    }

    public List<Patient> getAllPatient() {
        return patientRepository.findAll(Sort.by("nom"));
    }

    public Patient getPatientById(Integer id) {
        if (id == null) {
            return null;
        }
        return patientRepository.findById(id).orElse(null);
    }

    public List<Sexe> getAllSexe() {
        return sexeRepository.findAll(Sort.by("id"));
    }

    public PatientFormDto toFormDto(Patient patient) {
        PatientFormDto dto = new PatientFormDto();
        dto.setId(patient.getId());
        dto.setNom(patient.getNom());
        dto.setDateNaissance(patient.getDateNaissance());
        dto.setIdSexe(patient.getSexe().getId());
        dto.setAdresse(patient.getAdresse());
        dto.setTelephone(patient.getTelephone());
        dto.setEmail(patient.getEmail());
        return dto;
    }

    @Transactional
    public Patient creerPatient(PatientFormDto form) {
        valider(form, true);

        if (patientRepository.existsByEmail(form.getEmail())
                || utilisateurRepository.existsByEmail(form.getEmail())) {
            throw new IllegalArgumentException("Cet email est déjà utilisé");
        }

        UtilisateurRole rolePatient = utilisateurRoleRepository.findByLibelle(ConstanteRole.PATIENT)
                .orElseThrow(() -> new IllegalStateException("Rôle Patient introuvable en base"));

        // le compte d'abord : c'est patient.idUtilisateur qui pointe vers lui
        Utilisateur utilisateur = new Utilisateur();
        utilisateur.setNom(form.getNom().trim());
        utilisateur.setEmail(form.getEmail().trim().toLowerCase());
        utilisateur.setMotDePasse(authService.hash(form.getMotDePasse()));
        utilisateur.setRole(rolePatient);
        utilisateur = utilisateurRepository.save(utilisateur);

        Patient patient = new Patient();
        remplirPatient(patient, form);
        patient.setUtilisateur(utilisateur);
        return patientRepository.save(patient);
    }


    @Transactional
    public Patient modifierPatient(PatientFormDto form) {
        valider(form, false);

        Patient patient = patientRepository.findById(form.getId())
                .orElseThrow(() -> new IllegalArgumentException("Patient introuvable"));

        if (!patient.getEmail().equals(form.getEmail())
                && (patientRepository.existsByEmail(form.getEmail())
                        || utilisateurRepository.existsByEmail(form.getEmail()))) {
            throw new IllegalArgumentException("Cet email est déjà utilisé");
        }

        remplirPatient(patient, form);
        patient = patientRepository.save(patient);

        Utilisateur utilisateur = patient.getUtilisateur();
        if (utilisateur != null) {
            utilisateur.setNom(patient.getNom());
            utilisateur.setEmail(patient.getEmail());
            if (!estVide(form.getMotDePasse())) {
                utilisateur.setMotDePasse(authService.hash(form.getMotDePasse()));
            }
            utilisateurRepository.save(utilisateur);
        }

        return patient;
    }

    @Transactional
    public void supprimerPatient(Integer id) {
        Patient patient = getPatientById(id);
        if (patient == null) {
            throw new IllegalArgumentException("Patient introuvable");
        }
        // le patient d'abord : il porte la FK vers le compte
        Utilisateur utilisateur = patient.getUtilisateur();
        patientRepository.delete(patient);
        if (utilisateur != null) {
            utilisateurRepository.delete(utilisateur);
        }
    }


    private void remplirPatient(Patient patient, PatientFormDto form) {
        Sexe sexe = sexeRepository.findById(form.getIdSexe())
                .orElseThrow(() -> new IllegalArgumentException("Sexe invalide"));

        patient.setNom(form.getNom().trim());
        patient.setDateNaissance(form.getDateNaissance());
        patient.setSexe(sexe);
        patient.setAdresse(form.getAdresse().trim());
        patient.setTelephone(estVide(form.getTelephone()) ? null : form.getTelephone().trim());
        patient.setEmail(form.getEmail().trim().toLowerCase());
    }

    private void valider(PatientFormDto form, boolean creation) {
        if (!creation && form.getId() == null) {
            throw new IllegalArgumentException("Patient introuvable");
        }
        if (estVide(form.getNom())) {
            throw new IllegalArgumentException("Le nom est obligatoire");
        }
        if (form.getDateNaissance() == null) {
            throw new IllegalArgumentException("La date de naissance est obligatoire");
        }
        if (form.getIdSexe() == null) {
            throw new IllegalArgumentException("Le sexe est obligatoire");
        }
        if (estVide(form.getAdresse())) {
            throw new IllegalArgumentException("L'adresse est obligatoire");
        }
        if (estVide(form.getEmail())) {
            throw new IllegalArgumentException("L'email est obligatoire");
        }
        if (creation && estVide(form.getMotDePasse())) {
            throw new IllegalArgumentException("Le mot de passe est obligatoire");
        }
        form.setEmail(form.getEmail().trim().toLowerCase());
    }

    private boolean estVide(String s) {
        return s == null || s.isBlank();
    }
}
