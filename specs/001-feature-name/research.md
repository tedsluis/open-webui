# Research: Deploy open-webui on Fedora (Podman)

## Decision: Use Podman and systemd for container management
- **Rationale**: Podman is the default rootless container runtime on Fedora; systemd provides robust service management and restart policies.
- **Alternatives considered**: Docker (requires extra setup on Fedora, less integrated with SELinux and systemd), manual podman run (no restart on boot).

## Decision: Store persistent state in /opt/open-webui (config, models)
- **Rationale**: /opt is standard for optional application data; ensures separation from user home and system files. We persist config and model data there.
- **Alternatives considered**: $HOME/.local/share/open-webui (user-specific, less suitable for systemd system units), /var/lib/open-webui (requires root, less user-friendly).

## Decision: Always pull latest image on (re)start
- **Rationale**: Ensures up-to-date security and features; matches user requirement.
- **Alternatives considered**: Pin to digest (more reproducible, but less up-to-date), manual update (risk of stale deployments).

## Decision: System-level systemd unit only
- **Rationale**: Simplifies install and management; aligns with need for sudo to manage /opt paths and system services.
- **Alternatives considered**: User-level systemd unit (adds dual-path complexity, permission mismatches for /opt mounts).

## Decision: Healthcheck script for container or simple curl
- **Rationale**: Enables automated verification and systemd restart on failure.
- **Alternatives considered**: Manual browser check (not automatable), container built-in healthcheck (not always available). If script is unavailable, a curl to http://localhost:8080/ is acceptable for basic verification.

## Decision: Support both OpenAI-compatible and Ollama APIs by default
- **Rationale**: Maximizes flexibility with example endpoints (localhost:11434 and localhost:8111).
- **Alternatives considered**: Only one API enabled by default (less flexible), no defaults (requires more user setup).

## Decision: Websearch configuration via env file
- **Rationale**: Keeps all runtime config in one place, easy to mount and edit.
- **Alternatives considered**: Hardcoded in image (not user-friendly), config in container (not persistent).

## Open Questions
- None. All technical unknowns resolved for this deployment scenario.
