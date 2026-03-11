#!/bin/bash

# je verifie quil y a bien un argument obligatoire
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <host>"
    exit 1
fi

# je garde largument dans une variable
CUSTOM_HOST="$1"

# je prepare la liste des hotes a tester
HOSTS=("8.8.8.8" "google.com" "$CUSTOM_HOST")

# je prepare un indicateur derreur
ERROR_FOUND=0

# j affiche lentete du tableau
printf "%-18s | %-16s | %-8s | %-14s\n" "Hote" "Ping moyen ms" "DNS OK ?" "Paquets perdus"
printf "%-18s-|-%-16s-|-%-8s-|-%-14s\n" "------------------" "----------------" "--------" "--------------"

# je boucle sur chaque hote
for HOST in "${HOSTS[@]}"; do

    # je teste la resolution dns
    DNS_RESULT=$(dig +short "$HOST" 2>/dev/null | head -n 1)
    if [ -n "$DNS_RESULT" ]; then
        DNS_OK="Oui"
    else
        DNS_OK="Non"
    fi

    # je teste le ping avec resume
    PING_OUTPUT=$(ping -c 5 -q "$HOST" 2>/dev/null)

    if [ $? -eq 0 ]; then
        # je recupere le taux de perte
        PACKET_LOSS=$(echo "$PING_OUTPUT" | grep "packet loss" | awk -F',' '{print $3}' | awk '{print $1}')

        # je recupere le ping moyen
        AVG_PING=$(echo "$PING_OUTPUT" | grep "min/avg/max" | awk -F'=' '{print $2}' | awk -F'/' '{print $2}')

    else
        AVG_PING="Echec"
        PACKET_LOSS="100%"
        ERROR_FOUND=1
    fi

    # si la resolution dns echoue pour un nom de domaine je note aussi une erreur
    if [ "$DNS_OK" = "Non" ]; then
        ERROR_FOUND=1
    fi

    # j affiche une ligne du tableau
    printf "%-18s | %-16s | %-8s | %-14s\n" "$HOST" "$AVG_PING" "$DNS_OK" "$PACKET_LOSS"
done

# je sors avec 1 si au moins un test echoue
if [ "$ERROR_FOUND" -eq 1 ]; then
    exit 1
else
    exit 0
fi
