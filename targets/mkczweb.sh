#!/usr/bin/env bash
set -euo pipefail

# Setting up variables used for the backup

REMOTE="$AJVN_SERVER_CONNECTION_STRING"
SSH_KEY="$AJVN_SSH_KEY_PATH"
TIMESTAMP="$(date +%d-%m-%Y_%H-%M-%S)"
LOCAL_BACKUP_DIR="$BACKUPS_LOCATION/$TIMESTAMP"

APP_DIR="/root/mkczweb"
CONTAINER_NAME="VicaPostgres"
DB_USER="user"
DB_NAME="database"

BACKUP_NAME="mkczweb_db_${TIMESTAMP}.sql"
REMOTE_BACKUP="/tmp/${BACKUP_NAME}.gz"
LOCAL_GZ="${LOCAL_BACKUP_DIR}/${BACKUP_NAME}.gz"
LOCAL_SQL="${LOCAL_BACKUP_DIR}/${BACKUP_NAME}"

echo "Backing up mkczweb database on remote server: $REMOTE"

mkdir -p "$LOCAL_BACKUP_DIR"

echo "Creating compressed database dump on remote server..."

ssh -i "$SSH_KEY" "$REMOTE" "
  set -euo pipefail

  docker exec -t $CONTAINER_NAME pg_dump -U $DB_USER -d $DB_NAME | gzip > $REMOTE_BACKUP

  ls -lh $REMOTE_BACKUP
"

echo "Copying backup from remote server to local machine..."

scp -i "$SSH_KEY" "$REMOTE:$REMOTE_BACKUP" "$LOCAL_GZ"

echo "Backup copied to:"
echo "$LOCAL_GZ"

echo "Unzipping backup locally..."

gunzip -k "$LOCAL_GZ"

echo "Unzipped SQL backup:"
echo "$LOCAL_SQL"

echo "Deleting temporary remote backup..."

ssh -i "$SSH_KEY" "$REMOTE" "
  rm -f $REMOTE_BACKUP
"

echo "Everything successfully backed up."