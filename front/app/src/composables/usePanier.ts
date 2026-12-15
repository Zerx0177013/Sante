import { ref, computed, watch } from "vue";
import { toastController } from "@ionic/vue";
import type { LignePanier, Plat } from "@/types/gargote";
import { ecrire, lire } from "@/services/stockage";
const CLE_PANIER = "panier";

// Déclaré EN DEHORS de la fonction : un seul panier pour toute l'application
const lignes = ref<LignePanier[]>([]); // chaque ligne : { plat, quantite }
export async function restaurerPanier(): Promise<void> {
  lignes.value = await lire(CLE_PANIER, [], estPanier);
  watch(
    lignes,
    (nouvellesLignes) => {
      ecrire(CLE_PANIER, nouvellesLignes);
    },
    { deep: true },
  );
}

export function estLignePanier(element: unknown): element is LignePanier {
  return (
    typeof element == "object" &&
    element != null &&
    "plat" in element &&
    "quantite" in element &&
    typeof element.quantite == "number" &&
    typeof element.plat == "object" &&
    element.plat != null &&
    "id" in element.plat &&
    typeof element.plat.id == "number" &&
    "prix" in element.plat &&
    typeof element.plat.prix == "string"
  );
}

export function estPanier(x: unknown): x is LignePanier[] {
  // if (!Array.isArray(x)) return false;
  // for (const element of x) {
  //   if (!estLignePanier(element)) return false;
  // }
  // return true;

  return Array.isArray(x) && x.every(estLignePanier);
}

export function usePanier() {
  function ajouter(plat: Plat) {
    const ligneExistante = lignes.value.find(
      (ligne) => ligne.plat.id === plat.id,
    );
    ligneExistante
      ? (ligneExistante.quantite += 1)
      : (lignes.value = [...lignes.value, { plat, quantite: 1 }]);
  }

  function changerQuantite(platId: number, delta: number) {
    const ligne = lignes.value.find((l) => l.plat.id === platId);
    ligne ? (ligne.quantite += delta) : null;
    lignes.value = lignes.value.filter((l) => l.quantite > 0);
  }

  function vider() {
    lignes.value = [];
  }

  async function ajouterAuPanier(plat: Plat) {
    ajouter(plat);
    const toast = await toastController.create({
      message: `${plat.nom} ajouté au panier`,
      duration: 1500,
      position: "top",
      color: "secondary",
    });
    await toast.present();
  }

  const nombreArticles = computed(() =>
    lignes.value.reduce((somme, l) => somme + Number(l.quantite), 0),
  );
  const total = computed(() =>
    lignes.value.reduce(
      (somme, l) => somme + Number(l.plat.prix) * Number(l.quantite),
      0,
    ),
  );

  return {
    lignes,
    ajouter,
    ajouterAuPanier,
    changerQuantite,
    vider,
    nombreArticles,
    restaurerPanier,
    total,
  };
}
