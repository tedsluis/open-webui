# Feature Specification: Deploy open-webui on Fedora (Podman)

**Feature Branch**: `deploy-podman-openwebui`
**Created**: 2025-10-16
**Status**: Draft
**Input**: User description: "create a deployment for open-webui on a fedora workstation. Functional requirements: open-webui runs as a podman container; managed by systemd daemon open-webui.service; accessible on host-only port 8080; state stored at /opt/open-webui; service pulls ghcr.io/open-webui/open-webui:main on start; supports local openai-compatible API and/or ollama; websearch configured."

## Clarifications

### Session 2025-10-17

- Q: Should the container have resource limits? → A: No resource limits (maximum flexibility)
- Q: What should be the restart policy for the service? → A: Restart on failure with 10s delay
- Q: What should be the default API configuration? → A: Both APIs with example endpoints: localhost:11434 and localhost:8111

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Local developer run (Priority: P1)

A developer or single-user operator wants to run open-webui on their Fedora
workstation for interactive use via a web browser.

**Why this priority**: This delivers the core value: a runnable open-webui
instance locally on Fedora that is stable, reproducible, and accessible only
from the host.

**Independent Test**: Install Podman and systemd user services per the
instructions, then start the `open-webui.service` and open a browser on
`http://localhost:8080` — the open-webui UI must load and be responsive.

**Acceptance Scenarios**:

1. **Given** a Fedora workstation with Podman installed and the host
   directories created, **When** the service is started, **Then** the
   open-webui container is running and serving requests at localhost:8080.
2. **Given** the service is stopped and restarted, **When** it restarts,
   **Then** it pulls the image `ghcr.io/open-webui/open-webui:main` and runs the
   freshly pulled image.

---

### User Story 2 - Configured with local model APIs (Priority: P2)

An operator wants open-webui to be able to call either a local OpenAI-compatible
API endpoint or an Ollama API, and be able to use either option or both.

**Why this priority**: Many users run local model servers; supporting either
adapter increases flexibility and privacy.

**Independent Test**: Configure the environment file to point to a local
OpenAI-compatible URL (for example `http://localhost:8111`) and verify the
UI can request completions. Repeat with an Ollama endpoint.

**Acceptance Scenarios**:

1. **Given** a running local OpenAI-compatible API, **When** the open-webui is
   configured to use it, **Then** a model request returns a coherent response.
2. **Given** only an Ollama API is provided, **When** configured, **Then** the
   UI can issue model queries via the Ollama endpoint.

---

### User Story 3 - Websearch integration (Priority: P3)

An operator wants websearch configured (for example: to use a search API or a
local search integration) so that web-based retrieval features work in queries.

**Why this priority**: Adds capability but is not required for basic interactive
use.

**Independent Test**: Configure websearch keys/endpoints as described in the
config and verify that the search feature returns expected search snippets in
response to an example query.

---

### Edge Cases

- Host port 8080 already in use: the service MUST fail to start and log a clear
  error explaining the conflict.
- SELinux denies mounted volumes: document how to relabel or use the `:Z` flag
  and ensure logs surface the SELinux denial.
- No network access: when websearch is enabled but the host is offline, the UI
  must surface a clear error without blocking other operations.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST run open-webui in a Podman-managed container on a
  Fedora workstation.
- **FR-002**: The container MUST be managed by a systemd service named
  `open-webui.service` (system or user unit as documented).
- **FR-003**: The service MUST bind the web UI to port 8080 on the host and
  restrict access to host-only (localhost). External exposure is not allowed
  by default.
- **FR-004**: All persistent state (models, user data, logs, config) MUST be
  stored under `/opt/open-webui` on the host and mounted into the container.
- **FR-005**: On each (re)start, the `open-webui.service` MUST pull the latest
  container image `ghcr.io/open-webui/open-webui:main` and run the new image.
- **FR-006**: The deployment MUST support configuring either a local
  OpenAI-compatible API endpoint, an Ollama API endpoint, or both. The
  configuration MUST be controllable via an environment file mounted from
  `/opt/open-webui/config/open-webui.env`. By default, the environment file MUST
  include example configurations for both Ollama (http://localhost:11434) and
  OpenAI-compatible (http://localhost:8111) endpoints.
- **FR-007**: Websearch MUST be configurable via the same config directory and
  provide a clear toggle and keys/endpoints documented in the config example.
- **FR-008**: The deployment MUST include a small verification script or
  healthcheck that confirms the container is running and responding to HTTP
  requests on the configured port.
- **FR-009**: The container MUST run without resource limits to provide maximum
  flexibility for different workload requirements.
- **FR-010**: The service MUST be configured to restart automatically on failure
  with a 10-second delay to prevent rapid restart loops.

*Assumptions*:
- The host operator has sudo rights to create `/opt/open-webui` and configure
  systemd units or will use systemd user units if preferred.
- The `ghcr.io/open-webui/open-webui:main` image is publicly accessible from
  the host or appropriate credentials are provided when necessary.

### Key Entities

- **Host directories**: `/opt/open-webui` (stores config, models, logs)
- **Service**: `open-webui.service` (systemd unit managing the Podman container)
- **Container image**: `ghcr.io/open-webui/open-webui:main` (prefer digest)
- **Config file**: `/opt/open-webui/config/open-webui.env`

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: On a Fedora workstation with Podman installed, following the
  documented steps in the spec results in a running open-webui reachable at
  `http://localhost:8080` within 5 minutes.
- **SC-002**: Restarting the `open-webui.service` results in the latest image
  being pulled and the container starting successfully within 90 seconds.
- **SC-003**: When configured to use a local OpenAI-compatible endpoint, the
  UI successfully receives model responses for at least 3 sample prompts.
- **SC-004**: Websearch returns relevant snippets for a sample query in at
  least one configured search provider.
- **SC-005**: The deployment stores persistent files under `/opt/open-webui` and
  can be backed up by copying that directory.


