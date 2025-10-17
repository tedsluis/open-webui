#!/bin/bash
set -e
if [ -z "$1" ]; then
  echo "Usage: $0 <backup-file.tar.gz>"
  exit 1
fi
sudo tar xzf "$1" -C /
echo "Restore complete."