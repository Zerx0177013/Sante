<!--
  Détail d'une consultation : charge la consultation et la passe en props
  à ConsultationDetail.
-->
<template>
  <ion-page>
    <ion-header class="ion-no-border">
      <ion-toolbar>
        <ion-buttons slot="start">
          <ion-back-button :default-href="`/patients/${idPatient}`" text="Fiche" />
        </ion-buttons>
        <ion-title>{{ consultation ? consultation.patient.nom : 'Consultation' }}</ion-title>
      </ion-toolbar>
    </ion-header>

    <ion-content>
      <EtatChargement :chargement="chargement" :erreur="erreur" @reessayer="charger">
        <ConsultationDetail v-if="consultation" :consultation="consultation" />
      </EtatChargement>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { useRoute } from 'vue-router';
import {
  IonBackButton, IonButtons, IonContent, IonHeader, IonPage, IonTitle, IonToolbar,
} from '@ionic/vue';
import api, { ErreurApi } from '@/services/api';
import type { ConsultationDetail as Consultation } from '@/types/sante';
import EtatChargement from '@/components/EtatChargement.vue';
import ConsultationDetail from '@/components/ConsultationDetail.vue';

const route = useRoute();
const idPatient = Number(route.params.id);
const idConsultation = Number(route.params.idConsultation);

const consultation = ref<Consultation | null>(null);
const chargement = ref(true);
const erreur = ref<string | null>(null);

async function charger() {
  chargement.value = true;
  erreur.value = null;
  try {
    consultation.value = await api.getConsultation(idConsultation);
  } catch (e) {
    console.error(e);
    erreur.value =
      e instanceof ErreurApi && e.statut === 404
        ? `La consultation n° ${idConsultation} n'existe pas.`
        : "Impossible de joindre l'API. Vérifiez qu'elle est lancée puis réessayez.";
  } finally {
    chargement.value = false;
  }
}

onMounted(charger);
</script>
