# Front Santé : fiche patient + consultations

New Ionic + Vue app in `front/sante/`, built on the same stack, versions and
conventions as the reference `front/app/` (gargote). **`front/app/` was not modified.**

It currently runs on **dummy data**. Switching to the Java API takes one line in `.env`.

## Run it

```bash
cd front/sante
npm install
npm run dev          # http://localhost:8100
```

`npm run typecheck` and `npm run build` both pass.

## Screens

| Route | Page | What it shows |
|---|---|---|
| `/patients` | `PatientsPage.vue` | Patient list with a name search, used as the entry point |
| `/patients/:id` | `FichePatientPage.vue` | **Fiche patient**: identity, contact details, then the consultation timeline |
| `/patients/:id/consultations/:idConsultation` | `ConsultationPage.vue` | **Consultation detail**: date, doctor, place, vitals, prescription |

Tapping a consultation on the fiche opens its detail page. The back button returns to the fiche.

Every page handles three states: loading (spinner), error (message + "Réessayer"),
and empty (for example "Aucune consultation enregistrée pour ce patient."). An unknown id gives
a specific message ("Aucun patient ne porte le numéro 99.").

## Structure

```
src/
  types/sante.ts              TS types, field-for-field copies of the Java entities
  services/api.ts             all API calls (mock or real, see below)
  services/donneesFictives.ts dummy data (3 patients, 4 consultations)
  utils/format.ts             dates, age, doctor name, normal-range check for vitals
  theme/variables.css         colours, font, dark mode
  components/                 presentational only: they receive props, no API calls
    PatientEntete.vue         props: patient
    ConsultationListe.vue     props: consultations   emits: choisir(idConsultation)
    ConsultationDetail.vue    props: consultation
    MesureTuile.vue           props: mesure
    OrdonnanceFeuille.vue     props: ordonnance, medecin, patient, etablissement
    EtatChargement.vue        props: chargement, erreur  emits: reessayer
  views/                      pages: they fetch through api.ts and pass the data as props
```

The pages own the data and the components only display it, so wiring the API never
touches the components.

## Wiring the API (your part)

### 1. Switch off the mock

In `front/sante/.env`:

```
VITE_API_URL=http://localhost:7777/api   # put your real port here (the PC's IP on a phone)
VITE_USE_MOCK=false
```

Restart `npm run dev` after any `.env` change.

### 2. Endpoints the front calls (`src/services/api.ts`)

| Function | Call | Status |
|---|---|---|
| `getPatients()` | `GET /api/patients` | exists (`PatientController.getAll`) |
| `getPatient(id)` | `GET /api/patient?id=12` | exists (`PatientController.findById`) |
| `getConsultationsPatient(id)` | `GET /api/patient/consultations?id=12` | **to create** (todo: "lister les consultations du patient") |
| `getConsultation(id)` | `GET /api/consultation?id=101` | **to create** (todo: "getConsultationDetails") |

The URLs are suggestions that follow your current `?id=` style. If you pick other ones,
change only the string in `api.ts`. If an endpoint returns `null` or `404`, the front
shows "not found".

### 3. Expected JSON

**Patient**: exactly what `Patient.java` already serialises:

```json
{ "id": 12, "nom": "Rakotomalala Andry", "dateNaissance": "1991-03-12",
  "sexe": { "id": 1, "libelle": "Masculin" },
  "adresse": "Lot IVG 45 Antanimena", "telephone": "+261 34 12 345 67",
  "email": "andry.rakoto@mail.mg" }
```

**Consultation list** (`ConsultationResume[]`). `mesures` and `nbMedicaments` are
optional. If you send them, the timeline shows a preview of the vitals and the number of
medicines prescribed:

```json
[{ "id": 101, "dateConsultation": "2026-12-08T09:30:00",
   "medecin": { "id": 1, "nom": "Rabe", "prenom": "Hery", "specialite": "Médecine générale", "numeroOrdre": "ONM-0421" },
   "etablissement": { "id": 1, "nom": "CHU Befelatanana", "adresse": "Befelatanana" },
   "mesures": [ { "id": 1, "parametre": { "id": 1, "nom": "Pouls", "unite": "bpm" }, "valeur": 104 } ],
   "nbMedicaments": 2 }]
```

**Consultation detail** (`ConsultationDetail`):

