package main

import (
	"fmt"
	"log"
	"os"
	"os/signal"
	"strconv"
	"syscall"

	amqp "github.com/rabbitmq/amqp091-go"

	"qrcommun"
)

const RABBITMQ_URL = "amqp://rabbitmq:rabbitmq@localhost:5672/"
const NOM_FILE = "patients"

func connecter(url string) (*amqp.Connection, *amqp.Channel, error) {
	conn, err := amqp.Dial(url)
	if err != nil {
		return nil, nil, fmt.Errorf("connexion a RabbitMQ : %w", err)
	}
	ch, err := conn.Channel()
	if err != nil {
		conn.Close()
		return nil, nil, fmt.Errorf("ouverture du channel : %w", err)
	}
	return conn, ch, nil
}

func ecouterFile(ch *amqp.Channel, nomFile string) (<-chan amqp.Delivery, error) {
	_, err := ch.QueueDeclare(nomFile, true, false, false, false, nil)
	if err != nil {
		return nil, fmt.Errorf("declaration de la file %s : %w", nomFile, err)
	}
	messages, err := ch.Consume(nomFile, "", false, false, false, false, nil)
	if err != nil {
		return nil, fmt.Errorf("abonnement a la file %s : %w", nomFile, err)
	}
	return messages, nil
}

func traiterMessage(msg amqp.Delivery) {
	id, err := strconv.Atoi(string(msg.Body))
	if err != nil {
		log.Printf("message invalide %q : %v", msg.Body, err)
		msg.Ack(false) // on le retire de la file, il ne sera jamais valide
		return
	}
	log.Printf("nouveau patient : %d", id)
	err = qrcommun.GenererQrCode(id)
	if err != nil {
		// on ack quand meme : le remettre dans la file le ferait echouer en boucle,
		// le programme synchro regenerera les qrcodes manquants
		log.Printf("echec du qrcode du patient %d : %v", id, err)
	}
	msg.Ack(false)
}

func signalArret() <-chan os.Signal {
	stop := make(chan os.Signal, 1)
	signal.Notify(stop, os.Interrupt, syscall.SIGTERM)
	return stop
}

func consommer(messages <-chan amqp.Delivery, stop <-chan os.Signal) error {
	for {
		select {
		case msg, ok := <-messages:
			if !ok {
				return fmt.Errorf("connexion a RabbitMQ perdue")
			}
			traiterMessage(msg)
		case <-stop:
			log.Print("arret du consumer")
			return nil
		}
	}
}
func main() {
	conn, ch, err := connecter(RABBITMQ_URL)
	if err != nil {
		log.Fatal(err)
	}
	defer conn.Close()
	defer ch.Close()

	messages, err := ecouterFile(ch, NOM_FILE)
	if err != nil {
		log.Fatal(err)
	}

	log.Printf("en attente de messages sur la file %s (Ctrl+C pour quitter)", NOM_FILE)
	err = consommer(messages, signalArret())
	if err != nil {
		log.Fatal(err)
	}
}
