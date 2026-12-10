# Guide : modifier le front Santé et le brancher sur l'API Java

Ce guide concerne l'application `front/sante/` (Ionic + Vue). Il explique comment les
données arrivent jusqu'aux vues, comment passer des données fictives à l'API Java, et
quoi modifier quand le JSON renvoyé par Java ne correspond pas à ce que les vues attendent.

Tout ce qui est dit sur le comportement de l'API a été vérifié dans le code du projet
(`deploy.sh`, `standalone/synchro/synchro.go`, les entités Java) et dans le framework roro.

---

## 1. Lancer le projet

```bash
cd front/sante
npm install          # une seule fois
npm run dev          # http://localhost:8100
npm run typecheck    # vérifie les types : à lancer après chaque modification
npm run build        # typecheck + build dans dist/
```

`npm run typecheck` est le filet de sécurité. Si vous renommez un champ dans un type,
il liste tous les endroits à corriger.

---

## 2. Comment une donnée arrive à l'écran

```
API Java  (Tomcat : http://localhost:8080/sante/api/...)
   │  JSON
   ▼
src/services/api.ts          seul fichier qui appelle fetch()
   │  objets typés (src/types/sante.ts)
   ▼
src/views/*Page.vue          charge les données, gère chargement / erreur
   │  props
   ▼
src/components/*.vue         affiche seulement, ne connaît pas l'API
```

**Règle à garder** : quand le JSON de Java change, on corrige `api.ts` (et
éventuellement `types/sante.ts`), pas les composants. On ne touche un composant que
pour changer ce qui est affiché.

| Je veux… | Je modifie… |
|---|---|
| passer des données fictives à l'API | [.env](.env) |
| changer l'URL d'un endpoint | [src/services/api.ts](src/services/api.ts) |
| accepter un JSON aux noms de champs différents | [src/services/api.ts](src/services/api.ts) (adaptateur, §6) |
| afficher un champ de plus | [types/sante.ts](src/types/sante.ts), puis [donneesFictives.ts](src/services/donneesFictives.ts), puis le composant (§7.1) |
| changer les plages normales des paramètres | [src/utils/format.ts](src/utils/format.ts) (`PLAGES`) |
| changer un texte d'erreur ou un message vide | la page (`views/`) ou le composant concerné (§7.6) |
| changer les couleurs, la police | [src/theme/variables.css](src/theme/variables.css) |
| ajouter un écran | `views/` + [src/router/index.ts](src/router/index.ts) (§7.8) |

---

## 3. Les fichiers

```
src/
  types/sante.ts              types TypeScript, copiés des entités Java (le "contrat" des vues)
  services/api.ts             appels à l'API ; renvoie les données fictives si VITE_USE_MOCK=true
  services/donneesFictives.ts données fictives (3 patients, 4 consultations)
  utils/format.ts             dates, âge, nom du médecin, plages normales des paramètres
  theme/variables.css         couleurs, police, mode sombre, barre du haut
  router/index.ts             routes
  views/
    PatientsPage.vue          /patients                                   liste des patients
    FichePatientPage.vue      /patients/:id                               fiche + consultations
    ConsultationPage.vue      /patients/:id/consultations/:idConsultation détail
  components/
    PatientEntete.vue         props : patient
    ConsultationListe.vue     props : consultations        événement : choisir(idConsultation)
    ConsultationDetail.vue    props : consultation
    MesureTuile.vue           props : mesure
    OrdonnanceFeuille.vue     props : ordonnance, medecin, patient, etablissement
    EtatChargement.vue        props : chargement, erreur   événement : reessayer
```

---

## 4. Brancher l'API, étape par étape

### 4.1 Vérifier l'endpoint avant de toucher au front

L'application Java est déployée dans Tomcat sous le contexte `/sante` (voir `deploy.sh`) :
l'API est donc sur `http://localhost:8080/sante/api/...` (c'est aussi l'URL qu'utilise
`synchro.go`).

```bash
curl "http://localhost:8080/sante/api/patients"
curl "http://localhost:8080/sante/api/patient?id=12"
```

