<!--
  Frise des consultations d'un patient (plus récente en haut).
  Props  : consultations (réponse de GET /api/patient/consultations?id=)
  Événement : choisir(idConsultation) quand on touche une consultation
-->
<template>
  <section class="consultations" aria-labelledby="titre-consultations">
    <h2 id="titre-consultations">
      Consultations <span class="compte chiffres">{{ triees.length }}</span>
    </h2>

    <p v-if="triees.length === 0" class="vide">
      Aucune consultation enregistrée pour ce patient.
    </p>

    <ol v-else class="frise">
      <li v-for="(c, i) in triees" :key="c.id">
        <p v-if="changeAnnee(i)" class="annee chiffres">{{ partiesDate(c.dateConsultation).annee }}</p>

        <button type="button" class="entree" @click="emit('choisir', c.id)">
          <span class="date chiffres" aria-hidden="true">
            <span class="jour">{{ partiesDate(c.dateConsultation).jour }}</span>
            <span class="mois">{{ partiesDate(c.dateConsultation).mois }}</span>
            <span class="heure">{{ formatHeure(c.dateConsultation) }}</span>
          </span>

          <span class="rail" aria-hidden="true"><span class="point" /></span>

          <span class="contenu">
            <span class="sr-only">
              Consultation du {{ formatDateLongue(c.dateConsultation) }} à {{ formatHeure(c.dateConsultation) }}.
            </span>
            <span class="medecin">{{ nomMedecin(c.medecin) }}</span>
            <span class="lieu">{{ c.etablissement.nom }}</span>

            <span v-if="c.mesures?.length" class="apercu chiffres">
              <span
                v-for="m in c.mesures"
                :key="m.id"
                class="mesure"
                :class="evaluerMesure(m) !== 'normal' && evaluerMesure(m) ? 'hors-norme' : ''"
                :title="m.parametre.nom"
              >
                {{ formatValeur(m.valeur) }}&nbsp;{{ m.parametre.unite }}<span
                  v-if="evaluerMesure(m) === 'haut'"
                  :aria-label="`${m.parametre.nom} élevé`"
                >&nbsp;↑</span><span
                  v-else-if="evaluerMesure(m) === 'bas'"
                  :aria-label="`${m.parametre.nom} bas`"
                >&nbsp;↓</span>
              </span>
            </span>

            <span v-if="c.nbMedicaments !== undefined" class="ordonnance">
              {{ libelleOrdonnance(c.nbMedicaments) }}
            </span>
          </span>

          <ion-icon :icon="chevronForward" class="chevron" aria-hidden="true" />
        </button>
      </li>
    </ol>
  </section>
</template>

<script setup lang="ts">
import { computed } from 'vue';
import { IonIcon } from '@ionic/vue';
import { chevronForward } from 'ionicons/icons';
import type { ConsultationResume } from '@/types/sante';
import {
  evaluerMesure, formatDateLongue, formatHeure, formatValeur, nomMedecin, partiesDate, versDate,
} from '@/utils/format';

const props = defineProps<{ consultations: ConsultationResume[] }>();
const emit = defineEmits<{ choisir: [idConsultation: number] }>();

const triees = computed(() =>
  [...props.consultations].sort(
    (a, b) => versDate(b.dateConsultation).getTime() - versDate(a.dateConsultation).getTime(),
  ),
);

/** L'année n'apparaît qu'au début de chaque nouvelle année dans la frise. */
function changeAnnee(i: number): boolean {
  if (i === 0) return true;
  return (
    versDate(triees.value[i]!.dateConsultation).getFullYear() !==
    versDate(triees.value[i - 1]!.dateConsultation).getFullYear()
  );
}

function libelleOrdonnance(n: number): string {
  if (n === 0) return 'Sans ordonnance';
  return n === 1 ? '1 médicament prescrit' : `${n} médicaments prescrits`;
}
</script>

<style scoped>
.consultations {
  padding: 28px 20px 32px;
}

h2 {
  margin: 0 0 8px;
  font-size: 1.25rem;
  font-weight: 800;
  display: flex;
  align-items: baseline;
  gap: 8px;
}

.compte {
  font-size: 0.9rem;
  font-weight: 600;
  color: var(--sante-pin);
  background: var(--sante-pin-clair);
  border-radius: 999px;
  padding: 1px 9px;
}

.vide {
  color: var(--sante-encre-douce);
}

.frise {
  list-style: none;
  margin: 0;
  padding: 0;
}

.annee {
  margin: 16px 0 4px;
  font-size: 0.875rem;
  font-weight: 600;
  color: var(--sante-encre-douce);
}

.entree {
  all: unset;
  box-sizing: border-box;
  width: 100%;
  display: grid;
  grid-template-columns: 3.25rem 20px 1fr 18px;
  column-gap: 10px;
  cursor: pointer;
  -webkit-tap-highlight-color: transparent;
  border-radius: 10px;
}

.entree:active .contenu {
  background: var(--sante-pin-clair);
}

.entree:focus-visible {
  outline: 2px solid var(--sante-pin);
  outline-offset: 2px;
}

/* Colonne date */
.date {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  padding-top: 12px;
  line-height: 1.1;
}

.jour {
  font-size: 1.5rem;
  font-weight: 800;
}

.mois {
  font-size: 0.875rem;
}

.heure {
  margin-top: 4px;
  font-size: 0.8rem;
  color: var(--sante-encre-douce);
}

/* Rail vertical : le trait continue d'une consultation à l'autre */
.rail {
  position: relative;
  display: flex;
  justify-content: center;
}

.rail::before {
  content: '';
  position: absolute;
  top: 0;
  bottom: 0;
  width: 2px;
  background: var(--sante-trait);
}

li:first-child .rail::before {
  top: 20px;
}

li:last-child .rail::before {
  bottom: auto;
  height: 20px;
}

.point {
  position: relative;
  margin-top: 16px;
  width: 12px;
  height: 12px;
  border-radius: 50%;
  background: var(--sante-papier);
  border: 2px solid var(--sante-pin);
}

li:first-child .point {
  background: var(--sante-pin);
}

/* Contenu */
.contenu {
  display: flex;
  flex-direction: column;
  gap: 2px;
  padding: 10px 10px 14px;
  margin: 2px 0;
  border-radius: 10px;
  transition: background-color 120ms ease;
}

.medecin {
  font-weight: 700;
  font-size: 1.05rem;
}

.lieu {
  color: var(--sante-encre-douce);
  font-size: 0.9rem;
}

.apercu {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 14px;
  margin-top: 6px;
  font-size: 0.9rem;
}

.mesure.hors-norme {
  color: var(--sante-rouge);
  font-weight: 700;
}

.ordonnance {
  margin-top: 4px;
  font-size: 0.85rem;
  color: var(--sante-pin);
  font-weight: 600;
}

.chevron {
  align-self: center;
  color: var(--sante-encre-douce);
  font-size: 18px;
}

.sr-only {
  position: absolute;
  width: 1px;
  height: 1px;
  overflow: hidden;
  clip: rect(0 0 0 0);
  white-space: nowrap;
}
</style>
