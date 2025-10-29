package main

import (
	"fmt"
	"log"
	"net/http"
)

// The port this service listens on (must match Dockerfile and Terraform config)
const port = "8082" 

func handler(w http.ResponseWriter, r *http.Request) {
	// The response identifies the service and its language
	fmt.Fprintf(w, "<h1>Greeting from App 2! - PORT %s (Go Microservice)</h1>", port)
}

func main() {
	http.HandleFunc("/", handler)
	log.Printf("Starting server on port %s...", port)
	
	// Start the web server
	log.Fatal(http.ListenAndServe(":"+port, nil))
}