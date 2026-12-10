<!--
  Liste des patients (GET /api/patients) : sert d'entrée vers la fiche patient.
-->
<template>
  <ion-page>
    <ion-header class="ion-no-border">
      <ion-toolbar>
        <ion-title class="titre-racine">Patients</ion-title>
      </ion-toolbar>
      <ion-toolbar>
        <ion-searchbar v-model="recherche" placeholder="Rechercher par nom" :debounce="200" />
      </ion-toolbar>
    </ion-header>

    <ion-content>
      <ion-refresher slot="fixed" @ion-refresh="rafraichir">
        <ion-refresher-content />
      </ion-refresher>

      <EtatChargement :chargement="chargement" :erreur="erreur" @reessayer="charger">
        <ion-list lines="full" class="liste">
          <ion-item
            v-for="p in patientsFiltres"
            :key="p.id"
            :router-link="`/patients/${p.id}`"
            :detail="true"
          >
            <div slot="start" class="monogramme" aria-hidden="true">{{ initiales(p.nom) }}</div>
            <ion-label>
              <h2>{{ p.nom }}</h2>
              <p class="chiffres">{{ calculerAge(p.dateNaissance) }} ans, {{ p.sexe.libelle.toLowerCase() }}</p>
            </ion-label>
          </ion-item>
        </ion-list>

        <p v-if="patientsFiltres.length === 0" class="vide ion-padding">
          {{ recherche ? `Aucun patient ne correspond à « ${recherche} ».` : 'Aucun patient enregistré.' }}
        </p>
      </EtatChargement>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import {
  IonContent, IonHeader, IonItem, IonLabel, IonList, IonPage, IonRefresher, IonRefresherContent,
  IonSearchbar, IonTitle, IonToolbar,
} from '@ionic/vue';
import type { RefresherCustomEvent } from '@ionic/vue';
import api from '@/services/api';
import type { Patient } from '@/types/sante';
import { calculerAge, initiales } from '@/utils/format';
import EtatChargement from '@/components/EtatChargement.vue';

const patients = ref<Patient[]>([]);
const chargement = ref(true);
const erreur = ref<string | null>(null);
const recherche = ref('');

async function charger() {
  chargement.value = true;
  erreur.value = null;
  try {
    patients.value = await api.getPatients();
  } catch (e) {
    console.error(e);
    erreur.value = "Impossible de joindre l'API. Vérifiez qu'elle est lancée puis réessayez.";
  } finally {
    chargement.value = false;
  }
}

async function rafraichir(event: RefresherCustomEvent) {
  await charger();
  event.target.complete();
}

const patientsFiltres = computed(() =>
  patients.value.filter((p) => p.nom.toLowerCase().includes(recherche.value.toLowerCase().trim())),
);

onMounted(charger);
</script>

<style scoped>
.liste {
  max-width: 640px;
  margin: 0 auto;
  background: transparent;
}

.monogramme {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  background: var(--sante-pin-clair);
  color: var(--sante-pin);
  font-weight: 800;
  font-size: 0.95rem;
}

h2 {
  font-weight: 700 !important;
}

.vide {
  color: var(--sante-encre-douce);
}
</style>
