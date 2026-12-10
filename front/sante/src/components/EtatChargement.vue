<!--
  Affiche le spinner, ou l'erreur avec un bouton "Réessayer", ou le contenu (slot).
-->
<template>
  <div v-if="chargement" class="ion-text-center ion-padding">
    <ion-spinner name="crescent" />
  </div>

  <div v-else-if="erreur" class="erreur ion-padding" role="alert">
    <p>{{ erreur }}</p>
    <ion-button expand="block" fill="outline" @click="emit('reessayer')">Réessayer</ion-button>
  </div>

  <slot v-else />
</template>

<script setup lang="ts">
import { IonButton, IonSpinner } from '@ionic/vue';

defineProps<{
  chargement: boolean;
  erreur: string | null;
}>();

const emit = defineEmits<{ reessayer: [] }>();
</script>

<style scoped>
.erreur p {
  color: var(--sante-rouge);
  margin: 0 0 12px;
}
</style>
