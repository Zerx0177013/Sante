package health.app.dto;

import java.util.ArrayList;
import java.util.List;

//   idPatient, idEtablissement,
//   parametres[i].idParametre / parametres[i].valeur,
//   ordonnances[i].idMedicament / ordonnances[i].posologie / ordonnances[i].nbJours
public class ConsultationFormDto {
    private Integer idPatient;
    private Integer idEtablissement;
    private List<ParametreLigne> parametres = new ArrayList<>();   // -> ConsultationFille
    private List<OrdonnanceLigne> ordonnances = new ArrayList<>(); // -> OrdonnanceFille

    public Integer getIdPatient() {
        return idPatient;
    }

    public void setIdPatient(Integer idPatient) {
        this.idPatient = idPatient;
    }

    public Integer getIdEtablissement() {
        return idEtablissement;
    }

    public void setIdEtablissement(Integer idEtablissement) {
        this.idEtablissement = idEtablissement;
    }

    public List<ParametreLigne> getParametres() {
        return parametres;
    }

    public void setParametres(List<ParametreLigne> parametres) {
        this.parametres = parametres;
    }

    public List<OrdonnanceLigne> getOrdonnances() {
        return ordonnances;
    }

    public void setOrdonnances(List<OrdonnanceLigne> ordonnances) {
        this.ordonnances = ordonnances;
    }
}
