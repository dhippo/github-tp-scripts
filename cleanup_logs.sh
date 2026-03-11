#!/bin/bash

# je verifie quil y a bien exactement deux arguments
if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <log_directory> <max_age_days>"
    exit 1
fi

# je recupere les deux arguments dans des variables plus lisibles
LOG_DIR="$1"
MAX_AGE="$2"

# je verifie que le premier argument est bien un dossier existant
if [ ! -d "$LOG_DIR" ]; then
    echo "Erreur le dossier n existe pas ou n est pas un dossier"
    exit 1
fi

# je verifie que le deuxieme argument est un entier positif superieur ou egal a 1
if ! [[ "$MAX_AGE" =~ ^[1-9][0-9]*$ ]]; then
    echo "Erreur le nombre de jours doit etre un entier superieur ou egal a 1"
    exit 1
fi

# je compte combien de fichiers seront supprimes
FILE_COUNT=$(find "$LOG_DIR" -type f -mtime +"$MAX_AGE" | wc -l)

# je calcule la taille totale en octets de tous les fichiers a supprimer
TOTAL_SIZE_BYTES=$(find "$LOG_DIR" -type f -mtime +"$MAX_AGE" -exec du -sb {} + 2>/dev/null | awk '{sum += $1} END {print sum+0}')

# je convertis la taille en Mo pour un affichage plus propre
TOTAL_SIZE_MB=$(awk "BEGIN {printf \"%.2f\", $TOTAL_SIZE_BYTES/1024/1024}")

# j affiche ce qui va etre supprime avant de lancer la suppression
echo "Nombre de fichiers a supprimer : $FILE_COUNT"
echo "Taille totale a liberer : $TOTAL_SIZE_MB Mo"

# je supprime uniquement les fichiers plus vieux que le nombre de jours donne
find "$LOG_DIR" -type f -mtime +"$MAX_AGE" -delete

# j affiche le recap final demande dans l exercice
echo "Nettoyage termine - $FILE_COUNT fichiers supprimes - $TOTAL_SIZE_MB Mo liberes"
