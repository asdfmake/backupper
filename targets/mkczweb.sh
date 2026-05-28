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

BACKUP_NAME="mkczweb_db.sql"
IMAGES_BACKUP_NAME="mkczweb_images.tar.gz"
REMOTE_BACKUP="/tmp/${BACKUP_NAME}.gz"
LOCAL_GZ="${LOCAL_BACKUP_DIR}/${BACKUP_NAME}.gz"
LOCAL_SQL="${LOCAL_BACKUP_DIR}/${BACKUP_NAME}"
LOCAL_IMAGES_DIR="${LOCAL_BACKUP_DIR}/images"

echo "Backing up mkczweb database on remote server: $REMOTE"

mkdir -p "$LOCAL_BACKUP_DIR"

echo "Creating compressed database dump on remote server..."

ssh -i "$SSH_KEY" "$REMOTE" "
  set -euo pipefail

  docker exec -t $CONTAINER_NAME pg_dump -U $DB_USER -d $DB_NAME | gzip > $REMOTE_BACKUP

  ls -lh $REMOTE_BACKUP
"

echo "Zipping images on remote server..."

ssh -i "$SSH_KEY" "$REMOTE" "
  set -euo pipefail

  cd "$APP_DIR/public/uploads"
  tar -czf /tmp/${IMAGES_BACKUP_NAME} ./

  ls -lh /tmp/${IMAGES_BACKUP_NAME}
"

echo "Copying images backup from remote server to local machine..."

mkdir -p "$LOCAL_IMAGES_DIR"

scp -i "$SSH_KEY" "$REMOTE:/tmp/${IMAGES_BACKUP_NAME}" "$LOCAL_IMAGES_DIR/"

echo "Extracting images backup locally..."

tar -xzf "$LOCAL_IMAGES_DIR/${IMAGES_BACKUP_NAME}" -C "$LOCAL_IMAGES_DIR"

echo "Removing the zipped images backup from remote..."

ssh -i "$SSH_KEY" "$REMOTE" "
  rm -f /tmp/${IMAGES_BACKUP_NAME}
"

echo "Copying backup from remote server to local machine..."

scp -i "$SSH_KEY" "$REMOTE:$REMOTE_BACKUP" "$LOCAL_GZ"

echo "Backup copied to:"
echo "$LOCAL_GZ"

echo "Unzipping backup locally..."

gunzip "$LOCAL_GZ"

echo "Unzipped SQL backup:"
echo "$LOCAL_SQL"

echo "Deleting temporary remote backup..."

ssh -i "$SSH_KEY" "$REMOTE" "
  rm -f $REMOTE_BACKUP
"

echo "Everything successfully backed up."