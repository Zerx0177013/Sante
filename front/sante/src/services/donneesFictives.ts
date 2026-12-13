/*
 * Données fictives, utilisées tant que VITE_USE_MOCK=true dans .env.
 * Même forme que ce que l'API Java devra renvoyer (voir types/sante.ts).
 */
import type {
  ConsultationDetail,
  ConsultationResume,
  Etablissement,
  Medecin,
  Medicament,
  Parametre,
  Patient,
} from "@/types/sante";

const masculin = { id: 1, libelle: "Masculin" };
const feminin = { id: 2, libelle: "Féminin" };

export const patients: Patient[] = [
  {
    id: 12,
    nom: "Rakotomalala Andry",
    dateNaissance: "1991-03-12",
    sexe: masculin,
    adresse: "Lot IVG 45 Antanimena, Antananarivo",
    telephone: "+261 34 12 345 67",
    email: "andry.rakoto@mail.mg",
    dateCreation: "2026-11-21T10:04:00",
  },
  {
    id: 13,
    nom: "Razafindrabe Voahangy",
    dateNaissance: "1985-08-30",
    sexe: feminin,
    adresse: "Cité 67 Ha, Antananarivo",
    telephone: "+261 33 98 765 43",
    email: "voahangy.r@mail.mg",
    dateCreation: "2026-11-22T08:40:00",
  },
  {
    id: 14,
    nom: "Andriamanana Tiana",
    dateNaissance: "2003-01-05",
    sexe: masculin,
    adresse: "Ambohipo, Antananarivo",
    telephone: null,
    email: "tiana.andria@mail.mg",
    dateCreation: "2026-12-01T15:12:00",
  },
];

const medecins: Medecin[] = [
  { id: 1, nom: "Rabe", prenom: "Hery", specialite: "Médecine générale", numeroOrdre: "ONM-0421" },
  { id: 2, nom: "Ravelo", prenom: "Lalao", specialite: "Cardiologie", numeroOrdre: "ONM-0877" },
];

const etablissements: Etablissement[] = [
  { id: 1, nom: "CHU Befelatanana", adresse: "Befelatanana, Antananarivo" },
  { id: 2, nom: "Centre de santé de base Analakely", adresse: "Analakely, Antananarivo" },
];

const pouls: Parametre = { id: 1, nom: "Pouls", unite: "bpm" };
const temperature: Parametre = { id: 2, nom: "Température", unite: "°C" };
const tension: Parametre = { id: 3, nom: "Tension", unite: "cmHg" };
const poids: Parametre = { id: 4, nom: "Poids", unite: "kg" };

const paracetamol: Medicament = { id: 1, nom: "Paracétamol 500 mg", description: "Antalgique, antipyrétique" };
const amoxicilline: Medicament = { id: 2, nom: "Amoxicilline 1 g", description: "Antibiotique" };
const amlodipine: Medicament = { id: 3, nom: "Amlodipine 5 mg", description: "Antihypertenseur" };
const sro: Medicament = { id: 4, nom: "Sels de réhydratation orale", description: null };

let idMesure = 1;
function mesures(p: number, t: number, ta: number, kg: number) {
  return [
    { id: idMesure++, parametre: pouls, valeur: p },
    { id: idMesure++, parametre: temperature, valeur: t },
    { id: idMesure++, parametre: tension, valeur: ta },
    { id: idMesure++, parametre: poids, valeur: kg },
  ];
}

export const consultations: ConsultationDetail[] = [
  {
    id: 101,
    dateConsultation: "2026-12-08T09:30:00",
    patient: patients[0]!,
    medecin: medecins[0]!,
    etablissement: etablissements[0]!,
    mesuresParametres: mesures(104, 38.9, 12.5, 71.2),
    ordonnanceMere: {
      id: 501,
      dateCreation: "2026-12-08T09:52:00",
      ordonnanceFilles: [
        { id: 1, medicament: paracetamol, posologie: "1 comprimé 3 fois par jour, après les repas", nbJours: 5 },
        { id: 2, medicament: amoxicilline, posologie: "1 comprimé matin et soir", nbJours: 7 },
      ],
    },
  },
  {
    id: 87,
    dateConsultation: "2026-10-14T14:15:00",
    patient: patients[0]!,
    medecin: medecins[1]!,
    etablissement: etablissements[0]!,
    mesuresParametres: mesures(78, 36.8, 15.2, 72.0),
    ordonnanceMere: {
      id: 430,
      dateCreation: "2026-10-14T14:40:00",
      ordonnanceFilles: [{ id: 3, medicament: amlodipine, posologie: "1 comprimé le matin", nbJours: 30 }],
    },
  },
  {
    id: 52,
    dateConsultation: "2026-06-02T08:05:00",
    patient: patients[0]!,
    medecin: medecins[0]!,
    etablissement: etablissements[1]!,
    mesuresParametres: mesures(70, 36.6, 12.0, 73.4),
    ordonnanceMere: null,
  },
  {
    id: 99,
    dateConsultation: "2026-11-29T11:00:00",
    patient: patients[1]!,
    medecin: medecins[0]!,
    etablissement: etablissements[1]!,
    mesuresParametres: mesures(92, 37.9, 11.0, 58.3),
    ordonnanceMere: {
      id: 488,
      dateCreation: "2026-11-29T11:20:00",
      ordonnanceFilles: [
        { id: 4, medicament: sro, posologie: "1 sachet dans 1 L d'eau, à boire dans la journée", nbJours: 3 },
        { id: 5, medicament: paracetamol, posologie: "1 comprimé si fièvre, 4 par jour au maximum", nbJours: 3 },
      ],
    },
  },
];

export function resumer(c: ConsultationDetail): ConsultationResume {
  return {
    id: c.id,
    dateConsultation: c.dateConsultation,
    medecin: c.medecin,
    etablissement: c.etablissement,
    mesures: c.mesuresParametres,
    nbMedicaments: c.ordonnanceMere?.ordonnanceFilles.length ?? 0,
  };
}
