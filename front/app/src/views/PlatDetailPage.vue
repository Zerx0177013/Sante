<template>
    <ion-page>
        <ion-header>
            <ion-title>
                Détails du plat
            </ion-title>
            <ion-buttons slot="start">
                <ion-back-button default-href="/tabs/menu" text="Menu" />
            </ion-buttons>
        </ion-header>
        <ion-content>
            <div v-if="chargement" class="ion-text-center ion-padding">
                <ion-spinner />
            </div>

            <div v-else-if="erreur" class="ion-padding">
                <ion-text color="danger">
                    <p>{{ erreur }}</p>
                </ion-text>
                <ion-button expand="block" @click="chargerPlat">Réessayer</ion-button>
            </div>

            <ion-card v-else-if="plat">
                <img v-if="photo" :src="photo" alt="Photo du plat" />
                <ion-card-header>
                    <ion-card-title>{{ plat.nom }}</ion-card-title>
                    <ion-card-subtitle>{{ plat.categorie?.nom }}</ion-card-subtitle>
                </ion-card-header>

                <ion-card-content>
                    <p>{{ plat.description }}</p>
                    <ion-text color="primary">
                        {{ formatAriary(Number(plat.prix)) }}
                    </ion-text>
                    <ion-button slot="end" fill="clear" :disabled="!plat.disponible"
                        @click.stop.prevent="ajouterAuPanier(plat)" expand="block">
                        <ion-icon slot="icon-only" :icon="addCircleOutline" />
                    </ion-button>
                </ion-card-content>
                <ion-badge v-if="!plat.disponible" color="secondary">Épuisé</ion-badge>
            </ion-card>
            <ion-button expand="block" class="ion-margin-top" @click="prendrePhoto">Prendre une photo</ion-button>

        </ion-content>
    </ion-page>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue';

import { IonIcon, IonBackButton, IonButton, IonSpinner, IonPage, IonHeader, IonButtons, IonCardTitle, IonCardHeader, IonCardContent, IonCardSubtitle, IonTitle, IonContent, IonText, IonCard, IonBadge } from '@ionic/vue';
import { useRoute } from 'vue-router'
import api from '@/services/api';
import { formatAriary } from '@/utils/format';
import { usePanier } from '../composables/usePanier';
import { addCircleOutline } from 'ionicons/icons';
import type { Plat } from '@/types/gargote';
const { ajouterAuPanier } = usePanier();


const plat = ref<Plat | null>(null);
const chargement = ref(false);
const erreur = ref<string | null>(null);

const route = useRoute()
const id: number = Number(route.params.id);

import { Camera } from '@capacitor/camera';

const photo = ref<string | undefined>(undefined);

async function prendrePhoto() {
    try {
        const resultat = await Camera.takePhoto({ quality: 60, targetWidth: 800 });
        photo.value = resultat.webPath;
    } catch {
        // l'utilisateur a annulé
    }
}


async function chargerPlat() {
    chargement.value = true;
    try {
        plat.value = await api.getPlat(id);
    } catch (e) {
        erreur.value = "Impossible de joindre l'API. Est-elle lancée ?";
        console.log(id);
        console.error(e);
    } finally {
        chargement.value = false;
    }
}

onMounted(chargerPlat);
</script>