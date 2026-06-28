#!/usr/bin/env bash
set -euo pipefail
 
# Setting up local variables used for the backup
TIMESTAMP="$(date +%d-%m-%Y_%H-%M-%S)"
LOCAL_BACKUP_DIR="$BACKUPS_LOCATION/geekbitmarket/$TIMESTAMP" #place docker files here
LOCAL_IMAGES_DIR="${LOCAL_BACKUP_DIR}/images" #place images here

# Setting up remote variables used for the backup
REMOTE=${AKILA_SERVER_CONNECTION_STRING}
SSH_KEY=$AKILA_SSH_KEY_PATH
APP_DIR="/karabanana/supabase-project"
DB_CONTAINER="supabase-db"
DB_NAME="postgres" # From .env POSTGRES_DB

mkdir -p "$LOCAL_BACKUP_DIR"

echo "Starting backup for: $REMOTE"

# 1. Remote Backup Actions
ssh -i "$SSH_KEY" "$REMOTE" "
  set -euo pipefail
  echo 'Starting remote dump...'
  
  # Dump Global Roles
  docker exec -i $DB_CONTAINER pg_dumpall -v -U postgres --globals-only | gzip > /tmp/globals.sql.gz
  echo 'Globals dumped.'
  
  # Dump Full Database
  docker exec -i $DB_CONTAINER pg_dump -v -U postgres --clean --if-exists postgres | gzip > /tmp/full_db.sql.gz
  echo 'Database dumped.'
  
  # Archive Volumes
  cd $APP_DIR
  tar --exclude='./volumes/db/data' -czf /tmp/volumes.tar.gz ./volumes
  echo 'Volumes archived.'
"

# 2. Transfer Files
scp -i "$SSH_KEY" "$REMOTE:/tmp/globals.sql.gz" "$LOCAL_BACKUP_DIR/"
scp -i "$SSH_KEY" "$REMOTE:/tmp/full_db.sql.gz" "$LOCAL_BACKUP_DIR/"
scp -i "$SSH_KEY" "$REMOTE:/tmp/volumes.tar.gz" "$LOCAL_BACKUP_DIR/"
scp -i "$SSH_KEY" "$REMOTE:$APP_DIR/.env" "$LOCAL_BACKUP_DIR/"
scp -i "$SSH_KEY" "$REMOTE:$APP_DIR/docker-compose*.yml" "$LOCAL_BACKUP_DIR/"

echo "Extracting backups locally..."

# 3. Unzip the SQL dumps inline
gunzip -f "$LOCAL_BACKUP_DIR/globals.sql.gz"
gunzip -f "$LOCAL_BACKUP_DIR/full_db.sql.gz"

# 4. Extract the volumes folder and clean up the archive file
tar -xzf "$LOCAL_BACKUP_DIR/volumes.tar.gz" -C "$LOCAL_BACKUP_DIR/"
rm "$LOCAL_BACKUP_DIR/volumes.tar.gz"

# 3. Remote Cleanup
ssh -i "$SSH_KEY" "$REMOTE" "rm -f /tmp/globals.sql.gz /tmp/full_db.sql.gz /tmp/volumes.tar.gz"

echo "Backup complete: $LOCAL_BACKUP_DIR"