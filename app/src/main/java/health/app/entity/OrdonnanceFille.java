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

@Entity
@Table(name = "ordonnanceFille")
public class OrdonnanceFille {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "idOrdonnanceMere", nullable = false)
    @JsonBackReference
    private OrdonnanceMere ordonnanceMere;

    @ManyToOne(optional = false)
    @JoinColumn(name = "idMedicament", nullable = false)
    private Medicament medicament;

    @Column(name = "posologie", nullable = false)
    private String posologie;

    // > 0, vérifié par le CHECK SQL
    @Column(name = "nbJours", nullable = false)
    private Integer nbJours;

    public OrdonnanceFille() {
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public OrdonnanceMere getOrdonnanceMere() {
        return ordonnanceMere;
    }

    public void setOrdonnanceMere(OrdonnanceMere ordonnanceMere) {
        this.ordonnanceMere = ordonnanceMere;
    }

    public Medicament getMedicament() {
        return medicament;
    }

    public void setMedicament(Medicament medicament) {
        this.medicament = medicament;
    }

    public String getPosologie() {
        return posologie;
    }

    public void setPosologie(String posologie) {
        this.posologie = posologie;
    }

    public Integer getNbJours() {
        return nbJours;
    }

    public void setNbJours(Integer nbJours) {
        this.nbJours = nbJours;
    }
}
