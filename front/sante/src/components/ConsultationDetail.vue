<!--
  Détail d'une consultation : qui, où, quand, les paramètres, puis l'ordonnance.
  Props : consultation (réponse de GET /api/consultation?id=)
-->
<template>
  <div class="detail">
    <section class="quand">
      <h1 class="chiffres">{{ formatDateLongue(consultation.dateConsultation) }}</h1>
      <p class="heure chiffres">à {{ formatHeure(consultation.dateConsultation) }}</p>

      <dl class="contexte">
        <div>
          <dt>Médecin</dt>
          <dd>
            {{ nomMedecin(consultation.medecin) }}
            <span v-if="consultation.medecin.specialite" class="secondaire">
              {{ consultation.medecin.specialite }}
            </span>
          </dd>
        </div>
        <div>
          <dt>Lieu</dt>
          <dd>
            {{ consultation.etablissement.nom }}
            <span class="secondaire">{{ consultation.etablissement.adresse }}</span>
          </dd>
        </div>
      </dl>
    </section>

    <section class="parametres" aria-labelledby="titre-parametres">
      <h2 id="titre-parametres">Paramètres</h2>
      <p v-if="consultation.mesuresParametres.length === 0" class="vide">Aucun paramètre saisi.</p>
      <div v-else class="grille">
        <MesureTuile v-for="m in consultation.mesuresParametres" :key="m.id" :mesure="m" />
      </div>
    </section>

    <section class="prescription">
      <OrdonnanceFeuille
        :ordonnance="consultation.ordonnanceMere"
        :medecin="consultation.medecin"
        :patient="consultation.patient"
        :etablissement="consultation.etablissement"
      />
    </section>
  </div>
</template>

<script setup lang="ts">
import type { ConsultationDetail } from '@/types/sante';
import { formatDateLongue, formatHeure, nomMedecin } from '@/utils/format';
import MesureTuile from './MesureTuile.vue';
import OrdonnanceFeuille from './OrdonnanceFeuille.vue';

defineProps<{ consultation: ConsultationDetail }>();
</script>

<style scoped>
.detail {
  padding: 8px 20px 40px;
  max-width: 640px;
  margin: 0 auto;
}

h1 {
  margin: 0;
  font-size: 1.6rem;
  font-weight: 800;
  line-height: 1.15;
  letter-spacing: -0.01em;
}

.heure {
  margin: 2px 0 0;
  color: var(--sante-encre-douce);
}

.contexte {
  margin: 18px 0 0;
  border-top: 1px solid var(--sante-trait);
}

.contexte > div {
  display: grid;
  grid-template-columns: 5.5rem 1fr;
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
  font-weight: 600;
}

.secondaire {
  display: block;
  font-weight: 400;
  font-size: 0.875rem;
  color: var(--sante-encre-douce);
}

h2 {
  margin: 0 0 12px;
  font-size: 1.25rem;
  font-weight: 800;
}

.parametres {
  margin-top: 28px;
}

.grille {
  display: grid;
  /* 2 colonnes : pouls/température puis tension/poids, quelle que soit la largeur */
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 10px;
}

.vide {
  color: var(--sante-encre-douce);
}

.prescription {
  margin-top: 32px;
}
</style>
