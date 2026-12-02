package main

import (
	"encoding/json"
	"fmt"
	"github.com/skip2/go-qrcode"
	"image"
	"image/jpeg"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"time"
)

const API_URL = "http://localhost:8080/sante/api/patients"
const REPERTOIRE_CDN = "/var/www/sante-cdn"
const URL_PATIENT = "http://localhost:7777/patient/"
const QR_SIZE int = 300
const QR_QUALITY int = 95
const INTERVALLE = 5 * time.Second

type Patient struct {
	ID  int    `json:"id"`
	Nom string `json:"nom"`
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

func genererQrCodes(patients []Patient) error {
	var err error
	for _, p := range patients {

		var dossier string = filepath.Join(REPERTOIRE_CDN, "patient", strconv.Itoa(p.ID), "qrcode")
		var fichier string = filepath.Join(dossier, strconv.Itoa(p.ID)+"-qrcode.jpeg")
		_, err = os.Stat(fichier)
		if err == nil {
			continue
		}
		var url string = URL_PATIENT + strconv.Itoa(p.ID)
		err = sauvegarderQrCode(url, dossier, fichier)
		if err != nil {
			return fmt.Errorf("%w", err)
		}
	}
	return nil
}

func supprimerQrCodesOrphelins(patients []Patient) error {
	if len(patients) == 0 {
		log.Println("L'API a renvoyé une liste vide : aucune suppression effectuée.")
		return nil
	}

	var existants map[int]bool = make(map[int]bool)
	for _, p := range patients {
		existants[p.ID] = true
	}

	var racine string = filepath.Join(REPERTOIRE_CDN, "patient")
	var entrees []os.DirEntry
	var err error
	entrees, err = os.ReadDir(racine)
	if err != nil {
		if os.IsNotExist(err) {
			return nil
		}
		return fmt.Errorf("lecture de %s : %w", racine, err)
	}

	for _, e := range entrees {
		if !e.IsDir() {
			continue
		}
		var id int
		id, err = strconv.Atoi(e.Name())
		if err != nil {
			// on ne touche pas à ce qui n'est pas un id de patient
			continue
		}
		if existants[id] {
			continue
		}
		var dossier string = filepath.Join(racine, e.Name())
		err = os.RemoveAll(dossier)
		if err != nil {
			return fmt.Errorf("suppression de %s : %w", dossier, err)
		}
		log.Printf("QR code supprimé (patient %d) : %s", id, dossier)
	}
	return nil
}

func synchroniser() error {
	var patients []Patient
	var err error
	// Si l'API échoue, on sort avant toute suppression
	patients, err = recupererPatient(API_URL)
	if err != nil {
		return fmt.Errorf("%w", err)
	}
	err = genererQrCodes(patients)
	if err != nil {
		return fmt.Errorf("%w", err)
	}
	err = supprimerQrCodesOrphelins(patients)
	if err != nil {
		return fmt.Errorf("%w", err)
	}
	return nil
}

func recupererPatient(url string) ([]Patient, error) {
	var client *http.Client = &http.Client{Timeout: 10 * time.Second}

	var response *http.Response
	var err error
	response, err = client.Get(url)
	if err != nil {
		return nil, fmt.Errorf("appel de l'API : %w", err)
	}
	defer response.Body.Close()

	if response.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("l'API a répondu %d", response.StatusCode)
	}

	var patients []Patient
	err = json.NewDecoder(response.Body).Decode(&patients)
	if err != nil {
		return nil, fmt.Errorf("lecture du JSON : %w", err)

	}
	return patients, nil

}

func main() {
	var ticker *time.Ticker = time.NewTicker(INTERVALLE)
	defer ticker.Stop()
	for {
		err := synchroniser()
		if err != nil {
			log.Printf("Erreur : %v", err)
		}
		log.Println("Prochaine synchronisation dans 5 secondes.")
		<-ticker.C
	}
}
