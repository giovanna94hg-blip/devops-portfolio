package main

import (
	"fmt"
	"log"
	"net/http"
)

func main() {
	mux := http.NewServeMux()
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "text/html; charset=utf-8")
		fmt.Fprint(w, "<!DOCTYPE html><html><head><title>Multi-stage</title></head><body><h1>Hola desde un binario Go en scratch</h1><p>Imagen final minima: solo el binario compilado.</p></body></html>")
	})
	mux.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		fmt.Fprint(w, "ok")
	})
	log.Println("escuchando en :8080")
	log.Fatal(http.ListenAndServe(":8080", mux))
}
