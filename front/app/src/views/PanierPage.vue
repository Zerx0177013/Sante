<template>
  <ion-page>
    <ion-header>
      <ion-toolbar color="primary">
        <ion-buttons slot="start">
          <ion-back-button default-href="/tabs/menu" text="Menu" />
        </ion-buttons>
        <ion-buttons slot="end">
          <ion-button @click="vider()">Vider le panier</ion-button>
        </ion-buttons>
        <ion-title> Panier </ion-title>
      </ion-toolbar>
    </ion-header>


    <ion-content class="ion-padding">
      <div class="ion-text-center">
        <ion-text v-if="nombreArticles == 0" color="medium">Le panier est vide</ion-text>
        <ion-list v-else>
          <ion-item v-for="l in lignes" :key="l.plat.id">
            <ion-label>
              <h2> {{ l.plat.nom }} </h2>
              <ion-text color="primary">
                {{ formatAriary(Number(l.plat.prix) * Number(l.quantite)) }}
              </ion-text>
            </ion-label>
            <ion-button slot="end" fill="clear" @click="changerQuantite(l.plat.id, 1)">
              <ion-icon slot="icon-only" :icon="addCircleOutline" />
            </ion-button>
            <ion-button slot="end" fill="clear" @click="changerQuantite(l.plat.id, -1)">
              <ion-icon slot="icon-only" :icon="removeCircleOutline" />
            </ion-button>
          </ion-item>
          <ion-item><ion-text>TOTAL PANIER: </ion-text><ion-text color="primary">{{ formatAriary(total)
          }}</ion-text></ion-item>
        </ion-list>
      </div>

      <ion-input v-model="table" type="number" label="Numéro de table" label-placement="floating" fill="outline"
        :class="{ 'ion-invalid ion-touched': erreurTable }" :error-text="erreurTable" />
      <ion-button expand="block" class="ion-margin-top" :disabled="envoi" @click="confirmer">
        Envoyer la commande
      </ion-button>

    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import {
  IonButton, IonIcon, IonLabel, IonList, IonItem, IonButtons, IonBackButton, IonPage,
  IonHeader, IonToolbar, IonTitle, IonContent, IonText, alertController, loadingController,
  toastController, IonInput, useIonRouter
} from '@ionic/vue';
import { removeCircleOutline, addCircleOutline } from 'ionicons/icons';
import { formatAriary } from '@/utils/format';
import { usePanier } from '../composables/usePanier';
import api from '../services/api';
import { ref } from 'vue';
import type { LigneCommande } from '@/types/gargote'
import { ErreurApi } from '@/services/api';

const { nombreArticles, lignes, changerQuantite, total, vider } = usePanier();

const table = ref(null);
const erreurTable = ref('');
const envoi = ref(false);
const router = useIonRouter();

async function confirmer() {

  const alerte = await alertController.create({
    header: 'Confirmer la commande',
    message: `Table ${table.value} : ${formatAriary(total.value)}`,
    buttons: [
      { text: 'Annuler', role: 'cancel' },
      { text: 'Envoyer', role: 'confirm' },
    ],
  });
  console.log(table.value)
  await alerte.present();
  const { role } = await alerte.onDidDismiss();
  (role === 'confirm') ? await envoyer() : null;
}

async function envoyer() {

  erreurTable.value = '';

  const loading = await loadingController.create({
    message: 'Envoi en cours...',
  });
  // { "table": 4, "lignes": [ { "plat_id": 1, "quantite": 2 } ] }

  const toast = await toastController.create({
    message: `La commande de la table numero ${table.value} est validée`,
    duration: 1500,
    position: "top",
    color: "secondary",
  });


  try {
    envoi.value = true;
    await loading.present()
    const commande = { table: Number(table.value), lignes: lignes.value.map((l) => ({ plat_id: l.plat.id, quantite: l.quantite })) };
    await api.creerCommande(commande);
    vider();
    await toast.present();
    router.navigate('/tabs/commandes', 'forward', 'replace')
  } catch (error) {
    if (error instanceof ErreurApi) {
      const errorToast = await toastController.create({
        message: `${error.details.table ?? error.message}`,
        duration: 1500,
        position: "top",
        color: "danger",
      });
      if (error.statut === 404) {
        await errorToast.present();
      }
      if (error.statut == 422) {
        erreurTable.value = `${error.details.table ?? ''}`;
        await errorToast.present();
      }
    };
  } finally {
    await loading.dismiss();
    envoi.value = false;
  }

}


</script>
