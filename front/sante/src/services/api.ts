/*
 * Tous les appels à l'API passent par ce fichier.
 * Les pages n'utilisent jamais fetch() directement.
 *
 * VITE_USE_MOCK=true (par défaut) : renvoie les données de donneesFictives.ts.
 * VITE_USE_MOCK=false             : appelle l'API Java sur VITE_API_URL.
 */
import type { ConsultationDetail, ConsultationResume, Patient } from "@/types/sante";
import * as fictif from "./donneesFictives";

const BASE_URL = import.meta.env.VITE_API_URL || "http://localhost:7777/api";
const MOCK = import.meta.env.VITE_USE_MOCK !== "false";

export class ErreurApi extends Error {
  constructor(
    message: string,
    public statut: number,
  ) {
    super(message);
  }
}

async function requete<T>(chemin: string, options: RequestInit = {}): Promise<T> {
  const reponse = await fetch(BASE_URL + chemin, {
    headers: { "Content-Type": "application/json" },
    ...options,
  });

  const donnees = reponse.status === 204 ? null : await reponse.json();

  if (!reponse.ok) {
    throw new ErreurApi(donnees?.message ?? "Erreur " + reponse.status, reponse.status);
  }
  return donnees;
}

/** Simule la latence réseau pour voir les états de chargement avec le mock. */
function delai<T>(valeur: T, ms = 350): Promise<T> {
  return new Promise((resolve) => setTimeout(() => resolve(structuredClone(valeur)), ms));
}

function introuvable(quoi: string): never {
  throw new ErreurApi(quoi + " introuvable", 404);
}

export default {
  /** GET /api/patients (PatientController.getAll) */
  async getPatients(): Promise<Patient[]> {
    if (MOCK) return delai(fictif.patients);
    return requete("/patients");
  },

  /** GET /api/patient?id= (PatientController.findById) */
  async getPatient(id: number): Promise<Patient> {
    if (MOCK) return delai(fictif.patients.find((p) => p.id === id) ?? introuvable("Patient"));
    const patient = await requete<Patient | null>("/api/patient?id=" + id);
    return patient ?? introuvable("Patient");
  },

  /**
   * GET /api/patient/consultations?id=   (à créer côté Java)
   * Consultations du patient, de la plus récente à la plus ancienne.
   */
  async getConsultationsPatient(idPatient: number): Promise<ConsultationResume[]> {
    if (MOCK) {
      return delai(
        fictif.consultations.filter((c) => c.patient.id === idPatient).map(fictif.resumer),
      );
    }
    return requete("/api/patient/consultations?id=" + idPatient);
  },

  /** GET /api/consultation?id=   (à créer côté Java : getConsultationDetails) */
  async getConsultation(id: number): Promise<ConsultationDetail> {
    if (MOCK) return delai(fictif.consultations.find((c) => c.id === id) ?? introuvable("Consultation"));
    const consultation = await requete<ConsultationDetail | null>("/api/consultation?id=" + id);
    return consultation ?? introuvable("Consultation");
  },
};
