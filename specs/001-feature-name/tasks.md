# Tasks: Deploy open-webui on Fedora (Podman)

**Input**: Design documents from `/specs/001-feature-name/`
**Prerequisites**: plan.md (required), spec.md (user stories), data-model.md, research.md, quickstart.md

## Phase 1: Setup (Shared Infrastructure)

- [X] T001 Create `/opt/open-webui` directory structure on host (see opt-open-webui-README.txt)
- [X] T002 Create `/opt/open-webui/config/open-webui.env` with API endpoints and websearch keys (see examples/open-webui.env)
- [X] T003 [P] Create `packaging/open-webui.service` systemd unit file for Podman container
- [X] T004 [P] Create `scripts/healthcheck.sh` for container health verification
- [X] T005 [P] Create `examples/open-webui.env` sample config file

---

## Phase 2: Foundational (Blocking Prerequisites)

- [X] T006 Configure SELinux labels for Podman mounts (document in quickstart.md)
- [X] T007 [P] Document backup/restore steps for `/opt/open-webui` in quickstart.md
- [X] T008 [P] Add firewall rule for port 8080 (if needed)

---

## Phase 2.5: Constitution & Reliability Adjustments (Blocking)

- [X] T008a Pin image to immutable digest with semantic tag in `packaging/open-webui.service`
- [X] T008b Set `Restart=on-failure` and `RestartSec=10` in `packaging/open-webui.service`; verify with `systemctl show`

---

## Phase 3: User Story 1 - Local developer run (Priority: P1) 🎯 MVP

**Goal**: Run open-webui as a Podman container managed by systemd, accessible at `http://localhost:8080` from the host only.
**Independent Test**: Start the service, open browser to `http://localhost:8080`, verify UI loads.

- [X] T009 [US1] Enable and start `open-webui.service` (system or user unit)
  - Manual: Copy `packaging/open-webui.service` to `/etc/systemd/system/` (system) or `~/.config/systemd/user/` (user), then run:
    ```bash
    sudo systemctl daemon-reload
    sudo systemctl enable --now open-webui.service
    # or for user unit:
    systemctl --user daemon-reload
    systemctl --user enable --now open-webui.service
    ```
- [X] T010 [US1] Verify open-webui is running and accessible at `http://localhost:8080`
  - Manual: Open a browser to `http://localhost:8080` and check the UI loads.
- [X] T011 [US1] Stop and restart service, verify latest image is pulled and container starts
  - Manual: Run:
    ```bash
    sudo systemctl restart open-webui.service
    # or for user unit:
    systemctl --user restart open-webui.service
    ```
    Check logs with `journalctl -u open-webui.service` to confirm image pull.
- [X] T012 [US1] [P] Run `scripts/healthcheck.sh` and verify healthy status
  - Manual: Run:
    ```bash
    bash scripts/healthcheck.sh
    ```

---

## Phase 4: User Story 2 - Configured with local model APIs (Priority: P2)

**Goal**: Support configuration for local OpenAI-compatible and Ollama APIs.
**Independent Test**: Configure env file for each API, verify UI can request completions.

- [X] T013 [US2] Update `open-webui.env` to point to local OpenAI-compatible API, verify completions
- [X] T014 [US2] Update `open-webui.env` to point to Ollama API, verify completions
- [X] T015 [US2] Document API configuration options in quickstart.md

---

## Phase 5: User Story 3 - Websearch integration (Priority: P3)

**Goal**: Enable and verify websearch integration via config.
**Independent Test**: Configure websearch keys/endpoints, verify search feature in UI.

- [X] T016 [US3] Update `open-webui.env` with websearch keys/endpoints
- [X] T017 [US3] Verify websearch returns snippets for sample query
- [X] T018 [US3] Document websearch configuration in quickstart.md

---

## Phase 6: Polish & Cross-Cutting Concerns

- [X] T019 [P] Add troubleshooting section to quickstart.md (SELinux, port conflicts, logs)
- [X] T020 [P] Add backup/restore script for `/opt/open-webui` (optional)
- [X] T021 [P] Review and update all documentation for clarity and completeness

---

## Dependencies & Execution Order

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - User stories can then proceed in parallel (if staffed)
  - Or sequentially in priority order (P1 → P2 → P3)
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### Parallel Example: User Story 1

```bash
# Launch all parallel tasks for User Story 1 together:
Task: "Run scripts/healthcheck.sh and verify healthy status"
Task: "Enable and start open-webui.service"
```

---

## Implementation Strategy

- MVP: Complete Setup, Foundational, and User Story 1 (P1) phases
- Incremental: Add User Story 2 (P2) and User Story 3 (P3) in sequence or parallel
- Polish: Finalize docs, troubleshooting, and backup scripts
