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

- [ ] Patients
  - [ ] helper
    - [ ] validation de formulaire
    - [ ] remplir objet depuis dto
  - [ ] Liste
    - [ ] creation listePatient.jsp
    - [ ] creation du service
    - [ ] fonction getAllPatients
    - [ ] creation controller
    - [ ] fonction listerPatient
    - [ ] boucler dans la page la liste
    - [ ] ajouter un bouton ajouter, supprimer et modifier sous la colonne action
  - [ ] CRUD
    - [ ] creation de chaque fonction
      - [ ] Create
        - [ ] creation du dto pour
        - [ ] creation de la page
        - [ ] insert dans la base
      - [ ] Update
        - [ ] utiliser le dto de create
        - [ ] update dans la base
      - [ ] Delete
        - [ ] Simple delete pour l'instant
      - [ ] Read
        - [ ] details dans la table patient