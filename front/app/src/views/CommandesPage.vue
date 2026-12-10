<template>
  <ion-page>
    <ion-header>
      <ion-toolbar color="primary">
        <ion-title>Commandes</ion-title>
      </ion-toolbar>
    </ion-header>

    <ion-content class="ion-padding">
      <p class="ion-text-center">
        <ion-text color="medium">Liste des commandes</ion-text>
      </p>

      <ion-refresher slot="fixed" @ion-refresh="rafraichir">
        <ion-refresher-content />
      </ion-refresher>
      <!-- 1. Chargement en cours -->
      <div v-if="chargement" class="ion-text-center ion-padding">
        <ion-spinner />
      </div>

      <!-- 2. Erreur -->
      <div v-else-if="erreur" class="ion-padding">
        <ion-text color="danger">
          <p>{{ erreur }}</p>
        </ion-text>
        <ion-button expand="block" @click="chargerCommandes">Réessayer</ion-button>
      </div>

      <div v-else>
        <ion-card v-for="commande in commandes" :key="commande.id">
          <ion-card-header>
            <div class="ligne">
              <ion-text>Commande de la table : {{ commande.table }}</ion-text>
              <ion-card-subtitle>{{ formatDate(commande.date) }}</ion-card-subtitle>
              <br>
              <ion-badge color="secondary">{{ commande.statut }}</ion-badge>
            </div>
          </ion-card-header>

          <ion-card-content>
            <div v-for="(l, index) in commande.lignes" :key="index" class="ligne">
              <span class="quantite">{{ l.quantite }} x </span>
              <span class="nom">{{ l.nom }} </span>
            </div>

            <div class="ligne total">
              <span>Total </span>
              <ion-text color="primary">{{ formatAriary(Number(commande.total)) }}</ion-text>
            </div>
          </ion-card-content>
        </ion-card>

        <ion-text v-if="commandes.length == 0">Aucune commande disponible</ion-text>
      </div>


    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import {
  IonPage, IonHeader, IonToolbar, IonTitle, IonContent, IonSegment, IonSegmentButton,
  IonList, IonItem, IonLabel, IonSpinner, IonText, IonButton, IonSearchbar, IonRefresher, IonBadge,
  IonRefresherContent, IonIcon, IonCard, IonCardHeader, IonCardSubtitle, IonCardContent,

} from '@ionic/vue';
import { ref, onMounted } from 'vue';
import { formatAriary, formatDate } from '@/utils/format';
import api from '@/services/api';
import type {
  Commande,
  Plat,
} from "@/types/gargote";
import type {RefresherCustomEvent} from "@ionic/vue";
import { onIonViewWillEnter } from '@ionic/vue';

const commandes = ref<Commande[]>([]);
const chargement = ref(false);
const erreur = ref<string | null>(null);

async function chargerCommandes() {
  chargement.value = true;
  try {
    commandes.value = await api.getCommandes();
  } catch (e) {
    console.error(e);
    erreur.value = "Impossible de joindre l'API. Est-elle lancée ?";
  } finally {
    chargement.value = false;
  }
}

async function rafraichir(event : RefresherCustomEvent) {
  await chargerCommandes();
  event.target.complete();
}

onIonViewWillEnter(() => {
  chargerCommandes();
});
</script>
