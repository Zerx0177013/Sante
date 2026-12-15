<!--
  En-tête de la fiche patient : identité + coordonnées.
  Props : patient (réponse de GET /api/patient?id=)
-->
<template>
  <section class="entete" :aria-label="`Patient ${patient.nom}`">
    <div class="identite">
      <div class="monogramme" aria-hidden="true">{{ initiales(patient.nom) }}</div>
      <div>
        <h1>{{ patient.nom }}</h1>
        <p class="resume chiffres">
          {{ age }} ans, {{ patient.sexe.libelle.toLowerCase() }}
        </p>
        <p class="dossier chiffres">Dossier n° {{ numeroDossier(patient.id) }}</p>
      </div>
    </div>

    <dl class="coordonnees">
      <div>
        <dt>Naissance</dt>
        <dd class="chiffres">{{ formatDateLongue(patient.dateNaissance) }}</dd>
      </div>
      <div>
        <dt>Téléphone</dt>
        <dd>
          <a v-if="patient.telephone" :href="`tel:${patient.telephone.replace(/\s/g, '')}`" class="chiffres">
            {{ patient.telephone }}
          </a>
          <span v-else class="vide">Non renseigné</span>
        </dd>
      </div>
      <div>
        <dt>E-mail</dt>
        <dd><a :href="`mailto:${patient.email}`">{{ patient.email }}</a></dd>
      </div>
      <div>
        <dt>Adresse</dt>
        <dd>{{ patient.adresse }}</dd>
      </div>
    </dl>
    <img :src="patient.qrcodeUrl" alt="QR Code du patient" class="qrcode" />
  </section>
</template>

<script setup lang="ts">
import { computed } from 'vue';
import type { Patient } from '@/types/sante';
import { calculerAge, formatDateLongue, initiales, numeroDossier } from '@/utils/format';

const props = defineProps<{ patient: Patient }>();

const age = computed(() => calculerAge(props.patient.dateNaissance));
</script>

<style scoped>
.qrcode {
  display: block;
  width: 160px;
  height: auto;
  margin-top: 22px;
}

.entete {
  padding: 8px 20px 4px;
}

.identite {
  display: flex;
  align-items: center;
  gap: 16px;
}

.monogramme {
  flex: none;
  width: 64px;
  height: 64px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  background: var(--sante-pin);
  color: var(--sante-papier);
  font-weight: 800;
  font-size: 1.35rem;
  letter-spacing: 0.02em;
}

h1 {
  margin: 0;
  font-size: 1.6rem;
  line-height: 1.15;
  font-weight: 800;
  letter-spacing: -0.01em;
}

.resume {
  margin: 4px 0 0;
  font-size: 1rem;
}

.dossier {
  margin: 2px 0 0;
  font-size: 0.875rem;
  color: var(--sante-encre-douce);
}

.coordonnees {
  margin: 20px 0 0;
  border-top: 1px solid var(--sante-trait);
}

.coordonnees>div {
  display: grid;
  grid-template-columns: 7.5rem 1fr;
  gap: 12px;
  padding: 10px 0;
  border-bottom: 1px solid var(--sante-trait);
}

dt {
  color: var(--sante-encre-douce);
  font-size: 0.875rem;
  padding-top: 1px;
}

dd {
  margin: 0;
  overflow-wrap: anywhere;
}

a {
  color: var(--sante-pin);
  text-decoration: none;
  font-weight: 600;
}

.vide {
  color: var(--sante-encre-douce);
}
</style>