Comparez la réponse avec la carte des champs (§5). Si les noms correspondent, la vue
fonctionnera sans modification.

> roro remplit chaque paramètre de la méthode Java avec `request.getParameter(nom)` :
> `findById(Integer id, ...)` lit donc `?id=12`. Le nom après `?` doit être
> **exactement** le nom du paramètre Java.

### 4.2 Corriger l'adresse dans `.env`

La valeur actuelle `http://localhost:7777/api` est un exemple et **ne correspond pas** à votre
serveur. Selon la solution choisie au §4.3 :

```bash
# avec le proxy Vite (recommandé en développement)
VITE_API_URL=/sante/api

# sans proxy (il faut alors les en-têtes CORS côté Java)
VITE_API_URL=http://localhost:8080/sante/api
```

### 4.3 Régler le CORS

Le front tourne sur le port 8100 et l'API sur le port 8080. Pour le navigateur, ce sont deux
origines différentes : il bloque les réponses si le serveur n'envoie pas
`Access-Control-Allow-Origin`, et **roro n'envoie aucun en-tête CORS**.

De plus, `api.ts` envoie `Content-Type: application/json` sur chaque requête, y compris les GET.
Entre deux origines différentes, le navigateur envoie donc d'abord une requête `OPTIONS` de
pré-vérification.

**Solution A : proxy Vite (recommandée en développement, rien à changer côté Java).**
Le navigateur appelle `localhost:8100/sante/api/...` et Vite transmet à Tomcat. Pour le
navigateur, c'est la même origine, donc il n'y a ni CORS ni pré-vérification.

Dans [vite.config.js](vite.config.js), remplacez la ligne `server` par :

```js
server: {
  port: 8100,
  host: true,
  proxy: {
    '/sante/api': { target: 'http://localhost:8080', changeOrigin: true },
  },
},
```

puis mettez `VITE_API_URL=/sante/api` dans `.env`.

**Solution B : filtre CORS côté Java** (obligatoire pour le téléphone si vous n'utilisez
pas CapacitorHttp, voir §11). Un `Filter` sur `/api/*` qui ajoute à toutes les réponses :

```java
r.setHeader("Access-Control-Allow-Origin", "*");
r.setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
r.setHeader("Access-Control-Allow-Headers", "Content-Type");   // à cause de api.ts
```

Le servlet de roro ne redéfinit que `doGet` et `doPost` : les `OPTIONS` sont gérées par le
comportement par défaut de `HttpServlet` (réponse 200), qui suffit si le filtre ajoute les en-têtes.

### 4.4 Couper les données fictives

Dans `.env` :

```bash
VITE_USE_MOCK=false
```

**Relancez `npm run dev`** (Ctrl+C puis `npm run dev`) : Vite ne relit `.env` qu'au démarrage.

### 4.5 Brancher un endpoint à la fois

Chaque fonction de [api.ts](src/services/api.ts) commence par `if (MOCK) return ...`. Pour
garder les données fictives sur un endpoint qui n'existe pas encore côté Java, remplacez
temporairement `if (MOCK)` par `if (true)` dans **cette** fonction.

C'est important pour la fiche : [FichePatientPage.vue](src/views/FichePatientPage.vue) charge le
patient **et** ses consultations avec `Promise.all`. Si l'endpoint des consultations n'existe pas,
**toute la fiche** s'affiche en erreur, même si `/api/patient` fonctionne. Gardez donc
`getConsultationsPatient` en fictif tant que l'endpoint n'est pas prêt.
La liste sera vide, ou fictive si l'id du patient vaut 12 ou 13, les ids des données fictives.

| Fonction (`api.ts`) | Appel | Côté Java |
|---|---|---|
| `getPatients()` | `GET /api/patients` | existe : `PatientController.getAll` |
| `getPatient(id)` | `GET /api/patient?id=12` | existe : `PatientController.findById` |
| `getConsultationsPatient(id)` | `GET /api/patient/consultations?id=12` | **à créer** |
| `getConsultation(id)` | `GET /api/consultation?id=101` | **à créer** |