```json
{ "id": 101, "dateConsultation": "2026-12-08T09:30:00",
  "patient": { ...Patient },
  "medecin": { ...Medecin },
  "etablissement": { ...Etablissement },
  "mesures": [ { "id": 1, "parametre": { "id": 1, "nom": "Pouls", "unite": "bpm" }, "valeur": 104 } ],
  "ordonnance": {
    "id": 501, "dateCreation": "2026-12-08T09:52:00",
    "lignes": [ { "id": 1, "medicament": { "id": 1, "nom": "Paracétamol 500 mg", "description": "..." },
                  "posologie": "1 comprimé 3 fois par jour", "nbJours": 5 } ]
  } }
```

`ordonnance` may be `null` (the slip then shows "Aucun médicament prescrit").

### 4. Java-side pitfalls I noticed (not fixed: I stayed in `front/`)

- **Infinite JSON recursion**: `ConsultationFille.consultationMere` points back to the
  mother, and `OrdonnanceFille.ordonnanceMere` does too. Serialising `ConsultationMere`
  directly will loop. Either `@JsonIgnore` those back-references or (cleaner) build a DTO
  matching the JSON above.
- **Naming**: the entities use `consultationFilles` / `ordonnanceFilles`, but the front
  expects `mesures` / `ordonnance.lignes`. Either map them in your DTO, or rename the
  fields in `types/sante.ts` plus the 3 components that read them.
- **Ordonnance link**: `ConsultationMere` has no field pointing to its `OrdonnanceMere`
  (the `@OneToOne` is only on the ordonnance side), so you'll need a
  `findByConsultationMere` in `OrdonnanceMereRepository` to fill `ordonnance`.
- **Date format**: without `JavaTimeModule`, Jackson writes `LocalDate` as an array
  (`[1991,3,12]`) or fails. The front **accepts both** the ISO string and the array
  (`utils/format.ts → versDate`), so either works.
- **CORS**: the Vite dev server runs on port 8100, which is a different origin from the API.
  The `/api/*` endpoints must send `Access-Control-Allow-Origin` or the browser will
  block the calls (the page will show the "Impossible de joindre l'API" error).

## Design choices

- **Visual direction: the paper health booklet (carnet de santé).** Deep pine green
  (`#17473f`) on a light paper background. Prescription red (`#b3261e`) is used **only**
  for the ℞ mark and for out-of-range vitals, so red always means "look here".
- **Font**: Atkinson Hyperlegible Next, a typeface designed for legibility, used for
  everything, with tabular figures so values line up. It loads from Google Fonts
  (`index.html`). If there's no network on the phone, it falls back to the system font.
- **Fiche**: identity first (initials, name, age and sex, file number), then contact details
  as a definition list. The phone number and e-mail are tappable (`tel:` / `mailto:`).
- **Consultation list**: a dated vertical timeline, newest first. The year appears once per
  year. Each entry shows the doctor, the place, a preview of the vitals (out-of-range values
  in red with ↑/↓) and the number of medicines.
- **Detail**: vitals as large-number tiles in a 2-column grid. The **prescription is drawn as
  a prescription slip**: red margin, red ℞, one line per medicine with the duration on the
  right, and the doctor's signature line with their *numéro d'ordre*.
- Dark mode follows the phone setting, as in the reference app. Keyboard focus is visible
  and `prefers-reduced-motion` is respected.

### Normal ranges (to check)

`utils/format.ts → PLAGES` flags a value as low or high using adult ranges, matched by
parameter **name** (case and accents ignored):

| Parameter | Range |
|---|---|
| pouls / pulse | 60–100 bpm |
| temperature | 36.1–37.8 °C |
| tension | 9–14 (systolic, cmHg) |

Weight and any parameter not in the table get no badge. **Adjust the names and bounds**
to match the rows in your `parametre` table and the units you actually store. Tension is a
single number in your schema (`valeur NUMERIC`), so only the systolic value is checked.

## Not done / next steps

- The consultation **creation form** (todo: "creation le formulaire pour la consultation")
  is not in this front.
- No authentication: the routes are open. Add a router guard if the API needs a session.
- The `todo.md` items "fonction pour lister les consultations du patient" and
  "getConsultationDetails" stay open on the Java side. The front-end item "creation page
  pour lister la liste de consultation" can be ticked once the API is wired.
- I tested only in headless Chromium, with screenshots of the list, fiche (with and without
  consultations) and detail pages. It has not been tested on an Android device.
