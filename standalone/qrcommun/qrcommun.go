package qrcommun

import (
	"fmt"
	"image"
	"image/jpeg"
	"log"
	"os"
	"path/filepath"
	"strconv"

	"github.com/skip2/go-qrcode"
)

const IP_LOCALHOST = "192.168.0.131"
const PORT_FRONT = "8100"
const REPERTOIRE_CDN = "/var/www/sante-cdn"
const URL_PATIENT = "http://"+IP_LOCALHOST+":"+PORT_FRONT+"/patients/"
const QR_SIZE int = 300
const QR_QUALITY int = 95

func Chemins(id int) (string, string) {
	var dossier string = filepath.Join(REPERTOIRE_CDN, "patient", strconv.Itoa(id), "qrcode")
	var fichier string = filepath.Join(dossier, strconv.Itoa(id)+"-qrcode.jpeg")
	return dossier, fichier
}

func Existe(id int) bool {
	_, fichier := Chemins(id)
	_, err := os.Stat(fichier)
	return err == nil
}

func GenererQrCode(id int) error {
	dossier, fichier := Chemins(id)
	var url string = URL_PATIENT + strconv.Itoa(id)
	return sauvegarderQrCode(url, dossier, fichier)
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
