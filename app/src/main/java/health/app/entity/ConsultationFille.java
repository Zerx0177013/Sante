package health.app.entity;

import com.fasterxml.jackson.annotation.JsonBackReference;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;

@Entity
@Table(name = "consultationFille", uniqueConstraints = @UniqueConstraint(columnNames = { "idConsultationMere",
        "idParametre" }))
public class ConsultationFille {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "idConsultationMere", nullable = false)
    @JsonBackReference
    private ConsultationMere consultationMere;

    @ManyToOne(optional = false)
    @JoinColumn(name = "idParametre", nullable = false)
    private Parametre parametre;

    @Column(name = "valeur", nullable = false, columnDefinition = "NUMERIC(10,2)")
    private Double valeur;

    public ConsultationFille() {
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public ConsultationMere getConsultationMere() {
        return consultationMere;
    }

    public void setConsultationMere(ConsultationMere consultationMere) {
        this.consultationMere = consultationMere;
    }

    public Parametre getParametre() {
        return parametre;
    }

    public void setParametre(Parametre parametre) {
        this.parametre = parametre;
    }

    public Double getValeur() {
        return valeur;
    }

    public void setValeur(Double valeur) {
        this.valeur = valeur;
    }
}
