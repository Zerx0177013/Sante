package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"time"
)

const API_URL = "http://localhost:8080/sante/api/patients"

// const REPERTOIRE_QRCODE = "../cdn/patient/id/qrcode/"

type Patient struct {
	ID int `json:"id"`
	Nom string `json:"nom"`
}

func recupererPatient(url string) ([]Patient, error) {
	var client *http.Client = &http.Client{Timeout: 10 * time.Second}

	var response *http.Response
	var err error
	response, err = client.Get(url)
	if err != nil {
		return nil, fmt.Errorf("appel de l'API : %w", err)
	}
	
	if response.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("l'API a répondu %d", response.StatusCode)
	}
	
	var patients []Patient
	err = json.NewDecoder(response.Body).Decode(&patients)
	if err != nil {
		return nil, fmt.Errorf("lecture du JSON : %w", err)
		
	}
	defer response.Body.Close()
	return patients, nil

}

func main() {
	var patients []Patient
	var err error
	patients, err = recupererPatient(API_URL)
	if err != nil {
		log.Fatal(err)
	}
	for _, p := range patients {
		fmt.Printf("patient %d : %s\n", p.ID, p.Nom)
	}
}