Les deux dernières URLs sont des propositions. Si vous en choisissez d'autres, changez
seulement la chaîne dans `api.ts`.

> Laissez ces endpoints sans `@Auth`, comme `getAll` et `findById`. Avec `@Auth`, roro
> répond 401 (non connecté) ou 403 (mauvais rôle) avec une page HTML, et le front affiche
> « Impossible de joindre l'API ».

---

## 5. Carte des champs : ce que chaque vue lit

C'est le tableau à consulter quand le JSON de Java diffère. Un champ **obligatoire**
absent du JSON fait planter l'affichage du composant : zone vide, et dans la console une erreur
`Cannot read properties of undefined (reading '…')`. Un champ **facultatif** absent est
simplement masqué.

**Patient** (`GET /api/patient?id=`, `GET /api/patients`)

| Champ | Utilisé par | Obligatoire |
|---|---|---|
| `id` | liste (lien), en-tête (n° de dossier) | oui |
| `nom` | liste, en-tête, ordonnance, titre du détail | oui |
| `dateNaissance` | liste (âge), en-tête (âge, date) | oui |
| `sexe.libelle` | liste, en-tête | oui |
| `adresse` | en-tête | oui |
| `email` | en-tête (lien `mailto:`) | oui |
| `telephone` | en-tête (lien `tel:`) | non (`null` → « Non renseigné ») |

**Consultation dans la liste** (`ConsultationListe.vue`)

| Champ | Affichage | Obligatoire |
|---|---|---|
| `id` | ouverture du détail | oui |
| `dateConsultation` | jour, mois, heure, année de la frise | oui |
| `medecin.nom`, `medecin.prenom` | « Dr Hery Rabe » | `nom` oui, `prenom` non |
| `etablissement.nom` | sous le médecin | oui |
| `mesures[]` | aperçu des valeurs (rouge si hors norme) | non (ligne masquée) |
| `nbMedicaments` | « 2 médicaments prescrits » | non (ligne masquée) |

**Consultation détaillée** (`ConsultationDetail.vue`, `MesureTuile.vue`, `OrdonnanceFeuille.vue`)

| Champ | Affichage | Obligatoire |
|---|---|---|
| `dateConsultation` | titre et heure | oui |
| `patient.nom` | titre de la page, « Pour … » sur l'ordonnance | oui |
| `medecin.nom` / `prenom` / `specialite` / `numeroOrdre` | médecin, signature | `nom` oui, le reste non |
| `etablissement.nom` / `adresse` | lieu, en-tête de l'ordonnance | oui |
| `mesures[].parametre.nom` / `.unite`, `mesures[].valeur`, `mesures[].id` | tuiles | oui (le tableau peut être vide) |
| `ordonnance` | feuille d'ordonnance | non (`null` → « Aucun médicament prescrit ») |
| `ordonnance.dateCreation` | « Le 8 décembre 2026 » | oui si `ordonnance` existe |
| `ordonnance.lignes[].medicament.nom`, `.posologie`, `.nbJours`, `.id` | lignes de l'ordonnance | oui |
| `ordonnance.lignes[].medicament.description` | sous la posologie | non |

Les types complets sont dans [types/sante.ts](src/types/sante.ts).

---

## 6. Quand le JSON Java ne correspond pas

