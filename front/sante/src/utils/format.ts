import type { DateJava, Medecin, MesureParametre } from "@/types/sante";

/** Convertit une date Java (chaîne ISO ou tableau [a, m, j, h, min, s]) en Date. */
export function versDate(d: DateJava): Date {
  if (Array.isArray(d)) {
    const [a, m = 1, j = 1, h = 0, min = 0, s = 0] = d;
    return new Date(a, m - 1, j, h, min, s);
  }
  // "1991-03-12" seul serait lu en UTC : on force l'heure locale
  return new Date(/^\d{4}-\d{2}-\d{2}$/.test(d) ? d + "T00:00:00" : d);
}

/** "12/03/1991" */
export function formatDateCourte(d: DateJava): string {
  return versDate(d).toLocaleDateString("fr-FR", { dateStyle: "short" });
}

/** "12 mars 1991" */
export function formatDateLongue(d: DateJava): string {
  return versDate(d).toLocaleDateString("fr-FR", { dateStyle: "long" });
}

/** "09:30" */
export function formatHeure(d: DateJava): string {
  return versDate(d).toLocaleTimeString("fr-FR", { hour: "2-digit", minute: "2-digit" });
}

/** Pour la frise : { jour: "08", mois: "déc.", annee: "2026" } */
export function partiesDate(d: DateJava) {
  const date = versDate(d);
  return {
    jour: String(date.getDate()).padStart(2, "0"),
    mois: date.toLocaleDateString("fr-FR", { month: "short" }),
    annee: String(date.getFullYear()),
  };
}

export function calculerAge(naissance: DateJava, reference = new Date()): number {
  const n = versDate(naissance);
  let age = reference.getFullYear() - n.getFullYear();
  const pasEncore =
    reference.getMonth() < n.getMonth() ||
    (reference.getMonth() === n.getMonth() && reference.getDate() < n.getDate());
  if (pasEncore) age--;
  return age;
}

/** "Rakoto Andry" -> "RA" */
export function initiales(nom: string): string {
  return nom
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((m) => m[0]!.toUpperCase())
    .join("");
}

/** "Dr Hery Rabe" */
export function nomMedecin(m: Medecin): string {
  return ["Dr", m.prenom, m.nom].filter(Boolean).join(" ");
}

/** Numéro de dossier lisible : 12 -> "000012" */
export function numeroDossier(id: number): string {
  return String(id).padStart(6, "0");
}

/** 37.2 -> "37,2" ; 72 -> "72" */
export function formatValeur(v: number): string {
  return new Intl.NumberFormat("fr-FR", { maximumFractionDigits: 2 }).format(v);
}

/* ---------- Plages de référence (adulte) ---------- */

export type Etat = "bas" | "normal" | "haut";

/**
 * Plages indicatives par nom de paramètre (en minuscules, sans accents).
 * Un paramètre absent de cette table n'est pas évalué (aucun badge).
 * Adaptez les bornes aux unités réellement stockées en base.
 */
const PLAGES: Record<string, [number, number]> = {
  pouls: [60, 100],
  pulse: [60, 100],
  temperature: [36.1, 37.8],
  tension: [9, 14], // systolique en cmHg
};

function cle(nom: string): string {
  return nom.toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "").trim();
}

export function evaluerMesure(m: MesureParametre): Etat | null {
  const plage = PLAGES[cle(m.parametre.nom)];
  if (!plage) return null;
  if (m.valeur < plage[0]) return "bas";
  if (m.valeur > plage[1]) return "haut";
  return "normal";
}
