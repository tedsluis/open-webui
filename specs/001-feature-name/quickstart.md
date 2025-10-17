# Quickstart: Deploy open-webui on Fedora (Podman)

## Prerequisites
- Fedora workstation
- Podman installed (`sudo dnf install -y podman`)
- systemd (default on Fedora)

## Steps
1. Create persistent directories:
   ```bash
   sudo mkdir -p /opt/open-webui/config /opt/open-webui/models /opt/open-webui/logs
   sudo chown $USER:$USER /opt/open-webui -R
   ```
2. Create `/opt/open-webui/config/open-webui.env` with API endpoints:
   ```env
   OPENWEBUI_PORT=8080
   OPENWEBUI_HOST=0.0.0.0
   OPENWEBUI_MODEL_DIR=/data/models
   OPENWEBUI_CONFIG_DIR=/config
   # API endpoints (both enabled by default)
   OPENWEBUI_OPENAI_API_URL=http://localhost:8111
   OPENWEBUI_OLLAMA_API_URL=http://localhost:11434
   # Websearch (optional)
   OPENWEBUI_WEBSEARCH_ENABLED=true
   OPENWEBUI_WEBSEARCH_API_KEY=your-key-here
       # Optionally set endpoint:
       OPENWEBUI_WEBSEARCH_API_URL=https://api.example.com/search
       ```
    - The UI will use these settings to provide websearch results in queries.
    - To use a local OpenAI-compatible API, set:
       ```env
       OPENWEBUI_OPENAI_API_URL=http://localhost:8111/v1
       ```
    - To use an Ollama API, set:
       ```env
       OPENWEBUI_OLLAMA_API_URL=http://localhost:11434
       ```
    - You can set both, or just one, as needed. The UI will use whichever is configured.
3. Place the provided `open-webui.service` in `/etc/systemd/system/` (system unit) or `~/.config/systemd/user/` (user unit).
4. Reload systemd and start the service:
   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable --now open-webui.service
   # or for user unit:
   systemctl --user daemon-reload
   systemctl --user enable --now open-webui.service
   ```
5. Open `http://localhost:8080` in your browser.
6. To verify, run the healthcheck script or check service status:
   ```bash
   systemctl status open-webui.service
   # or
   ./scripts/healthcheck.sh
   ```

## Notes
- Service always pulls latest image on (re)start.
- All persistent data is in `/opt/open-webui`.
- For SELinux issues, use `:Z` on Podman mounts or relabel as needed:
   ```bash
   sudo chcon -Rt svirt_sandbox_file_t /opt/open-webui
   ```

## Backup & Restore

To back up all persistent data:
```bash
tar czf open-webui-backup-$(date +%F).tar.gz /opt/open-webui
```
To restore:
```bash
sudo tar xzf open-webui-backup-YYYY-MM-DD.tar.gz -C /
```

## Firewall (if needed)

If you want to allow access to port 8080 from the network (not recommended for local-only use):
```bash
sudo firewall-cmd --add-port=8080/tcp --permanent
sudo firewall-cmd --reload
```

## Troubleshooting

### SELinux Permission Denied
If you see errors like `permission denied` when the container tries to access `/opt/open-webui`, relabel the directory for container use:
```bash
sudo chcon -Rt svirt_sandbox_file_t /opt/open-webui
```
Or add `:Z` to the Podman mount options in the systemd unit file.

### Port 8080 Already in Use
If the service fails to start and logs show `address already in use`, check for other processes using port 8080:
```bash
sudo lsof -i :8080
```
Stop the conflicting process or change the port in your env file and systemd unit.

### Viewing Logs
To view service logs:
```bash
journalctl -u open-webui.service -e
```
Or for user units:
```bash
journalctl --user -u open-webui.service -e
```

## Backup & Restore Script

You can automate backup and restore of all persistent data with the following script:

**scripts/backup-openwebui.sh**
```bash
#!/bin/bash
set -e
BACKUP_FILE="open-webui-backup-$(date +%F).tar.gz"
tar czf "$BACKUP_FILE" /opt/open-webui
echo "Backup created: $BACKUP_FILE"
```

**scripts/restore-openwebui.sh**
```bash
#!/bin/bash
set -e
if [ -z "$1" ]; then
   echo "Usage: $0 <backup-file.tar.gz>"
   exit 1
fi
sudo tar xzf "$1" -C /
echo "Restore complete."
```

Make both scripts executable:
```bash
chmod +x scripts/backup-openwebui.sh scripts/restore-openwebui.sh
```

## Documentation Review

- All steps for deployment, configuration, troubleshooting, backup, and restore are now included.
- SELinux, port, and log issues are covered in troubleshooting.
- Example scripts for backup/restore are provided.
- If you find any unclear steps, please open an issue or suggest improvements.
