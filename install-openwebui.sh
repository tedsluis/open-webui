#!/bin/bash
# Automated installer for open-webui (Podman + systemd)
set -e

SERVICE_FILE="packaging/open-webui.service"
SYSTEMD_DIR="/etc/systemd/system"
USER_SYSTEMD_DIR="$HOME/.config/systemd/user"
OPT_DIR="/opt/open-webui"
CONFIG_DIR="$OPT_DIR/config"
MODELS_DIR="$OPT_DIR/models"
LOGS_DIR="$OPT_DIR/logs"
ENV_FILE="$CONFIG_DIR/open-webui.env"

usage() {
  echo "Usage: $0 [--user] [--update]"
  echo "  --user    Install as systemd user unit (no sudo required)"
  echo "  --update  Only update service and image, do not recreate directories"
  exit 1
}

USER_UNIT=0
UPDATE_ONLY=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --user)
      USER_UNIT=1
      shift
      ;;
    --update)
      UPDATE_ONLY=1
      shift
      ;;
    *)
      usage
      ;;
  esac
done

if [ $USER_UNIT -eq 1 ]; then
  SYSTEMD_TARGET="$USER_SYSTEMD_DIR"
  SYSTEMCTL="systemctl --user"
else
  SYSTEMD_TARGET="$SYSTEMD_DIR"
  SYSTEMCTL="sudo systemctl"
fi

if [ $UPDATE_ONLY -eq 0 ]; then
  echo "Creating persistent directories under $OPT_DIR..."
  sudo mkdir -p "$CONFIG_DIR" "$MODELS_DIR" "$LOGS_DIR"
  sudo chown "$USER:$USER" "$OPT_DIR" -R
  echo "Copying example env file..."
  if [ ! -f "$ENV_FILE" ]; then
    cp examples/open-webui.env "$ENV_FILE"
    echo "Edit $ENV_FILE to configure API endpoints and websearch keys."
  fi
fi

echo "Installing open-webui.service to $SYSTEMD_TARGET..."
mkdir -p "$SYSTEMD_TARGET"
cp "$SERVICE_FILE" "$SYSTEMD_TARGET/open-webui.service"

echo "Reloading systemd..."
$SYSTEMCTL daemon-reload

echo "Enabling and starting open-webui.service..."
$SYSTEMCTL enable --now open-webui.service

echo "Pulling latest container image..."
podman pull ghcr.io/open-webui/open-webui:main

cat <<EOF

Installation complete!

- Service: open-webui.service
- Persistent data: $OPT_DIR
- Config file: $ENV_FILE
- Healthcheck: bash scripts/healthcheck.sh

To check status:
  $SYSTEMCTL status open-webui.service
To view logs:
  journalctl -u open-webui.service -e
To run healthcheck:
  bash scripts/healthcheck.sh

To update:
  $0 [--user] --update

EOF
