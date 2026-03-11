#!/bin/bash

# je recupere le dossier source donne en argument
SOURCE="$1"

# je recupere le nom de la machine
HOSTNAME=$(hostname)

# je calcule la date du jour
TODAY_DATE=$(date +%Y%m%d)

# je calcule la date d hier
YESTERDAY_DATE=$(date -d 'yesterday' +%Y%m%d)

# je prepare le dossier de sauvegarde du jour
TODAY_BACKUP="/backup/${HOSTNAME}-daily-${TODAY_DATE}"

# je prepare le dossier de sauvegarde d hier
PREV_BACKUP="/backup/${HOSTNAME}-daily-${YESTERDAY_DATE}"

# je prepare le fichier de log
LOG_FILE="/var/log/smart_backup.log"

# petite fonction pour ecrire dans le log avec date et niveau
log_message() {
    LEVEL="$1"
    MESSAGE="$2"
    echo "$(date '+%Y-%m-%d %H:%M:%S') [$LEVEL] $MESSAGE" >> "$LOG_FILE"
}

# je verifie quil y a bien un argument
if [ "$#" -ne 1 ]; then
    log_message "ERROR" "nombre d arguments invalide"
    echo "Usage: $0 <source_directory>"
    exit 1
fi

# je verifie que le dossier source existe bien
if [ ! -d "$SOURCE" ]; then
    log_message "ERROR" "le dossier source $SOURCE n existe pas"
    echo "Erreur le dossier source n existe pas"
    exit 1
fi

# je cree le dossier backup parent sil nexiste pas
mkdir -p /backup
if [ $? -ne 0 ]; then
    log_message "ERROR" "impossible de creer le dossier /backup"
    exit 1
fi

# je note dans le log que la sauvegarde commence
log_message "INFO" "debut de sauvegarde de $SOURCE vers $TODAY_BACKUP"

# si la sauvegarde d hier existe je fais une sauvegarde incrementale avec lien hard
if [ -d "$PREV_BACKUP" ]; then
    rsync -a --link-dest="$PREV_BACKUP" "$SOURCE/" "$TODAY_BACKUP/" >> "$LOG_FILE" 2>&1
else
    rsync -a "$SOURCE/" "$TODAY_BACKUP/" >> "$LOG_FILE" 2>&1
fi

# je verifie si rsync sest bien passe
if [ $? -ne 0 ]; then
    log_message "ERROR" "echec de la sauvegarde rsync"
    exit 1
fi

# je note dans le log que la sauvegarde est terminee
log_message "INFO" "sauvegarde terminee avec succes"

# je garde seulement les 7 sauvegardes les plus recentes
OLD_BACKUPS=$(ls -1dt /backup/${HOSTNAME}-daily-* 2>/dev/null | tail -n +8)

# si il y a des anciennes sauvegardes je les supprime
if [ -n "$OLD_BACKUPS" ]; then
    echo "$OLD_BACKUPS" | while read BACKUP_DIR
    do
        rm -rf "$BACKUP_DIR"
        if [ $? -eq 0 ]; then
            log_message "INFO" "ancienne sauvegarde supprimee $BACKUP_DIR :)"
        else
            log_message "ERROR" "impossible de supp le dossier de backup $BACKUP_DIR :("
            exit 1
        fi
    done
fi

# je termine proprement avec succes
exit 0
