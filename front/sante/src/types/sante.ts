/*
 * Types calqués sur les entités Java (health.app.entity.*).
 * Les noms de champs sont ceux que Jackson produit à partir des getters.
 */

/**
 * Une date venant de Java : chaîne ISO ("2026-12-08T09:30:00") si Jackson a
 * le JavaTimeModule avec WRITE_DATES_AS_TIMESTAMPS désactivé, sinon tableau
 * ([2026, 12, 8, 9, 30]). Les deux formats sont acceptés par utils/format.ts.
 */
export type DateJava = string | number[];

export interface Sexe {
  id: number;
  libelle: string;
}

/** entity/Patient.java (utilisateur est @JsonIgnore) */
export interface Patient {
  id: number;
  nom: string;
  dateNaissance: DateJava;
  sexe: Sexe;
  adresse: string;
  telephone: string | null;
  email: string;
  dateCreation?: DateJava;
  dateModification?: DateJava;
  qrcodeUrl?: string;
}

/** entity/Medecin.java */
export interface Medecin {
  id: number;
  nom: string;
  prenom: string | null;
  specialite: string | null;
  numeroOrdre: string | null;
}

/** entity/Etablissement.java */
export interface Etablissement {
  id: number;
  nom: string;
  adresse: string;
}

/** entity/Parametre.java : pouls, température, tension, poids... */
export interface Parametre {
  id: number;
  nom: string;
  unite: string;
}

/** entity/ConsultationFille.java (sans le lien retour vers la mère) */
export interface MesureParametre {
  id: number;
  parametre: Parametre;
  valeur: number;
}

/** entity/Medicament.java */
export interface Medicament {
  id: number;
  nom: string;
  description: string | null;
}

/** entity/OrdonnanceFille.java (sans le lien retour vers la mère) */
export interface LigneOrdonnance {
  id: number;
  medicament: Medicament;
  posologie: string;
  nbJours: number;
}

/** entity/OrdonnanceMere.java */
export interface Ordonnance {
  id: number;
  dateCreation: DateJava;
  ordonnanceFilles: LigneOrdonnance[];
}

/**
 * Une ligne de la liste des consultations d'un patient.
 * `mesures` est facultatif : s'il est fourni, la liste affiche un aperçu.
 */
export interface ConsultationResume {
  id: number;
  dateConsultation: DateJava;
  medecin: Medecin;
  etablissement: Etablissement;
  mesures?: MesureParametre[];
  nbMedicaments?: number;
}

/** Détail complet d'une consultation (ConsultationMere + filles + ordonnance). */
export interface ConsultationDetail {
  id: number;
  dateConsultation: DateJava;
  patient: Patient;
  medecin: Medecin;
  etablissement: Etablissement;
  mesuresParametres: MesureParametre[];
  ordonnanceMere: Ordonnance | null;
}
