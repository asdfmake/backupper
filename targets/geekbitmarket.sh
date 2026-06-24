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
  
  # Dump Database
  docker exec $DB_CONTAINER pg_dump -U postgres -d $DB_NAME | gzip > /tmp/db_dump.sql.gz
  
  # Archive Volumes (includes images, snippets, etc.)
  cd $APP_DIR
  tar -czf /tmp/volumes.tar.gz ./volumes
"

# 2. Transfer Files
scp -i "$SSH_KEY" "$REMOTE:/tmp/db_dump.sql.gz" "$LOCAL_BACKUP_DIR/"
scp -i "$SSH_KEY" "$REMOTE:/tmp/volumes.tar.gz" "$LOCAL_BACKUP_DIR/"
scp -i "$SSH_KEY" "$REMOTE:$APP_DIR/.env" "$LOCAL_BACKUP_DIR/"
scp -i "$SSH_KEY" "$REMOTE:$APP_DIR/docker-compose*.yml" "$LOCAL_BACKUP_DIR/"

# 3. Remote Cleanup
ssh -i "$SSH_KEY" "$REMOTE" "rm -f /tmp/db_dump.sql.gz /tmp/volumes.tar.gz"

echo "Backup complete: $LOCAL_BACKUP_DIR"