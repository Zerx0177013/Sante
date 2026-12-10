<!--
  Une mesure prise pendant la consultation (ConsultationFille).
  Props : mesure
-->
<template>
  <div class="tuile" :class="etat && etat !== 'normal' ? 'hors-norme' : ''">
    <span class="nom">{{ mesure.parametre.nom }}</span>
    <span class="valeur chiffres">
      {{ formatValeur(mesure.valeur) }}<span class="unite">{{ mesure.parametre.unite }}</span>
    </span>
    <span v-if="etat" class="etat">{{ libelles[etat] }}</span>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue';
import type { MesureParametre } from '@/types/sante';
import { evaluerMesure, formatValeur, type Etat } from '@/utils/format';

const props = defineProps<{ mesure: MesureParametre }>();

const etat = computed(() => evaluerMesure(props.mesure));

const libelles: Record<Etat, string> = {
  bas: '↓ Inférieur à la normale',
  normal: 'Dans la normale',
  haut: '↑ Supérieur à la normale',
};
</script>

<style scoped>
.tuile {
  display: flex;
  flex-direction: column;
  gap: 2px;
  padding: 14px 14px 12px;
  background: var(--sante-feuille);
  border: 1px solid var(--sante-trait);
  border-radius: 12px;
}

.nom {
  font-size: 0.875rem;
  color: var(--sante-encre-douce);
}

.valeur {
  font-size: 2rem;
  font-weight: 800;
  line-height: 1.1;
  letter-spacing: -0.02em;
}

.unite {
  margin-left: 4px;
  font-size: 0.95rem;
  font-weight: 600;
  letter-spacing: 0;
  color: var(--sante-encre-douce);
}

.etat {
  font-size: 0.8rem;
  color: var(--sante-encre-douce);
}

.hors-norme {
  border-color: var(--sante-rouge);
  box-shadow: inset 3px 0 0 var(--sante-rouge);
}

.hors-norme .valeur,
.hors-norme .etat {
  color: var(--sante-rouge);
}

.hors-norme .etat {
  font-weight: 600;
}
</style>
