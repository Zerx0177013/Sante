package health.app.entity;

import java.time.LocalDateTime;
import java.util.List;

import org.hibernate.annotations.CreationTimestamp;

import com.fasterxml.jackson.annotation.JsonManagedReference;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "consultationMere")
public class ConsultationMere {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne
    @JoinColumn(name = "idPatient", nullable = false)
    private Patient patient;

    @ManyToOne
    @JoinColumn(name = "idMedecin", nullable = false)
    private Medecin medecin;

    @ManyToOne
    @JoinColumn(name = "idEtablissement", nullable = false)
    private Etablissement etablissement;

    @CreationTimestamp
    @Column(name = "dateConsultation", nullable = false, updatable = false)
    private LocalDateTime dateConsultation;

    @JsonManagedReference
    @OneToMany(mappedBy = "consultationMere", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.EAGER)
    private List<ConsultationFille> consultationFilles;

    @JsonManagedReference("consultation-ordonnance")
    @OneToOne(mappedBy = "consultationMere")
    private OrdonnanceMere ordonnanceMere;


    public ConsultationMere() {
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

    public LocalDateTime getDateConsultation() {
        return dateConsultation;
    }

    public void setDateConsultation(LocalDateTime dateConsultation) {
        this.dateConsultation = dateConsultation;
    }

    public List<ConsultationFille> getConsultationFilles() {
        return consultationFilles;
    }

    public void setConsultationFilles(List<ConsultationFille> consultationFilles) {
        this.consultationFilles = consultationFilles;
    }

    public OrdonnanceMere getOrdonnanceMere() {
        return ordonnanceMere;
    }

    public void setOrdonnanceMere(OrdonnanceMere ordonnanceMere) {
        this.ordonnanceMere = ordonnanceMere;
    }
}
