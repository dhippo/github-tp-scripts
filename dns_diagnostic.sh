#!/bin/bash

# je verifie quil y a bien 3 domaine passés en argument sinon ca sert a rien
if [ "$#" -ne 3 ]; then
    echo "Usage: $0 <domain1> <domain2> <domain3>"
    exit 1
fi

# je met les 3 domaines dans un tableau pour boucler dessus plus facilement
DOMAINS=("$1" "$2" "$3")

echo "===== Contenu de /etc/resolv.conf ====="
cat /etc/resolv.conf
echo

echo "===== Contenu de /etc/hosts sans les commentaire ====="
grep -vE '^[[:space:]]*#|^[[:space:]]*$' /etc/hosts
echo

echo "===== Test de nslookup et dig ====="
for DOMAIN in "${DOMAINS[@]}"; do
    echo "----- Domaine : $DOMAIN -----"

    echo "Resultat nslookup"
    nslookup "$DOMAIN" 2>&1
    echo

    echo "Resultat dig"
    dig +short "$DOMAIN" 2>&1
    echo
done

# je recup les serveur dns dans resolv conf
DNS_SERVERS=$(grep '^nameserver' /etc/resolv.conf | awk '{print $2}')

echo "===== Test de connectivité vers les DNS ====="
if [ -z "$DNS_SERVERS" ]; then
    echo "Aucun serveur DNS trouvé dans resolv.conf"
else
    for DNS in $DNS_SERVERS; do
        echo "----- Serveur DNS : $DNS -----"

        echo "Test ping"
        ping -c 2 "$DNS" 2>/dev/null
        echo

        echo "Test du port 53 en TCP"
        timeout 3 bash -c "echo > /dev/tcp/$DNS/53" 2>/dev/null
        if [ $? -eq 0 ]; then
            echo "Port 53 TCP accessible"
        else
            echo "Port 53 TCP inaccessible"
        fi
        echo
    done
fi

: '
Cause 1
Le fichier resolv conf est mauvais ou a été modifié par un truc automatique
Commande pour test
cat /etc/resolv.conf

Cause 2
Y a une ligne dans hosts qui prend le dessus et du coup le nom part pas au bon endroit
Commande pour test
grep -vE "^[[:space:]]*#|^[[:space:]]*$" /etc/hosts

Cause 3
Le serveur DNS repond pas ou alors le reseau ou firewall bloque le port 53
Commande pour test
ping -c 2 IP_DU_DNS
timeout 3 bash -c "echo > /dev/tcp/IP_DU_DNS/53"

Cause 4
Le domaine existe peut etre pas sur ce DNS la ou alors faut interroger un DNS interne special
Commande pour test
nslookup mon.domaine.interne
dig mon.domaine.interne
'
