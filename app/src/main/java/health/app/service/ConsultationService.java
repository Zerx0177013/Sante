package health.app.service;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import org.springframework.stereotype.Service;

import health.app.dto.ConsultationFormDto;
import health.app.dto.OrdonnanceLigne;
import health.app.dto.ParametreLigne;

@Service
public class ConsultationService {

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
