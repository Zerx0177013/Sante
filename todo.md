Table patient : simple
Table utilisateur : la ou il y a des medecins et patients
Table role : medecin, patient

Dans la table utilisateur on va mettre informations comme mail, nom, password (hashed), etc

Flow:
    Medecin:
        Login -> Page info -> crud patient (Nom, Mail, password)
    Patient:
        Login -> Page information personnel (just mail et nom);
    
- [ ] module : authentification
  - [x] creation du service auth
  - [ ] creation de fonction auth()
    - [ ] check l'email 
    - [ ] check mdp
    - [ ] return true if all of them are true
  - [ ] creation AuthController()
    - [ ] appel de auth()
    - [ ] if true
      - [ ] we find via findByEmail and get the role
      - [ ] insert into session email and role
      - [ ] redirect with ModAndView
  - [ ] fonction pour redirect vers la page de login
