import { ecrire, lire } from "@/services/stockage";
import { ref, watch } from "vue";
import { toastController } from "@ionic/vue";

const favoris = ref<number[]>([]);
const CLE_FAVORIS = "favoris";

export function estPlatId(x: unknown): x is number {
  return typeof x == "number" && x > 0;
}

export function estPlatIdTableau(x: unknown): x is number[] {
  return Array.isArray(x) && x.every(estPlatId);
}

export async function restaurerFavoris(): Promise<void> {
  favoris.value = await lire(CLE_FAVORIS, [], estPlatIdTableau);
  watch(
    favoris,
    (nouveauxFavoris) => {
      ecrire(CLE_FAVORIS, nouveauxFavoris);
    },
    { deep: true },
  );
}

export function estFavori(platId: number): boolean {
  return favoris.value.includes(platId);
}

export async function basculer(platId: number): Promise<void> {
  let message = '';
  if (estFavori(platId)) {
    favoris.value = favoris.value.filter((e) => e != platId);
    message = `Le plat ${platId} a été retiré des favoris`
  } else {
    favoris.value.push(platId);
    message = `Le plat ${platId} a été ajouté aux favoris`

  }
  const toast = await toastController.create({
    message: message,
    duration: 1500,
    position: "top",
    color: "secondary",
  });
  await toast.present();
}

export function useFavoris() {
  return {
    favoris,
    estFavori,
    basculer,
    restaurerFavoris,
  };
}
