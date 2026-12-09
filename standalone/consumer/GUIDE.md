# Guide : modifier le consumer

Ce guide complète [`../qrgen/GUIDE-GO.md`](../qrgen/GUIDE-GO.md), qui couvre les bases du Go
(variables, erreurs, `defer`, channels, `select`, JSON, commandes `go`…).
Ici, il n'y a que ce qui est propre au consumer et à RabbitMQ.

---

## 1. Tester une modification

1. `go vet .` puis `go run .` depuis `standalone/consumer/`.
2. Envoyer un message sans passer par le Java : http://localhost:15672 → **Queues** → `patients`
   → **Publish message** → écrire le contenu (ex. `42`) → **Publish message**.
3. Regarder le terminal du consumer.

Dans le même onglet, **Get messages** montre ce qui reste dans la file
(utile pour vérifier qu'un message a bien été retiré, ou remis).

Doc de la bibliothèque RabbitMQ :

```bash
go doc github.com/rabbitmq/amqp091-go Channel.Consume
go doc github.com/rabbitmq/amqp091-go Delivery
```

ou https://pkg.go.dev/github.com/rabbitmq/amqp091-go.

---

## 2. La carte du fichier

```
main()
 ├─ connecter(RABBITMQ_URL)        → connexion + channel AMQP
 ├─ ecouterFile(ch, NOM_FILE)      → déclare la file, renvoie le channel Go des messages
 └─ consommer(messages, stop)      → boucle infinie
       ├─ un message arrive → traiterMessage(msg)
       └─ Ctrl+C           → return
```

| Tu veux changer…                      | Tu modifies… |
|---------------------------------------|---|
| ce qu'on fait d'un message            | `traiterMessage` (la plupart du temps) |
| l'adresse du serveur, le nom de file  | les constantes en haut du fichier |
| les paramètres de la file             | `ecouterFile` |
| ce qui se passe à l'arrêt             | `consommer` (le `case <-stop`) |

Attention au mot « channel », qui désigne deux choses différentes ici :
- `*amqp.Channel` (`ch`) : un canal **AMQP**, la session ouverte avec le serveur RabbitMQ ;
- `<-chan amqp.Delivery` (`messages`) : un channel **Go**, le tuyau où arrivent les messages.

---

## 3. Le Go utilisé ici qui n'est pas dans GUIDE-GO.md

### Le sens d'un channel dans un type

| Type | On peut… |
|---|---|
| `chan T` | lire et écrire |
| `<-chan T` | seulement lire (`v := <-c`) |
| `chan<- T` | seulement écrire (`c <- v`) |

`ch.Consume` renvoie un `<-chan amqp.Delivery` : la bibliothèque écrit dedans, toi tu ne peux que lire.
Un `chan T` se convertit automatiquement en `<-chan T` quand on le renvoie ou le passe en paramètre
(c'est ce que fait `signalArret`).

### Réagir à Ctrl+C : `os/signal`

```go
stop := make(chan os.Signal, 1)
signal.Notify(stop, os.Interrupt, syscall.SIGTERM)
```

Go dépose un signal dans `stop` sur Ctrl+C (`os.Interrupt`) ou `kill` (`SIGTERM`),
au lieu de tuer le programme. Le channel doit avoir une place (`, 1`) :
Go n'attend pas qu'on le lise et perdrait le signal sinon.

### `log.Fatal` et `defer`

`log.Fatal(err)` affiche l'erreur puis appelle `os.Exit(1)` : le programme s'arrête **tout de suite**
et les `defer` ne sont **pas** exécutés. C'est pour ça que seul `main` l'appelle,
et que les autres fonctions renvoient leurs erreurs.

---

## 4. Recettes

### a) Lire l'id du patient comme un nombre

Le Java envoie l'id en texte (`"42"`) :

```go
func traiterMessage(msg amqp.Delivery) {
	id, err := strconv.Atoi(string(msg.Body))
	if err != nil {
		log.Printf("message invalide %q : %v", msg.Body, err)
		msg.Ack(false) // on le retire de la file, il ne sera jamais valide
		return
	}
	log.Printf("nouveau patient : %d", id)
	msg.Ack(false)
}
```

### b) Confirmer ou refuser un message (`Ack` / `Nack`)

Le consumer s'abonne avec `autoAck = false` : c'est à lui de dire à RabbitMQ ce qu'il a fait du message.

| Appel | Effet |
|---|---|
| `msg.Ack(false)` | traité : le message est supprimé de la file |
| `msg.Nack(false, true)` | échec : le message est **remis** dans la file et sera relivré |
| `msg.Nack(false, false)` | échec : le message est **jeté** |

Le premier `false` (`multiple`) veut dire « seulement ce message », pas tous ceux reçus avant.

Dès que le traitement peut échouer, fais renvoyer une `error` à `traiterMessage`
et décide dans `consommer` :

```go
case msg, ok := <-messages:
	if !ok {
		return fmt.Errorf("connexion a RabbitMQ perdue")
	}
	err := traiterMessage(msg)
	if err != nil {
		log.Printf("erreur : %v", err)
		msg.Nack(false, false)
	} else {
		msg.Ack(false)
	}
```

(et enlever le `msg.Ack(false)` de `traiterMessage`).

⚠️ `Nack(false, true)` sur un message qui échoue toujours (id invalide) crée une boucle infinie :
il revient, échoue, revient… Ne remets dans la file que ce qui peut réussir plus tard
(par exemple : l'API était temporairement injoignable).

Si tu n'appelles ni `Ack` ni `Nack`, le message reste « en cours » (colonne *Unacked* de l'interface web)
et ne sera relivré qu'à la fermeture de la connexion du consumer.

### c) Recevoir du JSON au lieu d'un simple id

Si le Java envoie un jour `{"id":42,"nom":"Dupont"}`, même méthode que `Patient` dans qrgen,
mais avec `json.Unmarshal` puisque le message est déjà en mémoire (`[]byte`), pas un flux HTTP :

```go
var p Patient
err := json.Unmarshal(msg.Body, &p)
```

Côté Java, il faudra alors envoyer une `String` JSON : `send` n'envoie pas les objets en JSON tout seul.

### d) Réutiliser du code de qrgen

`qrgen` et `consumer` sont deux modules séparés (chacun son `go.mod`) :
on ne peut pas importer `qrgen` (c'est un `package main`).
Copie la fonction dont tu as besoin (par ex. `sauvegarderQrCode`) avec ses imports,
puis `go get github.com/skip2/go-qrcode` dans `consumer/`.

### e) Sortir l'URL du code

```go
func urlRabbitMQ() string {
	url := os.Getenv("RABBITMQ_URL")
	if url == "" {
		return "amqp://rabbitmq:rabbitmq@localhost:5672/"
	}
	return url
}
```

`os.Getenv` renvoie `""` si la variable n'existe pas. Au lancement :

```bash
RABBITMQ_URL=amqp://user:mdp@serveur:5672/ go run .
```

### f) Traiter un seul message à la fois

Par défaut, RabbitMQ envoie d'avance au consumer autant de messages qu'il peut.
Pour qu'il attende le `Ack` avant d'envoyer le suivant, dans `ecouterFile`, avant `Consume` :

```go
err = ch.Qos(1, 0, false) // au plus 1 message non confirmé
if err != nil {
	return nil, fmt.Errorf("configuration du prefetch : %w", err)
}
```

Utile si on lance plusieurs consumers : les messages se répartissent entre eux
au lieu d'aller tous au premier.

---

## 5. Ce qu'il ne faut pas changer sans réfléchir

- **`NOM_FILE`** doit être identique au nom passé à `messageHandler.send(...)` côté Java.
- **Les paramètres de `QueueDeclare`** (`true, false, false, false` = durable, pas auto-delete,
  pas exclusive, noWait) doivent correspondre à `new Queue(queue, true)` côté Java.
  Sinon RabbitMQ refuse avec `PRECONDITION_FAILED`. Si tu changes l'un, change l'autre,
  et supprime la file existante dans l'interface web (**Queues** → `patients` → **Delete**).
- **Les identifiants** dans `RABBITMQ_URL` doivent exister sur le serveur
  et être les mêmes que `rabbitmq.username` / `rabbitmq.password` côté Java.

---

## 6. Exercices

1. Afficher aussi `msg.DeliveryTag` et `msg.Redelivered` dans le log.
   Faire un `Nack(false, true)` une fois pour voir `Redelivered` passer à `true`.
2. Convertir le message en `int` (recette **4a**), tester en publiant `abc` depuis l'interface web.
3. Faire renvoyer une `error` à `traiterMessage`, avec `Ack` / `Nack` dans `consommer` (recette **4b**).
4. Compter les messages reçus et afficher le total à l'arrêt (Ctrl+C).
5. Lire l'URL depuis une variable d'environnement (recette **4e**).
6. Lancer deux consumers dans deux terminaux, avec puis sans `Qos(1, 0, false)` (recette **4f**),
   publier plusieurs messages et observer la répartition.
7. Pour chaque id reçu, générer le QR code du patient avec `sauvegarderQrCode` de qrgen (recette **4d**).
