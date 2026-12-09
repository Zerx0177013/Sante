package main

import (
	"fmt"
	amqp "github.com/rabbitmq/amqp091-go"
	"github.com/skip2/go-qrcode"
	"image"
	"image/jpeg"
	"log"
	"os"
	"os/signal"
	"path/filepath"
	"strconv"
	"syscall"
)

const RABBITMQ_URL = "amqp://rabbitmq:rabbitmq@localhost:5672/"
const NOM_FILE = "patients"
const REPERTOIRE_CDN = "/var/www/sante-cdn"
const URL_PATIENT = "http://localhost:7777/patient/"
const QR_SIZE int = 300
const QR_QUALITY int = 95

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
	genererQrCodes1(id)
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
func sauvegarderQrCode(contenu string, dossierPath string, fichierPath string) error {
	var qr *qrcode.QRCode
	var err error
	qr, err = qrcode.New(contenu, qrcode.Medium)
	if err != nil {
		return fmt.Errorf("création du QR code : %w", err)
	}
	var img image.Image = qr.Image(QR_SIZE)
	err = os.MkdirAll(dossierPath, 0o755)
	if err != nil {
		return fmt.Errorf("création des repertoires : %w", err)
	}
	var f *os.File
	f, err = os.Create(fichierPath)
	if err != nil {
		return fmt.Errorf("création de l'image : %w", err)
	}
	defer f.Close()
	err = jpeg.Encode(f, img, &jpeg.Options{Quality: QR_QUALITY})
	if err != nil {
		return fmt.Errorf("encodage JPEG : %w", err)
	}
	log.Printf("QR code sauvegardé : %s", fichierPath)
	return nil
}

func genererQrCodes1(id int) error {
	var err error

	var dossier string = filepath.Join(REPERTOIRE_CDN, "patient", strconv.Itoa(id), "qrcode")
	var fichier string = filepath.Join(dossier, strconv.Itoa(id)+"-qrcode.jpeg")

	var url string = URL_PATIENT + strconv.Itoa(id)
	err = sauvegarderQrCode(url, dossier, fichier)
	if err != nil {
		return fmt.Errorf("%w", err)
	}

	return nil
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
