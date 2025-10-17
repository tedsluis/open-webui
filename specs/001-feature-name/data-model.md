# Data Model: Deploy open-webui on Fedora (Podman)

## Entities

- **Host directories**: `/opt/open-webui` (stores config, models, logs)
  - Fields: config/, models/, logs/, env file
  - Relationships: Mounted into container at runtime
- **Service**: `open-webui.service` (systemd unit managing the Podman container)
  - Fields: ExecStart, ExecStop, Restart policy, Environment file
  - Relationships: Controls container lifecycle
- **Container image**: `ghcr.io/open-webui/open-webui:main`
  - Fields: tag, digest
  - Relationships: Pulled on every (re)start
### Config file
- **Name**: `/opt/open-webui/config/open-webui.env`
- **Fields**:
  - OPENWEBUI_PORT=8080
  - OPENWEBUI_HOST=0.0.0.0
  - OPENWEBUI_MODEL_DIR=/data/models
  - OPENWEBUI_CONFIG_DIR=/config
  - OPENWEBUI_OPENAI_API_URL=http://localhost:8111
  - OPENWEBUI_OLLAMA_API_URL=http://localhost:11434
  - OPENWEBUI_WEBSEARCH_ENABLED=true
  - OPENWEBUI_WEBSEARCH_API_KEY=your-key-here
- **Relationships**: Mounted into container
- **Validation**: Must contain valid endpoints
