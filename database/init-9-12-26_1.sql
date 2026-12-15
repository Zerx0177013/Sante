-- Active: 1764960804106@@127.0.0.1@5432@sante@public
-- le lien compte <-> patient passe de utilisateur.idPatient à patient.idUtilisateur
ALTER TABLE patient ADD COLUMN idUtilisateur INT UNIQUE REFERENCES utilisateur(id);
UPDATE patient p SET idUtilisateur = u.id FROM utilisateur u WHERE u.idPatient = p.id;
ALTER TABLE utilisateur DROP COLUMN idPatient;

CREATE TABLE parametre(            -- référentiel : pulse, temperature, tension, poids
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL UNIQUE,
    unite VARCHAR(20)              -- bpm, °C, mmHg, kg
);

CREATE TABLE medicament(
    id SERIAL PRIMARY KEY,
    nom VARCHAR(255) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE etablissement(
    id SERIAL PRIMARY KEY,
    nom VARCHAR(255) NOT NULL UNIQUE,
    adresse VARCHAR(255) NOT NULL
);

CREATE TABLE medecin(
    id SERIAL PRIMARY KEY,
    nom VARCHAR(255) NOT NULL,
    prenom VARCHAR(255),
    specialite VARCHAR(100),
    numeroOrdre VARCHAR(50) UNIQUE,
    idUtilisateur INT NOT NULL UNIQUE REFERENCES utilisateur(id)
);

INSERT INTO medecin (nom, prenom, specialite, idUtilisateur)
SELECT 'Doe', 'John', 'Médecine générale', id
FROM utilisateur WHERE email = 'john.doe@example.com';

CREATE TABLE consultationMere(
    id SERIAL PRIMARY KEY,
    idPatient INT NOT NULL REFERENCES patient(id),
    idMedecin INT NOT NULL REFERENCES medecin(id),
    idEtablissement INT NOT NULL REFERENCES etablissement(id),
    dateConsultation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE consultationFille(
    id SERIAL PRIMARY KEY,
    idConsultationMere INT NOT NULL REFERENCES consultationMere(id) ON DELETE CASCADE,
    idParametre INT NOT NULL REFERENCES parametre(id),
    valeur NUMERIC(10,2) NOT NULL,
    UNIQUE (idConsultationMere, idParametre)
);

CREATE TABLE ordonnanceMere(
    id SERIAL PRIMARY KEY,
    idConsultationMere INT NOT NULL UNIQUE REFERENCES consultationMere(id) ON DELETE CASCADE,
    dateCreation TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE ordonnanceFille(
    id SERIAL PRIMARY KEY,
    idOrdonnanceMere INT NOT NULL REFERENCES ordonnanceMere(id) ON DELETE CASCADE,
    idMedicament INT NOT NULL REFERENCES medicament(id),
    posologie VARCHAR(255) NOT NULL,
    nbJours INT NOT NULL CHECK (nbJours > 0)
);

-- ===================== DONNÉES DE RÉFÉRENCE =====================

-- tension séparée en systolique / diastolique car consultationFille.valeur est un seul NUMERIC
INSERT INTO parametre (nom, unite) VALUES
    ('Pouls', 'bpm'),
    ('Température', '°C'),
    ('Tension', 'mmHg'),
    ('Poids', 'kg'),
    ('Taille', 'cm');

INSERT INTO medicament (nom, description) VALUES
    ('Paracétamol 500 mg', 'Antalgique et antipyrétique. Douleurs légères à modérées, fièvre.'),
    ('Paracétamol 1 g', 'Antalgique et antipyrétique, dosage adulte.'),
    ('Ibuprofène 400 mg', 'Anti-inflammatoire non stéroïdien (AINS). Douleurs, inflammation, fièvre.'),
    ('Aspirine 500 mg', 'Antalgique, antipyrétique et anti-inflammatoire.'),
    ('Amoxicilline 500 mg', 'Antibiotique de la famille des pénicillines. Infections ORL, respiratoires, urinaires.'),
    ('Amoxicilline + Acide clavulanique 1 g', 'Antibiotique à large spectre (Augmentin).'),
    ('Azithromycine 250 mg', 'Antibiotique macrolide. Infections respiratoires.'),
    ('Ciprofloxacine 500 mg', 'Antibiotique fluoroquinolone. Infections urinaires.'),
    ('Métronidazole 500 mg', 'Antibiotique et antiparasitaire. Amibiase, infections anaérobies.'),
    ('Cotrimoxazole 480 mg', 'Antibiotique (sulfaméthoxazole + triméthoprime).'),
    ('Artéméther + Luméfantrine 20/120 mg', 'Antipaludéen (Coartem). Traitement du paludisme simple.'),
    ('Quinine 300 mg', 'Antipaludéen. Paludisme grave ou en relais.'),
    ('Albendazole 400 mg', 'Antiparasitaire. Vers intestinaux.'),
    ('Oméprazole 20 mg', 'Inhibiteur de la pompe à protons. Reflux, ulcère gastrique.'),
    ('Métoclopramide 10 mg', 'Antiémétique. Nausées et vomissements.'),
    ('SRO (Sels de réhydratation orale)', 'Réhydratation en cas de diarrhée.'),
    ('Lopéramide 2 mg', 'Antidiarrhéique.'),
    ('Loratadine 10 mg', 'Antihistaminique. Allergies, rhinite allergique.'),
    ('Salbutamol 100 µg', 'Bronchodilatateur inhalé. Crise d''asthme.'),
    ('Prednisolone 20 mg', 'Corticoïde. Inflammations, allergies sévères.'),
    ('Amlodipine 5 mg', 'Inhibiteur calcique. Hypertension artérielle.'),
    ('Captopril 25 mg', 'Inhibiteur de l''enzyme de conversion. Hypertension artérielle.'),
    ('Hydrochlorothiazide 25 mg', 'Diurétique thiazidique. Hypertension artérielle.'),
    ('Metformine 850 mg', 'Antidiabétique oral. Diabète de type 2.'),
    ('Glibenclamide 5 mg', 'Sulfamide hypoglycémiant. Diabète de type 2.'),
    ('Fer + Acide folique', 'Supplémentation. Anémie, grossesse.'),
    ('Vitamine C 500 mg', 'Supplémentation vitaminique.'),
    ('Diclofénac 50 mg', 'Anti-inflammatoire non stéroïdien. Douleurs articulaires.'),
    ('Tramadol 50 mg', 'Antalgique opioïde faible. Douleurs modérées à intenses.'),
    ('Diazépam 5 mg', 'Benzodiazépine. Anxiété, convulsions.');

INSERT INTO etablissement (nom, adresse) VALUES
    ('CHU Joseph Ravoahangy Andrianavalona', 'Ampefiloha, Antananarivo 101'),
    ('CHU Befelatanana', 'Befelatanana, Antananarivo 101'),
    ('CHU Anosiala', 'Anosiala, Ambohidratrimo, Antananarivo'),
    ('Hôpital Militaire Soavinandriana', 'Soavinandriana, Antananarivo 101'),
    ('Clinique des Sœurs Franciscaines', 'Ankadifotsy, Antananarivo 101'),
    ('Polyclinique d''Ilafy', 'Ilafy, Antananarivo'),
    ('CSB II Analakely', 'Analakely, Antananarivo 101'),
    ('CSB II Isotry', 'Isotry, Antananarivo 101'),
    ('CHU Tambohobe', 'Tambohobe, Fianarantsoa 301'),
    ('CHU Mahajanga Androva', 'Androva, Mahajanga 401');
