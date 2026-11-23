# Sprint 1:
- Table patient : simple
- Table utilisateur : la ou il y a des medecins et patients
- Table role : medecin, patient

Dans la table utilisateur on va mettre informations comme mail, nom, password (hashed), etc

Flow:
    Medecin:
        Login -> Page info -> crud patient (Nom, Mail, password)
    Patient:
        Login -> Page information personnel (just mail et nom);

- [x] module : authentification
  - [x] creation du service auth
  - [x] creation de fonction auth()
    - [x] check l'email 
    - [x] check mdp
    - [x] return true if all of them are true
  - [x] creation AuthController()
    - [x] appel de auth()
    - [x] if true
      - [x] we find via findByEmail and get the role
      - [x] insert into session email and role
      - [x] redirect with ModAndView
  - [x] fonction pour redirect vers la page de login
  - [x] creation du dto
  - [x] creation de la page de login

- [x] Page Home
  - [x] Creation UtilisateurService
    - [x] fonction qui charge l'utilisateur
  - [x] Creation du controller
    - [x] fonction qui charge les informations a chaque visite
      - [x] get l'email depuis la session
      - [x] charge l'utilisateur
      - [x] envoyer l'user vers la page home.jsp
  - [x] creation de la page home

- [x] Patients
  - [x] helper
    - [x] validation de formulaire
    - [x] remplir objet depuis dto
  - [x] Liste
    - [x] creation listePatient.jsp
    - [x] creation du service
    - [x] fonction getAllPatients
    - [x] creation controller
    - [x] fonction listerPatient
    - [x] boucler dans la page la liste
    - [x] ajouter un bouton ajouter, supprimer et modifier sous la colonne action
  - [x] CRUD
    - [x] creation de chaque fonction
      - [x] Create
        - [x] creation du dto pour
        - [x] creation de la page
        - [x] insert dans la base
      - [x] Update
        - [x] utiliser le dto de create
        - [x] update dans la base
      - [x] Delete
        - [x] Simple delete pour l'instant
      - [x] Read
        - [x] details dans la table patient