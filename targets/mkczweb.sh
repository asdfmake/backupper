#!/usr/bin/env bash
set -euo pipefail

echo "$AJVN_SERVER_CONNECTION_STRING Backing up mkczweb database on remote server..."

echo "Home file structure:"
ssh -i "$AJVN_SSH_KEY_PATH" "$AJVN_SERVER_CONNECTION_STRING" "ls"

echo "Copying file from remote server..."

if scp -i "$AJVN_SSH_KEY_PATH" "$AJVN_SERVER_CONNECTION_STRING:test.txt" "$BACKUPS_LOCATION"; then
  echo "Everything successfully copied over"
else
  echo "Copy failed"
  exit 1
fi