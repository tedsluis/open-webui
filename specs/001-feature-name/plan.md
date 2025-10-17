src/
# Implementation Plan: Deploy open-webui on Fedora (Podman)

**Branch**: `001-feature-name` | **Date**: 2025-10-17 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/001-feature-name/spec.md`

## Summary

Deploy open-webui as a Podman-managed container on Fedora, with persistent state in `/opt/open-webui`, managed by a systemd service (`open-webui.service`). The service always pulls the latest image (pinned by digest) on (re)start, exposes the UI on host-only port 8080, and supports configuration for local OpenAI-compatible and Ollama APIs, plus websearch. All requirements and constraints are derived from the feature spec and constitution.

## Technical Context

**Language/Version**: N/A (containerized app)
**Primary Dependencies**: Podman, systemd, open-webui container image (ghcr.io/open-webui/open-webui:stable@sha256:<DIGEST>)
**Storage**: Host filesystem at `/opt/open-webui` (config, models, logs, persistent data)
**Testing**: Manual verification (browser access, healthcheck script)
**Target Platform**: Fedora Workstation (host), Podman container (open-webui)
**Project Type**: Single containerized web application
**Performance Goals**: UI available at `http://localhost:8080` within 5 minutes of install; service restarts and pulls latest image within 90 seconds
**Constraints**: Must use Podman, systemd, SELinux-compliant mounts, host-only port 8080, persistent state in `/opt/open-webui`, no external exposure by default; image pinned by digest; restart on failure with 10s delay
**Scale/Scope**: Single-user or small team workstation deployment

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

**Principle I: Reproducible Deployment** — PASS (Podman + systemd, digest pinning)
**Principle II: Configuration-as-Code** — PASS (env/config files in `/opt/open-webui/config`)
**Principle III: Least-Privilege & Security** — PASS (SELinux labels, host-only port)
**Principle IV: Observability & Recovery** — PASS (logs, healthcheck, backups)
**Principle V: Versioning & Compatibility** — PASS (semantic tag + digest)

## Project Structure

### Implementation Files

```
packaging/open-webui.service   # Systemd unit file
scripts/healthcheck.sh         # Health verification
examples/open-webui.env        # Example environment
install-openwebui.sh           # Installer script
```

### Documentation (this feature)

```

├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── tasks.md
```

**Structure Decision**: Use `packaging/`, `scripts/`, and `examples/` for deployment artifacts; persistent state under `/opt/open-webui`.

## Complexity Tracking

No constitution violations; no justifications required.
├── models/

