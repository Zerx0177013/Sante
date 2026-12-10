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