Cas le plus probable : si vous sérialisez `ConsultationMere` directement, Java renvoie
`consultationFilles` là où le front attend `mesures`, et l'ordonnance n'y figure pas
(`ConsultationMere` n'a pas de champ vers `OrdonnanceMere`).

### 6.1 Solution recommandée : un adaptateur dans `api.ts`

On garde les types du front tels quels, et on convertit la réponse Java au moment de
l'appel. Aucune vue n'est modifiée.

```ts
// En haut de api.ts, compléter l'import :
import type {
  ConsultationDetail, ConsultationResume, DateJava, Etablissement,
  LigneOrdonnance, Medecin, MesureParametre, Patient,
} from "@/types/sante";

/** Ce que Java renvoie réellement (à ajuster selon votre DTO). */
interface ConsultationJava {
  id: number;
  dateConsultation: DateJava;
  patient: Patient;
  medecin: Medecin;
  etablissement: Etablissement;
  consultationFilles: MesureParametre[];
  ordonnance: { id: number; dateCreation: DateJava; ordonnanceFilles: LigneOrdonnance[] } | null;
}

function versConsultationDetail(j: ConsultationJava): ConsultationDetail {
  return {
    id: j.id,
    dateConsultation: j.dateConsultation,
    patient: j.patient,
    medecin: j.medecin,
    etablissement: j.etablissement,
    // tri par id de paramètre : les tuiles gardent toujours le même ordre
    mesures: [...(j.consultationFilles ?? [])].sort((a, b) => a.parametre.id - b.parametre.id),
    ordonnance: j.ordonnance
      ? { id: j.ordonnance.id, dateCreation: j.ordonnance.dateCreation, lignes: j.ordonnance.ordonnanceFilles ?? [] }
      : null,
  };
}

function versConsultationResume(j: ConsultationJava): ConsultationResume {
  const d = versConsultationDetail(j);
  return {
    id: d.id,
    dateConsultation: d.dateConsultation,
    medecin: d.medecin,
    etablissement: d.etablissement,
    mesures: d.mesures,
    nbMedicaments: d.ordonnance?.lignes.length ?? 0,
  };
}
```

Puis, dans l'objet exporté, seule la partie « vraie API » change :

```ts
async getConsultationsPatient(idPatient: number): Promise<ConsultationResume[]> {
  if (MOCK) { /* inchangé */ }
  const json = await requete<ConsultationJava[]>("/patient/consultations?id=" + idPatient);
  return json.map(versConsultationResume);
},

async getConsultation(id: number): Promise<ConsultationDetail> {
  if (MOCK) { /* inchangé */ }
  const json = await requete<ConsultationJava | null>("/consultation?id=" + id);
  return json ? versConsultationDetail(json) : introuvable("Consultation");
},
```

Côté Java, deux points à prévoir pour que ce JSON existe :

- **Récursion infinie** : `ConsultationFille.consultationMere` et
  `OrdonnanceFille.ordonnanceMere` pointent vers le parent. Sérialisés tels quels, ils bouclent
  (erreur 500, `Infinite recursion` dans les logs). Mettez `@JsonIgnore` sur ces deux champs,
  ou renvoyez un DTO.
- **Ordonnance** : il faut la chercher (`findByConsultationMere` dans
  `OrdonnanceMereRepository`) et l'ajouter au DTO.

### 6.2 Autre solution : renommer dans le front

Si vous préférez garder les noms Java partout (par exemple `consultationFilles`) :

1. renommez le champ dans [types/sante.ts](src/types/sante.ts) ;
2. lancez `npm run typecheck` : il liste chaque fichier à corriger (données fictives et
   composants, voir la carte du §5) ;
3. corrigez jusqu'à ce que `typecheck` ne signale plus rien.

C'est plus long et ça touche les vues, d'où la préférence pour l'adaptateur.

---

## 7. Recettes pour modifier les vues

### 7.1 Afficher un champ de plus (exemple : groupe sanguin)

1. **Type** : dans [types/sante.ts](src/types/sante.ts), interface `Patient` :
   ```ts
   groupeSanguin: string | null;
   ```
2. **Données fictives** : `npm run typecheck` signale les patients de
   [donneesFictives.ts](src/services/donneesFictives.ts) auxquels il manque le champ. Ajoutez par exemple
   `groupeSanguin: "O+"`.
3. **Vue** : dans [PatientEntete.vue](src/components/PatientEntete.vue), ajoutez une ligne
   dans `<dl class="coordonnees">`. La mise en forme (colonnes, traits) s'applique toute seule :
   ```vue
   <div>
     <dt>Groupe sanguin</dt>
     <dd>
       <span v-if="patient.groupeSanguin">{{ patient.groupeSanguin }}</span>
       <span v-else class="vide">Non renseigné</span>
     </dd>
   </div>
   ```

### 7.2 Retirer un champ

Supprimez la ligne `<div><dt>…</dt><dd>…</dd></div>` correspondante dans le composant. Le type
peut rester tel quel.

### 7.3 Paramètres vitaux : en ajouter, régler les plages

- **Nouveau paramètre** (par exemple saturation) : rien à changer dans les vues. Les tuiles et
  l'aperçu de la liste sont générés à partir de `mesures`, quels que soient les paramètres.
- **Valeurs hors norme** : la table `PLAGES` de [utils/format.ts](src/utils/format.ts) associe un nom de
  paramètre (en minuscules, sans accents) à `[minimum, maximum]` :
  ```ts
  const PLAGES: Record<string, [number, number]> = {
    pouls: [60, 100],
    temperature: [36.1, 37.8],
    tension: [9, 14],        // systolique, cmHg
    saturation: [95, 100],   // exemple d'ajout
  };
  ```
  Les clés doivent correspondre aux noms de la table `parametre`, et les bornes à
  l'unité stockée. Un paramètre absent de la table (le poids par exemple) n'a pas de badge.
- **Ordre des tuiles** : c'est l'ordre du tableau `mesures` reçu. Pour le fixer, triez dans
  l'adaptateur (§6.1, tri par `parametre.id`) ou faites un `ORDER BY` côté Java.

### 7.4 Aperçu dans la liste des consultations

`mesures` et `nbMedicaments` sont facultatifs dans la liste. Si l'endpoint ne les renvoie pas, la
frise n'affiche que la date, le médecin et le lieu. Rien à modifier.

### 7.5 Changer une URL ou un nom de paramètre

Uniquement dans [api.ts](src/services/api.ts). Exemple, si la méthode Java est
`listerConsultations(Integer idPatient, ...)` :

```ts
return requete("/consultations?idPatient=" + idPatient);
```

### 7.6 Changer les textes

| Texte | Fichier |
|---|---|
| « Impossible de joindre l'API… », « Aucun patient ne porte le numéro… » | les trois pages de `views/` (bloc `catch`) |
| « Aucune consultation enregistrée pour ce patient. » | `ConsultationListe.vue` |
| « 2 médicaments prescrits », « Sans ordonnance » | `ConsultationListe.vue` (`libelleOrdonnance`) |
| « Aucun paramètre saisi. » | `ConsultationDetail.vue` |
| « Aucun médicament prescrit lors de cette consultation. » | `OrdonnanceFeuille.vue` |
| « Dans la normale », « ↑ Supérieur à la normale »… | `MesureTuile.vue` (`libelles`) |

### 7.7 Changer l'apparence

- Couleurs : variables `--sante-*` dans [variables.css](src/theme/variables.css) (`--sante-pin` est la
  couleur principale, `--sante-rouge` est réservé au ℞ et aux valeurs hors norme). Le mode
  sombre a son propre bloc dans le même fichier.
- Style d'un composant : son bloc `<style scoped>`.
- Barre du haut, bouton retour, recherche : règles globales dans `variables.css`.
- Piège Ionic : sa palette sombre définit ses variables sur `:root.md`, une règle plus
  précise que `:root`. Pour qu'une variable du mode sombre s'applique, déclarez-la dans le
  bloc existant `:root, :root.md, :root.ios`. Même chose pour les composants Ionic, dont les
  styles internes l'emportent sur un simple sélecteur de balise : ajoutez une classe
  (`ion-searchbar.md`) si une règle semble ignorée.

### 7.8 Ajouter un écran (exemple : ordonnances du patient)

1. Une fonction dans `api.ts` (avec sa version fictive si besoin).
2. Un composant d'affichage dans `components/`, qui ne reçoit que des props.
3. Une page dans `views/`, sur ce modèle :

```vue
<template>
  <ion-page>
    <ion-header class="ion-no-border">
      <ion-toolbar>
        <ion-buttons slot="start">
          <ion-back-button :default-href="`/patients/${idPatient}`" text="Fiche" />
        </ion-buttons>
        <ion-title>Ordonnances</ion-title>
      </ion-toolbar>
    </ion-header>

    <ion-content>
      <EtatChargement :chargement="chargement" :erreur="erreur" @reessayer="charger">
        <MonComposant v-if="donnees" :donnees="donnees" />
      </EtatChargement>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { useRoute } from 'vue-router';
import { IonBackButton, IonButtons, IonContent, IonHeader, IonPage, IonTitle, IonToolbar } from '@ionic/vue';
import api from '@/services/api';
import EtatChargement from '@/components/EtatChargement.vue';
import MonComposant from '@/components/MonComposant.vue';

const idPatient = Number(useRoute().params.id);
const donnees = ref<MonType | null>(null);
const chargement = ref(true);
const erreur = ref<string | null>(null);

async function charger() {
  chargement.value = true;
  erreur.value = null;
  try {
    donnees.value = await api.maFonction(idPatient);
  } catch (e) {
    console.error(e);
    erreur.value = "Impossible de charger les ordonnances. Réessayez.";
  } finally {
    chargement.value = false;
  }
}

onMounted(charger);
</script>
```

4. La route dans [router/index.ts](src/router/index.ts) :
   ```ts
   { path: '/patients/:id/ordonnances', component: () => import('@/views/OrdonnancesPage.vue') },
   ```

---

## 8. Les dates

roro sérialise avec Jackson + `JavaTimeModule`, `WRITE_DATES_AS_TIMESTAMPS` désactivé : les
dates arrivent en chaînes ISO, ce que le front attend.

| Java | JSON reçu |
|---|---|
| `LocalDate` | `"1991-03-12"` |
| `LocalDateTime` | `"2026-12-08T09:30:00"` ou `"2026-12-08T09:30:00.123456"` (microsecondes de Postgres, bien lues par Chrome et Android) |

Toutes les conversions passent par `versDate()` dans [utils/format.ts](src/utils/format.ts), qui accepte
aussi le format tableau (`[1991, 3, 12]`). Fonctions disponibles : `formatDateCourte`,
`formatDateLongue`, `formatHeure`, `partiesDate`, `calculerAge`.

---

## 9. Ce que « Impossible de joindre l'API » veut vraiment dire

Avec le code actuel, ce message s'affiche dans **tous** les cas d'échec sauf « introuvable » :

- l'API est éteinte ou l'adresse est fausse ;
- le navigateur a bloqué la réponse (CORS) ;
- l'API a répondu une **page HTML d'erreur**. Quand roro appelle `sendError` (401, 403,
  route inconnue, exception), Tomcat renvoie du HTML, et `reponse.json()` dans `requete()`
  échoue sur ce HTML.

Pour savoir lequel : **F12 → onglet Réseau**, cliquez sur la requête et regardez son statut et
sa réponse. La console affiche aussi l'erreur complète (`console.error` dans chaque page).

**Amélioration possible** (à faire si vous voulez des messages précis) : remplacer `requete()`
dans `api.ts` par cette version, qui distingue « serveur injoignable » (statut 0) et
« le serveur a répondu une erreur » (statut HTTP réel), et n'envoie plus `Content-Type`
sur les GET (donc plus de pré-vérification CORS) :

```ts
async function requete<T>(chemin: string, options: RequestInit = {}): Promise<T> {
  const url = BASE_URL + chemin;
  let reponse: Response;
  try {
    reponse = await fetch(url, options);
  } catch {
    throw new ErreurApi("API injoignable : " + url, 0);   // serveur éteint, mauvaise adresse, CORS
  }
  const texte = await reponse.text();                     // HTML possible en cas d'erreur
  if (!reponse.ok) throw new ErreurApi(`Erreur ${reponse.status} sur ${url}`, reponse.status);
  return (texte ? JSON.parse(texte) : null) as T;
}
```

Les pages peuvent ensuite tester `e.statut` (0, 401, 403, 404, 500…) dans leur `catch`
pour afficher le bon message.

---

## 10. Dépannage

| Symptôme | Cause probable | Solution |
|---|---|---|
| Les données fictives s'affichent toujours | `VITE_USE_MOCK` n'est pas à `false`, ou Vite n'a pas été relancé | modifier `.env`, puis Ctrl+C et `npm run dev` |
| Console : `ERR_CONNECTION_REFUSED` | Tomcat arrêté, ou adresse `7777` encore dans `.env` | lancer Tomcat, corriger `.env` (§4.2) |
| Console : `blocked by CORS policy` | appel direct de :8100 vers :8080 | proxy Vite ou filtre CORS (§4.3) |
| Console : `SyntaxError: Unexpected token '<'` | l'API a répondu une page HTML (401, 403, 404, 500) | onglet Réseau pour voir le statut (§9) |
| Toute la fiche en erreur alors que `/api/patient` marche | l'endpoint des consultations n'existe pas encore | le garder en fictif (§4.5) |
| Zone vide + `Cannot read properties of undefined (reading '…')` | champ absent ou renommé dans le JSON | carte des champs (§5), adaptateur (§6.1) |
| « Aucun patient ne porte le numéro X » pour un patient qui existe | nom du paramètre différent de `id`, ou Java renvoie `null` | tester avec `curl` (§4.1) |
| Erreur 500, `Infinite recursion` ou `StackOverflowError` dans les logs Tomcat | liens retour fille → mère sérialisés | `@JsonIgnore` ou DTO (§6.1) |
| « Invalid Date » à l'écran | date dans un format inattendu | vérifier le JSON, `versDate()` (§8) |
| Erreur 401 / 403 | `@Auth` sur l'endpoint | le retirer pour les endpoints `/api` |
| Rien ne charge sur le téléphone | `localhost` désigne le téléphone, et le proxy n'existe pas dans l'APK | §11 |

---

## 11. Sur téléphone (build Capacitor)

Le proxy Vite n'existe qu'avec `npm run dev`. Dans l'application installée, le front appelle
l'API directement :

1. `.env` : `VITE_API_URL=http://<IP du PC>:8080/sante/api` (téléphone et PC sur le même
   réseau).
2. CORS : soit le filtre Java (§4.3, solution B), soit les requêtes natives de Capacitor, qui
   ne sont pas soumises au CORS. Pour ces dernières, dans [capacitor.config.json](capacitor.config.json) :
   ```json
   "plugins": { "CapacitorHttp": { "enabled": true } }
   ```
3. Le projet Android n'est pas encore créé :
   ```bash
   npm install @capacitor/android
   npx cap add android
   npm run build && npx cap sync android
   npx cap open android
   ```

Le HTTP non chiffré est déjà autorisé (`cleartext`, `allowMixedContent` dans
`capacitor.config.json`).

---

## 12. Plus tard : envoyer des données (POST)

roro ne lit **pas** de corps JSON : il remplit les paramètres Java avec
`request.getParameter(...)`, comme pour vos formulaires JSP. Il faut donc envoyer des champs de
formulaire, avec les mêmes noms (`name=`) que dans le formulaire JSP qui fonctionne déjà :

```ts
creerConsultation(champs: Record<string, string>) {
  return requete("/consultation", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded;charset=UTF-8" },
    body: new URLSearchParams(champs),
  });
},
```

L'endpoint Java doit être annoté `@Rest` pour répondre en JSON plutôt qu'avec une page JSP.

---

## 13. Checklist de branchement

- [ ] `curl` sur chaque endpoint renvoie du JSON conforme à la carte des champs (§5)
- [ ] `.env` : bonne adresse (§4.2), `VITE_USE_MOCK=false`
- [ ] proxy Vite ou filtre CORS en place (§4.3)
- [ ] `npm run dev` relancé
- [ ] la liste des patients s'affiche
- [ ] la fiche d'un patient existant s'affiche avec ses consultations
- [ ] un id inexistant (`/patients/99999`) affiche « Aucun patient ne porte le numéro… »
- [ ] un patient sans consultation affiche « Aucune consultation enregistrée… »
- [ ] une consultation sans ordonnance affiche « Aucun médicament prescrit… »
- [ ] `npm run typecheck` ne signale rien
