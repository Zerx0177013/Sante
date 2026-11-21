-- Active: 1764960804106@@127.0.0.1@5432@sante@public
CREATE database sante;

\c sante;

CREATE TABLE sexe(
    id SERIAL PRIMARY KEY,
    libelle VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE patient(
    id SERIAL PRIMARY KEY,
    nom VARCHAR(255) NOT NULL,
    dateNaissance DATE NOT NULL,
    idSexe INT NOT NULL,
    adresse VARCHAR(255) NOT NULL,
    telephone VARCHAR(20),
    email VARCHAR(150) NOT NULL UNIQUE,
    dateCreation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dateModification TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (idSexe) REFERENCES sexe(id)
);

--medecin, patient
CREATE TABLE utilisateurRole(
    id SERIAL PRIMARY KEY,
    libelle VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE utilisateur(
    id SERIAL PRIMARY KEY,
    nom VARCHAR(255),
    email VARCHAR(150) NOT NULL UNIQUE,
    motDePasse VARCHAR(255) NOT NULL,
    idRole INT NOT NULL,
    idPatient INT NULL,
    dateCreation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dateModification TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (idRole) REFERENCES utilisateurRole(id),
    FOREIGN KEY (idPatient) REFERENCES patient(id)
);

INSERT INTO sexe (libelle) VALUES 
('Masculin'),
('Féminin');

INSERT INTO utilisateurRole (libelle) VALUES 
('Médecin'),
('Patient');

INSERT INTO utilisateur (nom, email, motDePasse, idRole) VALUES 
('Dr. John Doe', 'john.doe@example.com', 'password123', 1);