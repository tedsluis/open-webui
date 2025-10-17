# Sync Impact Report
<!--
Version change: TEMPLATE -> 1.0.0

Modified principles:
- (new) Reproducible Deployment for Podman on Fedora
- (new) Configuration-as-Code
- (new) Least-Privilege Containers & Security
- (new) Observability & Recovery
- (new) Versioning & Compatibility

Added sections:
- Deployment & Configuration (Fedora + Podman)
- Development Workflow & Quality Gates

Removed sections:
- None (template placeholders were replaced)

Templates requiring updates:
- .specify/templates/plan-template.md ✅ aligned (Constitution Check section references constitution)
- .specify/templates/spec-template.md ✅ aligned (requirements & success criteria unaffected)
- .specify/templates/tasks-template.md ⚠ pending (task types: add deployment/runtime tasks for Podman)
- .specify/templates/checklist-template.md ⚠ pending (add Podman/Fedora checklist items)
- .specify/templates/agent-file-template.md ✅ aligned

Follow-up TODOs:
- TODO(RATIFICATION_DATE): original adoption date unknown; set when ratified.
-->

# open-webui Constitution
<!-- This constitution defines core principles, mandatory governance, and an
	operational deployment recipe for running open-webui in a Podman container
	on a Fedora workstation. It is intended to be declarative, testable, and
	directly actionable by developers and operators. -->

## Core Principles

### I. Reproducible Deployment (NON-NEGOTIABLE)
All production and developer-facing deployments of open-webui MUST be
described as code and be reproducible using Podman on Fedora. Every accepted
release MUST include a documented container image reference (image name and
digest) and an example Podman run/pod specification that reproduces the
expected runtime environment.

Rationale: Reproducibility eliminates "it works on my machine" problems and
enables predictable rollbacks and audits.

### II. Configuration-as-Code
Runtime configuration for open-webui MUST be stored in version control or in
explicitly referenced configuration files (for example: an env file, mounted
config directory, or a JSON/YAML config file). The default deployment path for
config in the Podman image MUST be /config and site-specific overrides MUST be
mounted from the host.

Rationale: Configuration-as-code ensures deployments are auditable and
repeatable. It enables automated testing of different configuration sets.

### III. Least-Privilege Containers & Security
Containers used to run open-webui MUST run as a non-root user inside the
container whenever possible. Host mounts MUST use SELinux-appropriate labels
(for example :z or :Z suffixes) and files with sensitive data MUST be
restricted on the host. Network-exposed ports MUST be minimized and protected
by the host firewall (firewalld) unless explicitly documented.

Rationale: Minimizing privileges and correctly handling SELinux labels reduces
attack surface and prevents accidental privilege escalation on Fedora hosts.

### IV. Observability & Recovery
Every deployment MUST provide persistent storage for user data and models and
publish logs to a host-mounted directory (`/var/log/open-webui` or a
configured path). Deployments MUST expose a health check endpoint (or a
lightweight readiness script) that can be used by systemd or local monitoring
tools. Backups of persistent model/data folders MUST be documented in the
deployment plan.

Rationale: Observability and recovery procedures are required to diagnose and
restore service function after incidents; persistent storage prevents data
loss during container restarts.

### V. Versioning & Compatibility
All releases of open-webui MUST follow semantic versioning (MAJOR.MINOR.PATCH).
Container images MUST include the semantic version in both tags and a
immutable digest. The constitution itself follows semantic versioning for
governance changes: MAJOR for incompatible principle changes, MINOR for new
principles/sections, PATCH for editorial clarifications.

Rationale: Clear versioning makes dependency management, upgrades, and
rollbacks predictable and scriptable.

## Deployment & Configuration (Fedora + Podman)

This section provides a concrete, repeatable deployment recipe for running
open-webui in a Podman container on a Fedora workstation. Use these as the
base case; local site-specific changes MUST be captured in the repository as
configuration files.

1) Host prerequisites (Fedora workstation):
	 - dnf update && dnf install -y podman firewalld
	 - Enable and start firewalld if network exposure is required.
	 - Create host directories for persistent state (example below).

2) Prepare host directories (example):

```
mkdir -p $HOME/.local/share/open-webui/models
mkdir -p $HOME/.local/share/open-webui/config
mkdir -p $HOME/.local/share/open-webui/logs
chown $USER:$USER $HOME/.local/share/open-webui -R
```

3) Example environment file (`open-webui.env`) to be placed under
	 `$HOME/.local/share/open-webui/config/open-webui.env`:

```
# open-webui.env
OPENWEBUI_PORT=3000
OPENWEBUI_HOST=0.0.0.0
OPENWEBUI_MODEL_DIR=/data/models
OPENWEBUI_CONFIG_DIR=/config
# Set non-root user inside container if image supports it
CONTAINER_USER=1000
CONTAINER_GROUP=1000
```

