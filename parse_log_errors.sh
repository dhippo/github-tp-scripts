parse_log_errors() {

    # je verifie si un fichier est donne en argument
    if [ -n "$1" ]; then
        INPUT="$1"
    else
        INPUT="/dev/stdin"
    fi

    # je filtre les lignes contenant error warn fail ou critical sans tenir compte des majuscules
    ERRORS=$(grep -Ei 'ERROR|WARN|FAIL|CRITICAL' "$INPUT")

    # je compte le nombre total d erreurs
    TOTAL=$(echo "$ERRORS" | wc -l)

    echo "Nombre total d erreurs trouvees : $TOTAL"
    echo "Top 5 des messages les plus frequents"

    # je trie et affiche les 5 erreurs les plus frequentes
    echo "$ERRORS" | sort | uniq -c | sort -nr | head -5
}

