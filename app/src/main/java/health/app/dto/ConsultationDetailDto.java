package health.app.dto;

import java.time.LocalDateTime;
import java.util.List;

import health.app.entity.ConsultationFille;
import health.app.entity.Etablissement;
import health.app.entity.Medecin;
import health.app.entity.OrdonnanceMere;
import health.app.entity.Patient;

public class ConsultationDetailDto {
    private Integer id;
    private LocalDateTime dateConsultation;
    private Patient patient;
    private Medecin medecin;
    private Etablissement etablissement;
    private OrdonnanceMere ordonnanceMere;
    private List<ConsultationFille> mesuresParametres;

    public List<ConsultationFille> getMesuresParametres() {
        return mesuresParametres;
    }

    public void setMesuresParametres(List<ConsultationFille> mesuresParametres) {
        this.mesuresParametres = mesuresParametres;
    }

    public ConsultationDetailDto() {
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }



    public Patient getPatient() {
        return patient;
    }

    public void setPatient(Patient patient) {
        this.patient = patient;
    }

    public Medecin getMedecin() {
        return medecin;
    }

    public void setMedecin(Medecin medecin) {
        this.medecin = medecin;
    }

    public Etablissement getEtablissement() {
        return etablissement;
    }

    public void setEtablissement(Etablissement etablissement) {
        this.etablissement = etablissement;
    }

    public OrdonnanceMere getOrdonnanceMere() {
        return ordonnanceMere;
    }

    public void setOrdonnanceMere(OrdonnanceMere ordonnanceMere) {
        this.ordonnanceMere = ordonnanceMere;
    }

    public LocalDateTime getDateConsultation() {
        return dateConsultation;
    }

    public void setDateConsultation(LocalDateTime dateConsultation) {
        this.dateConsultation = dateConsultation;
    }

}
