package main

// Programme de rattrapage : regenere les QR codes manquants a partir de l'API
// et supprime ceux des patients qui n'existent plus.

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"time"

	"qrcommun"
)

const API_URL = "http://localhost:8080/sante/api/patients"

type Patient struct {
	ID int `json:"id"`
}

func genererQrCodes(patients []Patient) error {
	for _, p := range patients {
		if qrcommun.Existe(p.ID) {
			continue
		}
		err := qrcommun.GenererQrCode(p.ID)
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

	var racine string = filepath.Join(qrcommun.REPERTOIRE_CDN, "patient")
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

func process() {
	for {
		fmt.Print("Choisissez une option :\n" +
			"1. Synchroniser les QR codes\n" +
			"2. Supprimer TOUS les QR codes\n" +
			"3. Quitter\n")
		var choix int
		fmt.Scanln(&choix)
		switch choix {
		case 1:
			err := synchroniser()
			if err != nil {
				log.Fatal(err)
			}
			log.Print("synchronisation terminee")
		case 2:
			var racine string = filepath.Join(qrcommun.REPERTOIRE_CDN, "patient")
			err := os.RemoveAll(racine)
			if err != nil {
				log.Fatal(err)
			}
			log.Print("tous les QR codes ont été supprimés")
		case 3:
			log.Print("au revoir !")
			return
		default:
			fmt.Println("Option invalide. Veuillez réessayer.")
		}
	}
}

func main() {
	process()
}
