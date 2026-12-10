package health.app.entity;

import java.time.LocalDateTime;
import java.util.List;

import org.hibernate.annotations.CreationTimestamp;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "ordonnanceMere")
public class OrdonnanceMere {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @OneToOne(optional = false)
    @JoinColumn(name = "idConsultationMere", nullable = false, unique = true)
    private ConsultationMere consultationMere;

    @CreationTimestamp
    @Column(name = "dateCreation", updatable = false)
    private LocalDateTime dateCreation;

    @OneToMany(mappedBy = "ordonnanceMere", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<OrdonnanceFille> ordonnanceFilles;

    public OrdonnanceMere() {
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

    public LocalDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(LocalDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

    public List<OrdonnanceFille> getOrdonnanceFilles() {
        return ordonnanceFilles;
    }

    public void setOrdonnanceFilles(List<OrdonnanceFille> ordonnanceFilles) {
        this.ordonnanceFilles = ordonnanceFilles;
    }
}
