#!/bin/bash
# Automated installer for open-webui (Podman + systemd)
set -e

SERVICE_FILE="packaging/open-webui.service"
SYSTEMD_DIR="/etc/systemd/system"
OPT_DIR="/opt/open-webui"
CONFIG_DIR="$OPT_DIR/config"
MODELS_DIR="$OPT_DIR/models"
ENV_FILE="$CONFIG_DIR/open-webui.env"

usage() {
  echo "Usage: $0 [--update]"
  echo "  --update  Only update service and image, do not recreate directories"
  exit 1
}

UPDATE_ONLY=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --update)
      UPDATE_ONLY=1
      shift
      ;;
    *)
      usage
      ;;
  esac
done

# Robustness: check for required commands
if ! command -v podman >/dev/null 2>&1; then
  echo "Error: podman is not installed or not in PATH. Install it with: sudo dnf install -y podman" >&2
  exit 1
fi
if ! command -v systemctl >/dev/null 2>&1; then
  echo "Error: systemctl is not available. This installer requires systemd." >&2
  exit 1
fi

SYSTEMCTL="sudo systemctl"
SYSTEMD_TARGET="$SYSTEMD_DIR"

if [ $UPDATE_ONLY -eq 0 ]; then
  echo "Creating persistent directories under $OPT_DIR..."
  sudo mkdir -p "$CONFIG_DIR" "$MODELS_DIR"
  sudo chown "$USER:$USER" "$OPT_DIR" -R
  echo "Copying example env file..."
  if [ ! -f "$ENV_FILE" ]; then
    cp examples/open-webui.env "$ENV_FILE"
    echo "Edit $ENV_FILE to configure API endpoints and websearch keys."
  fi
fi

echo "Installing open-webui.service to $SYSTEMD_TARGET..."
sudo mkdir -p "$SYSTEMD_TARGET"
sudo cp "$SERVICE_FILE" "$SYSTEMD_TARGET/open-webui.service"

echo "Reloading systemd..."
$SYSTEMCTL daemon-reload

echo "Pulling latest container image..."
podman pull ghcr.io/open-webui/open-webui:main

echo "Enabling and starting open-webui.service..."
$SYSTEMCTL enable --now open-webui.service

cat <<EOF

Installation complete!

- Service: open-webui.service
- Persistent data: $OPT_DIR
- Config file: $ENV_FILE
- Image: ghcr.io/open-webui/open-webui:main (pulled during install)

To check status:
  $SYSTEMCTL status open-webui.service
To view logs:
  journalctl -u open-webui.service -e

To update:
  $0 --update

EOF

# Healthcheck note (printed after installation summary)
HEALTHCHECK_SCRIPT="scripts/healthcheck.sh"
if [ -x "$HEALTHCHECK_SCRIPT" ]; then
  echo "To run healthcheck: bash $HEALTHCHECK_SCRIPT"
  bash scripts/healthcheck.sh
else
  echo "Healthcheck script not found. Quick test: curl -fsS http://localhost:8080/ || echo 'Service not responding'"
fi
