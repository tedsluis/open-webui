# Research: Deploy open-webui on Fedora (Podman)

## Decision: Use Podman and systemd for container management
- **Rationale**: Podman is the default rootless container runtime on Fedora; systemd provides robust service management and restart policies.
- **Alternatives considered**: Docker (requires extra setup on Fedora, less integrated with SELinux and systemd), manual podman run (no restart on boot).

## Decision: Store persistent state in /opt/open-webui
- **Rationale**: /opt is standard for optional application data; ensures separation from user home and system files.
- **Alternatives considered**: $HOME/.local/share/open-webui (user-specific, less suitable for systemd system units), /var/lib/open-webui (requires root, less user-friendly).

## Decision: Always pull latest image on (re)start
- **Rationale**: Ensures up-to-date security and features; matches user requirement.
- **Alternatives considered**: Pin to digest (more reproducible, but less up-to-date), manual update (risk of stale deployments).

## Decision: Healthcheck script for container
- **Rationale**: Enables automated verification and systemd restart on failure.
- **Alternatives considered**: Manual browser check (not automatable), container built-in healthcheck (not always available).

## Decision: Support both OpenAI-compatible and Ollama APIs by default
- **Rationale**: Maximizes flexibility with example endpoints (localhost:11434 and localhost:8111).
- **Alternatives considered**: Only one API enabled by default (less flexible), no defaults (requires more user setup).

## Decision: Websearch configuration via env file
- **Rationale**: Keeps all runtime config in one place, easy to mount and edit.
- **Alternatives considered**: Hardcoded in image (not user-friendly), config in container (not persistent).

## Open Questions
- None. All technical unknowns resolved for this deployment scenario.
