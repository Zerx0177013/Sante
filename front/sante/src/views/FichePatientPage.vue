<!--
  Fiche patient : charge le patient et ses consultations, puis les passe
  en props à PatientEntete et ConsultationListe.
-->
<template>
  <ion-page>
    <ion-header class="ion-no-border">
      <ion-toolbar>
        <ion-buttons slot="start">
          <ion-back-button default-href="/patients" text="Patients" />
        </ion-buttons>
      </ion-toolbar>
    </ion-header>

    <ion-content>
      <ion-refresher slot="fixed" @ion-refresh="rafraichir">
        <ion-refresher-content />
      </ion-refresher>

      <EtatChargement :chargement="chargement" :erreur="erreur" @reessayer="charger">
        <div v-if="patient" class="page">
          <PatientEntete :patient="patient" />
          <ConsultationListe :consultations="consultations" @choisir="ouvrirConsultation" />
        </div>
      </EtatChargement>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { useRoute } from 'vue-router';
import {
  IonBackButton, IonButtons, IonContent, IonHeader, IonPage, IonRefresher, IonRefresherContent,
  IonToolbar, useIonRouter,
} from '@ionic/vue';
import type { RefresherCustomEvent } from '@ionic/vue';
import api, { ErreurApi } from '@/services/api';
import type { ConsultationResume, Patient } from '@/types/sante';
import EtatChargement from '@/components/EtatChargement.vue';
import PatientEntete from '@/components/PatientEntete.vue';
import ConsultationListe from '@/components/ConsultationListe.vue';

const route = useRoute();
const ionRouter = useIonRouter();
const idPatient = Number(route.params.id);

const patient = ref<Patient | null>(null);
const consultations = ref<ConsultationResume[]>([]);
const chargement = ref(true);
const erreur = ref<string | null>(null);

async function charger() {
  chargement.value = true;
  erreur.value = null;
  try {
    // Les deux appels partent en même temps
    const [p, c] = await Promise.all([
      api.getPatient(idPatient),
      api.getConsultationsPatient(idPatient),
    ]);
    patient.value = p;
    consultations.value = c;
  } catch (e) {
    console.error(e);
    erreur.value =
      e instanceof ErreurApi && e.statut === 404
        ? `Aucun patient ne porte le numéro ${idPatient}.`
        : "Impossible de joindre l'API. Vérifiez qu'elle est lancée puis réessayez.";
  } finally {
    chargement.value = false;
  }
}

async function rafraichir(event: RefresherCustomEvent) {
  await charger();
  event.target.complete();
}

function ouvrirConsultation(idConsultation: number) {
  ionRouter.push(`/patients/${idPatient}/consultations/${idConsultation}`);
}

onMounted(charger);
</script>

<style scoped>
.page {
  max-width: 640px;
  margin: 0 auto;
}
</style>
