<template>
  <!-- ion-page : l'enveloppe obligatoire de chaque page -->
  <ion-page>
    <!-- En-tête fixe en haut de l'écran -->
    <ion-header>
      <ion-toolbar color="primary">
        <ion-title>Menu du jour</ion-title>
        <ion-searchbar v-model="recherche" placeholder="Rechercher un plat" :debounce="250" />
        <ion-segment v-model="categorieChoisie" scrollable @ion-change="charger">
          <ion-segment-button value="toutes"><ion-label>Tout</ion-label></ion-segment-button>
          <ion-segment-button v-for="c in categories" :key="c.id" :value="String(c.id)">
            <ion-label>{{ c.nom }}</ion-label>
          </ion-segment-button>
          <ion-segment-button value="favoris"><ion-label>Favoris</ion-label></ion-segment-button>
        </ion-segment>
      </ion-toolbar>
    </ion-header>

    <!-- Zone qui défile -->
    <ion-content>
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
        <ion-button expand="block" @click="charger">Réessayer</ion-button>
      </div>

      <!-- 3. La liste des plats -->
      <ion-list v-else>
        <ion-item v-for="plat in platsFiltres" :key="plat.id" :router-link="`/tabs/menu/${plat.id}`">
          <ion-label>
            <h2>{{ plat.nom }}</h2>
            <p>{{ plat.categorie?.nom }}</p>
            <p>{{ plat.description }}</p>
          </ion-label>
          <ion-button slot="end" fill="clear" :disabled="!plat.disponible" @click.stop.prevent="ajouterAuPanier(plat)">
            <ion-icon slot="icon-only" :icon="addCircleOutline" />
          </ion-button>
          <ion-button slot="end" fill="clear" @click.stop.prevent="basculer(plat.id)" color="danger">
            <ion-icon v-if="estFavori(plat.id)" slot="icon-only" :icon="heart"></ion-icon>
            <ion-icon v-else-if="!estFavori(plat.id)" slot="icon-only" :icon="heartOutline"></ion-icon>
          </ion-button>
          <ion-text color="primary" slot="end">{{ formatAriary(Number(plat.prix)) }}</ion-text>
          <!-- <ion-badge v-if="!plat.disponible" color="medium">Épuisé</ion-badge> -->
          <ion-badge v-if="!plat.disponible" color="secondary">Épuisé</ion-badge>


        </ion-item>
        <ion-text v-if="platsFiltres.length == 0"> Aucun plat disponible</ion-text>
      </ion-list>


    </ion-content>


  </ion-page>
</template>

<script setup lang="ts">
import { ref, onMounted, computed, } from 'vue';
import {
  IonPage, IonHeader, IonToolbar, IonTitle, IonContent, IonSegment, IonSegmentButton,
  IonList, IonItem, IonLabel, IonSpinner, IonText, IonButton, IonSearchbar, IonRefresher, IonBadge,
  IonRefresherContent, IonIcon
} from '@ionic/vue';
import { addCircleOutline, heartOutline, heart } from 'ionicons/icons';
import api from '@/services/api';
import { formatAriary } from '@/utils/format';
import { usePanier } from '../composables/usePanier';
import { useFavoris } from '@/composables/useFavoris';
import type {
  Categorie,
  Plat
} from "@/types/gargote";
import type { RefresherCustomEvent } from "@ionic/vue";

const plats = ref<Plat[]>([]);
const chargement = ref<boolean>(true);
const erreur = ref<string | null>(null);
const recherche = ref<string>('');
const categorieChoisie = ref<string>("toutes");
const categories = ref<Categorie[]>([]);
const { ajouterAuPanier } = usePanier();
const { basculer, estFavori } = useFavoris();
async function charger() {
  chargement.value = true;
  erreur.value = null;
  try {
    plats.value = await api.getPlats(categorieChoisie.value);
    categories.value = await api.getCategories();
  } catch (e) {
    erreur.value = "Impossible de joindre l'API. Est-elle lancée ?";
    console.error(e);
  } finally {
    chargement.value = false;
  }
}
async function rafraichir(event: RefresherCustomEvent) {
  await charger();
  event.target.complete();
}

const platsFiltres = computed(() => {
  return plats.value.filter(p => {
    return p.nom.toLowerCase().includes(recherche.value.toLowerCase()) && ( categorieChoisie.value == "favoris" ?
    estFavori(p.id) : true)
  })
  // categorieChoisie.value == "favoris" ? 
});



onMounted(charger);
</script>
