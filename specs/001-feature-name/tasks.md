# Tasks: Deploy open-webui on Fedora (Podman)

**Input**: Design documents from `/specs/001-feature-name/`
**Prerequisites**: plan.md (required), spec.md (user stories), data-model.md, research.md, quickstart.md

## Phase 1: Setup (Shared Infrastructure)

- [ ] T001 Create host directories `/opt/open-webui/{config,models}` as per README.md
- [ ] T002 Copy example env to `/opt/open-webui/config/open-webui.env` from `examples/open-webui.env`
- [ ] T003 [P] Ensure `packaging/open-webui.service` tracks `ghcr.io/open-webui/open-webui:main` and uses network-online targets
- [ ] T004 [P] Create `scripts/healthcheck.sh` (curl http://localhost:8080/ expecting 200) and `chmod +x`
- [ ] T005 [P] Update `install-openwebui.sh` (system-level only; check podman/systemctl; pull before enable/start)

---

## Phase 2: Foundational (Blocking Prerequisites)

- [ ] T006 Document SELinux `:Z` mounts and `chcon` in `README.md`
- [ ] T007 [P] Add backup/restore scripts `scripts/backup-openwebui.sh` and `scripts/restore-openwebui.sh`
- [ ] T008 [P] Document optional firewall rule for port 8080 in `README.md`

---

## Phase 3: User Story 1 - Local developer run (Priority: P1) 🎯 MVP

Goal: Run open-webui via systemd-managed Podman container, accessible at http://localhost:8080 (host-only)
Independent Test: Start the service and open http://localhost:8080; UI loads

- [X] T009 [US1] Install service: copy `packaging/open-webui.service` to `/etc/systemd/system/open-webui.service`
- [X] T010 [P] [US1] Update `README.md` Service Management section with system-level commands only
- [X] T011 [US1] Verify restart pulls `ghcr.io/open-webui/open-webui:main` (journalctl; unit: `packaging/open-webui.service`)
- [X] T012 [P] [US1] Ensure `scripts/healthcheck.sh` checks 200 on `http://localhost:8080/`

---

## Phase 4: User Story 2 - Local model API configuration (Priority: P2)

Goal: Configure OpenAI-compatible and/or Ollama endpoints via env file
Independent Test: Set endpoints in env; perform sample curl; UI returns completions

- [X] T013 [US2] Update `examples/open-webui.env` (OPENWEBUI_OPENAI_API_URL, OPENWEBUI_OLLAMA_API_URL) with placeholders
- [X] T014 [P] [US2] Document API config in `README.md` Configuration section (placeholders, no secrets)
- [X] T015 [US2] Add example curl in `README.md` using `$OPENAI_API_KEY` placeholder

---

## Phase 5: User Story 3 - Websearch integration (Priority: P3)

Goal: Enable optional websearch via env flags and key
Independent Test: Enable websearch and verify example query behavior

- [X] T016 [US3] Update `examples/open-webui.env` (OPENWEBUI_WEBSEARCH_ENABLED, OPENWEBUI_WEBSEARCH_API_KEY)
- [X] T017 [P] [US3] Document websearch setup in `README.md` Configuration
- [X] T018 [US3] Add sample verification steps in `quickstart.md`

---

## Phase 6: Polish & Cross-Cutting Concerns

- [ ] T019 [P] Add Troubleshooting (SELinux, port conflicts) to `README.md`
- [ ] T020 [P] Ensure backup/restore scripts are executable (chmod +x in `scripts/`)
- [ ] T021 Review docs for consistency across `README.md` and `quickstart.md` (system-level only, :main tag, mounts `/config` and `/data/models`)

---

## Dependencies & Execution Order

- Setup (Phase 1) → Foundational (Phase 2) → US1 (Phase 3) → US2 (Phase 4) → US3 (Phase 5) → Polish (Phase 6)
- User Stories are independently testable; US2 and US3 can proceed after US1.

### Parallel Execution Examples

- Phase 1: T003, T004, T005 in parallel (different files)
- US1: T010 and T012 in parallel
- US2: T014 in parallel with T013 once env example is prepared
- US3: T017 in parallel with T016 once env example is prepared

---

## Implementation Strategy

- MVP: Complete Phases 1–3 (Setup, Foundational, US1)
- Incremental: Add US2 then US3
- Polish: Finalize docs, scripts, and consistency checks