4) Example Podman run (recommended, non-root):

```
podman run -d \
	--name open-webui \
	--net=bridge \
	-p 3000:3000 \
	-v $HOME/.local/share/open-webui/models:/data/models:Z \
	-v $HOME/.local/share/open-webui/config:/config:Z \
	-v $HOME/.local/share/open-webui/logs:/var/log/open-webui:Z \
	--env-file $HOME/.local/share/open-webui/config/open-webui.env \
	--restart=on-failure:5 \
	ghcr.io/open-webui/open-webui:stable@sha256:<DIGEST>
```

Notes:
- The `:Z` SELinux mount option tells Podman to relabel the content for
	container use. Use `:z` only when the content is shared across containers.
- Prefer immutable image references using digest (`@sha256:...`).
- Adjust port mapping and network mode according to site policy. For local
	single-user workstations, host networking (`--net=host`) is acceptable but
	reduces isolation.

5) Optional: Systemd user service (manage container lifecycle)

Create `~/.config/systemd/user/open-webui.service` with the following
content (example):

```
[Unit]
Description=open-webui container (Podman)

[Service]
Restart=on-failure
ExecStart=/usr/bin/podman run --rm --name open-webui --net=bridge -p 3000:3000 \
	-v $HOME/.local/share/open-webui/models:/data/models:Z \
	-v $HOME/.local/share/open-webui/config:/config:Z \
	-v $HOME/.local/share/open-webui/logs:/var/log/open-webui:Z \
	--env-file $HOME/.local/share/open-webui/config/open-webui.env \
	ghcr.io/open-webui/open-webui:stable@sha256:<DIGEST>
ExecStop=/usr/bin/podman stop -t 10 open-webui

[Install]
WantedBy=default.target
```

Then enable and start the unit:

```
systemctl --user daemon-reload
systemctl --user enable --now open-webui.service
```

6) GPU / accelerator notes (optional):
	 - Podman GPU passthrough varies by vendor. For Intel/AMD GPUs, exposing
		 `/dev/dri` devices is a common approach. For NVIDIA, use the vendor's
		 container tooling and follow the Fedora packaging guidance. Treat GPU
		 access as an explicit opt-in and document the exact host steps in the
		 repository.

7) Firewall: If the service is exposed to a network, open the port with
	 firewalld:

```
sudo firewall-cmd --add-port=3000/tcp --permanent
sudo firewall-cmd --reload
```

8) Backups & persistence: Document and schedule backups for
	 `$HOME/.local/share/open-webui/models` and config directory. Include
	 retention policy and restore steps in the repository's `docs/` folder.

## Development Workflow & Quality Gates

- All feature work MUST include a spec.md and plan.md entry. The
	`Constitution Check` in the plan template MUST be satisfied before Phase 0
	research completes.
- Tests: New functionality MUST include automated tests (unit or integration)
	where applicable. Deployment-related changes (images, run commands,
	config) MUST include a short verification checklist and an example local
	reproduction command.
- Code review: All PRs that change runtime configuration, container images,
	or deployment scripts MUST be approved by at least one maintainer and one
	reviewer with experience running Podman on Fedora.
- Release: Container images MUST be published with a semantic-versioned tag
	and a digest. Release notes MUST include upgrade and rollback steps.

## Governance

This constitution is the authoritative source for deployment, security, and
configuration expectations for open-webui. It supersedes informal practices.

Amendments:
- Any change to the constitution requires a dedicated PR that describes the
	reason for the change, the scope (sections/principles affected), and a
	migration/communication plan for implementers.
- Amendment approval: A change MUST be approved by a majority of core
	maintainers and at least one operations reviewer experienced with Fedora
	and Podman.

Versioning policy for the constitution:
- MAJOR: Backward-incompatible changes to principles or removal of a
	principle.
- MINOR: Addition of a new principle or material expansion of guidance.
- PATCH: Editorial clarifications, typos, or non-semantic refinements.

Compliance review expectations:
- All PRs that touch deployment/config files MUST include a short
	"Constitution Compliance" section listing which principles are affected and
	how the change complies with them.

Implementation guidance:
- Runtime and operational guidance referenced by this constitution MUST live
	in the repository under `docs/` (for example: `docs/deployment.md`). Keep
	any agent-specific or vendor-specific instructions in dedicated docs and
	avoid embedding provider-only names in the constitution text.

**Version**: 1.0.0 | **Ratified**: TODO(RATIFICATION_DATE): original adoption date unknown | **Last Amended**: 2025-10-16

