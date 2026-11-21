Table patient : simple
Table utilisateur : la ou il y a des medecins et patients
Table role : medecin, patient

Dans la table utilisateur on va mettre informations comme mail, nom, password (hashed), etc

Flow:
    Medecin:
        Login -> Page info -> crud patient (Nom, Mail, password)
    Patient:
        Login -> Page information personnel (just mail et nom);
    
