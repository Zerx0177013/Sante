# Tester les QR codes sur le PC ou sur un téléphone

Ce guide décrit les réglages réseau utilisés par le projet Santé. Il distingue :

1. le test sur le PC uniquement ;
2. le test avec un téléphone connecté au même Wi-Fi que le PC.

Les adresses `localhost` et `127.0.0.1` désignent toujours l'appareil qui fait la
requête. Sur le téléphone, `localhost` désigne donc le téléphone, pas le PC.

## Adresses utilisées par le projet

| Service | Adresse locale sur le PC |
|---|---|
| Frontend Vite | `http://localhost:8100` |
| API Java/Tomcat | `http://localhost:8080/sante/api/...` |
| CDN Apache | `http://cdn.sante/...` |

Le frontend Vite a déjà `host: true` et un proxy `/sante` vers Tomcat dans
`front/sante/vite.config.js`. Ainsi, le téléphone peut charger le frontend sur
le port `8100`, puis le frontend fait passer les appels API par Vite et Tomcat.

## Configuration commune du frontend

Dans `front/sante/.env` (créer le fichier s'il n'existe pas), utiliser :

```env
VITE_API_URL=/sante/api
VITE_USE_MOCK=false
```

Avec cette base, les chemins dans `front/sante/src/services/api.ts` doivent être
relatifs à `/sante/api`. Garder `getPatients()` comme il est et retirer le
préfixe `/api` dans les trois autres appels :

```ts
// getPatient
requete<Patient | null>("/patient?id=" + id)

// getConsultationsPatient
requete("/patient/consultations?id=" + idPatient)

// getConsultation
requete<ConsultationDetail | null>("/consultation?id=" + id)
```

Sinon, ces trois appels formeront une URL contenant `/api/api/...`.

Après tout changement de `.env`, arrêter puis relancer Vite :

```bash
cd front/sante
npm run dev
```

## Cas 1 : tester seulement sur le PC

1. Dans `standalone/qrcommun/qrcommun.go`, régler l'hôte du QR sur `localhost`
   et garder le port frontend `8100`. Le QR doit ouvrir la fiche Vue, avec le
   chemin `/patients/{id}` :

   ```go
   const IP_LOCALHOST = "localhost"
   const PORT_FRONT = "8100"
   const URL_PATIENT = "http://" + IP_LOCALHOST + ":" + PORT_FRONT + "/patients/"
   ```

2. Dans `app/src/main/resources/application.properties`, le PC peut garder son
   URL CDN locale actuelle :

   ```properties
   cdn.qrcode-url=http://cdn.sante/patient/{id}/qrcode/{id}-qrcode.jpeg
   ```

   Le fichier `/etc/hosts` du PC doit résoudre `cdn.sante` localement. La
   configuration actuelle contient `127.0.0.1 cdn.sante`.

3. Démarrer Tomcat, Apache et Vite. Ouvrir `http://localhost:8100/patients/2`
   sur le PC.

## Cas 2 : tester avec un téléphone sur le même Wi-Fi

### Trouver l'adresse du PC

Sur le PC, exécuter :

```bash
hostname -I
```

Prendre l'adresse IPv4 de l'interface Wi-Fi, par exemple `192.168.0.131`.
Ne pas utiliser l'adresse de diffusion du réseau, souvent celle qui finit par
`.255`. Le téléphone et le PC doivent être sur le même réseau Wi-Fi.

### Configurer l'image CDN Apache

Dans `app/src/main/resources/application.properties`, remplacer `cdn.sante` par
l'adresse du PC :

```properties
cdn.qrcode-url=http://192.168.0.131/patient/{id}/qrcode/{id}-qrcode.jpeg
```

Remplacer l'exemple par l'IP réelle du PC. Apache choisit ses VirtualHosts selon
le nom d'hôte HTTP. Dans `/etc/apache2/sites-available/cdn.sante.conf`, ajouter
l'IP actuelle du PC comme `ServerAlias` dans le bloc `<VirtualHost *:80>` :

```apache
ServerName cdn.sante
ServerAlias 192.168.0.131
```

Puis vérifier et recharger Apache :

```bash
sudo apache2ctl configtest
sudo systemctl reload apache2
```

Le fichier image doit exister sous :

```text
/var/www/sante-cdn/patient/2/qrcode/2-qrcode.jpeg
```

Tester depuis le téléphone en ouvrant :

```text
http://192.168.0.131/patient/2/qrcode/2-qrcode.jpeg
```

Si Apache renvoie `404`, vérifier l'IP utilisée comme `ServerAlias`, le chemin
du fichier et le VirtualHost sélectionné. Une IP différente après changement
de Wi-Fi demande une nouvelle valeur `ServerAlias` et un rechargement d'Apache.

### Configurer l'adresse écrite dans le QR

Dans `standalone/qrcommun/qrcommun.go`, utiliser l'IP du PC, le port Vite `8100`
et le chemin Vue au pluriel `/patients/` :

```go
const IP_LOCALHOST = "192.168.0.131"
const PORT_FRONT = "8100"
const URL_PATIENT = "http://" + IP_LOCALHOST + ":" + PORT_FRONT + "/patients/"
```

Le téléphone doit pouvoir ouvrir cette adresse. Vérifier d'abord dans son
navigateur :

```text
http://192.168.0.131:8100/patients/2
```

Le PC doit avoir Vite démarré, et son pare-feu doit autoriser les connexions
entrantes au port `8100`. Pour l'image CDN, Apache doit accepter les connexions
entrantes au port `80`.

### Régénérer les QR codes

Le contenu d'un QR est enregistré dans l'image générée par Go. Changer
`IP_LOCALHOST` ne modifie pas les images existantes. Le synchroniseur ignore
généralement les QR déjà présents : il faut donc utiliser une option de
régénération, ou supprimer les images existantes avant de relancer la
génération.

Redémarrer aussi l'application Java après la modification de
`application.properties`, et redémarrer Vite après toute modification de `.env`.

## À chaque changement de réseau

Sur un autre Wi-Fi, l'IP locale du PC peut changer. Refaire les étapes suivantes
avec sa nouvelle adresse :

1. mettre à jour `IP_LOCALHOST` dans `standalone/qrcommun/qrcommun.go` ;
2. mettre à jour `cdn.qrcode-url` dans `application.properties` ;
3. mettre à jour `ServerAlias` dans la configuration Apache ;
4. recharger Apache et redémarrer l'application Java ;
5. régénérer les QR codes déjà créés.

Une réservation DHCP dans le routeur peut conserver la même IP sur un Wi-Fi
donné. Elle ne conservera pas cette IP sur tous les réseaux. Pour utiliser les
mêmes QR sur des réseaux différents, il faut une adresse stable accessible des
deux appareils, par exemple un nom VPN (Tailscale) ou un domaine public.
