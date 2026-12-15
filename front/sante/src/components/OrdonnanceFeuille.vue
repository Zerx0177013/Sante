<!--
  L'ordonnance, présentée comme une feuille de prescription.
  Props : ordonnance (null si aucune), medecin, patient, etablissement
-->
<template>
  <article class="feuille" aria-labelledby="titre-ordonnance">
    <header class="tete">
      <span class="rx" aria-hidden="true">℞</span>
      <div>
        <h2 id="titre-ordonnance">Ordonnance</h2>
        <p class="sous-titre">
          {{ etablissement.nom }}<br />
          <span v-if="ordonnance" class="chiffres">Le {{ formatDateLongue(ordonnance.dateCreation) }}</span>
        </p>
      </div>
    </header>

    <p class="pour">Pour <strong>{{ patient.nom }}</strong></p>

    <p v-if="!ordonnance || ordonnance.ordonnanceFilles.length === 0" class="vide">
      Aucun médicament prescrit lors de cette consultation.
    </p>

    <ul v-else class="lignes">
      <li v-for="l in ordonnance.ordonnanceFilles" :key="l.id">
        <div class="ligne-tete">
          <span class="medicament">{{ l.medicament.nom }}</span>
          <span class="duree chiffres">{{ l.nbJours }}&nbsp;{{ l.nbJours > 1 ? 'jours' : 'jour' }}</span>
        </div>
        <p class="posologie">{{ l.posologie }}</p>
        <p v-if="l.medicament.description" class="description">{{ l.medicament.description }}</p>
      </li>
    </ul>

    <footer class="signature">
      <span class="trait" aria-hidden="true" />
      <span class="signataire">{{ nomMedecin(medecin) }}</span>
      <span v-if="medecin.numeroOrdre" class="ordre chiffres">N° d'ordre {{ medecin.numeroOrdre }}</span>
    </footer>
  </article>
</template>

<script setup lang="ts">
import type { Etablissement, Medecin, Ordonnance, Patient } from '@/types/sante';
import { formatDateLongue, nomMedecin } from '@/utils/format';

defineProps<{
  ordonnance: Ordonnance | null;
  medecin: Medecin;
  patient: Patient;
  etablissement: Etablissement;
}>();
</script>

<style scoped>
.feuille {
  position: relative;
  background: var(--sante-feuille);
  color: var(--sante-encre);
  border: 1px solid var(--sante-trait);
  border-radius: 4px;
  padding: 20px 20px 18px 26px;
  /* Marge rouge du papier à ordonnance */
  background-image: linear-gradient(
    to right,
    transparent 13px,
    var(--sante-rouge) 13px,
    var(--sante-rouge) 14px,
    transparent 14px
  );
  background-repeat: no-repeat;
  box-shadow: 0 1px 0 var(--sante-trait), 0 6px 0 -3px var(--sante-feuille),
    0 6px 0 -2px var(--sante-trait);
}

.tete {
  display: flex;
  gap: 14px;
  align-items: flex-start;
  padding-bottom: 14px;
  border-bottom: 1px dashed var(--sante-trait);
}

.rx {
  font-family: Georgia, 'Times New Roman', serif;
  font-size: 3.25rem;
  line-height: 0.9;
  color: var(--sante-rouge);
}

h2 {
  margin: 2px 0 2px;
  font-size: 1.25rem;
  font-weight: 800;
}

.sous-titre {
  margin: 0;
  font-size: 0.875rem;
  color: var(--sante-encre-douce);
  line-height: 1.4;
}

.pour {
  margin: 14px 0 6px;
  font-size: 0.95rem;
}

.vide {
  color: var(--sante-encre-douce);
  margin: 12px 0 8px;
}

.lignes {
  list-style: none;
  margin: 0;
  padding: 0;
}

.lignes li {
  padding: 12px 0;
  border-bottom: 1px solid var(--sante-trait);
}

.lignes li:last-child {
  border-bottom: none;
}

.ligne-tete {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  gap: 12px;
}

.medicament {
  font-weight: 800;
  font-size: 1.05rem;
}

.duree {
  flex: none;
  font-weight: 700;
  color: var(--sante-pin);
  font-size: 0.9rem;
}

.posologie {
  margin: 4px 0 0;
  line-height: 1.45;
}

.description {
  margin: 2px 0 0;
  font-size: 0.85rem;
  color: var(--sante-encre-douce);
}

.signature {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  margin-top: 18px;
}

.trait {
  width: 55%;
  max-width: 200px;
  border-bottom: 1px solid var(--sante-encre);
  margin-bottom: 6px;
  height: 28px;
}

.signataire {
  font-weight: 700;
}

.ordre {
  font-size: 0.8rem;
  color: var(--sante-encre-douce);
}
</style>
