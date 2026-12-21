# Tasks: Offline Contextual Encouragement

**Input**: Design documents from `/specs/004-on-device-llm-encouragement/`

**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [contracts/phrase-catalog.md](./contracts/phrase-catalog.md), [quickstart.md](./quickstart.md)

**Tests**: Focused automated tests are included as required by the project constitution.

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Establish the Connect IQ SDK baseline, source scaffold, and validation environment.

- [X] T001 Verify the official Connect IQ SDK is installed and usable from the repository root per `specs/004-on-device-llm-encouragement/quickstart.md`
- [X] T002 Create the feature source structure in `src/`, including `EncouragementCatalog.mc`, `EncouragementValidator.mc`, `EffortContext.mc`, and `Widget.mc`
- [X] T003 [P] Create the test structure in `tests/unit/`, `tests/integration/`, and `tests/contract/`
- [X] T004 [P] Pin the SDK baseline and supported bike-computer target matrix in `specs/004-on-device-llm-encouragement/research.md`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Establish supported local resource packaging before implementing the user stories.

- [X] T005 Determine whether the official SDK supports bundled model assets and local inference, and record the findings in `specs/004-on-device-llm-encouragement/research.md`
- [X] T006 Replace the unsupported LLM scope with the offline phrase-catalog scope in `specs/004-on-device-llm-encouragement/spec.md`, `plan.md`, `research.md`, `data-model.md`, `quickstart.md`, `contracts/phrase-catalog.md`, and `checklists/requirements.md`
- [X] T007 Replace the empty model module with the catalog module in `src/EncouragementCatalog.mc`
- [X] T008 Create the Connect IQ project descriptor in `monkey.jungle`, target manifest in `manifest.xml`, minimal app entry in `src/EncouragementApp.mc`, required name/icon resources, and JSON resource declaration in `resources/jsonData/jsonResources.xml`
- [X] T009 Author and review actual phrase text (not just the schema) in `resources/jsonData/phrase-catalog.json`, covering each included language/context pair and checking every entry against FR-007 and `data-model.md` `PhraseCatalog.catalogVersion`, `PhraseCatalog.phrases`, `PhraseEntry.language`, `PhraseEntry.context`, and `PhraseEntry.text`; document catalog language/context coverage in `specs/004-on-device-llm-encouragement/quickstart.md`
- [X] T010 Build and package the app for the Edge Explore simulator and verify the manifest and static catalog resource are included in `tests/integration/test_phrase_catalog_package.mc`

**Checkpoint**: The supported target can load the packaged phrase catalog without an inference runtime.

---

## Phase 3: User Story 1 - Receive Contextual Encouragement Offline (Priority: P1) MVP

**Goal**: Select and display an accepted prewritten phrase for the current high-effort context and resolved catalog language (French for a French system language, English otherwise), without network access.

**Independent Test**: Disable network access, trigger an eligible high-effort context, and verify that a matching local phrase appears within 2 seconds without interrupting workout information.

### Tests for User Story 1

- [X] T011 [P] [US1] Add unit tests for catalog selection, context priority, system-language mapping with English fallback, and non-repeating refresh in `tests/unit/test_catalog_selection.mc`
- [X] T012 [P] [US1] Add an offline integration test for high-effort phrase selection in `tests/integration/test_local_phrase_selection.mc`

### Implementation for User Story 1

- [X] T013 [US1] Implement catalog loading and compatibility state in `src/EncouragementCatalog.mc` for `data-model.md` `PhraseCatalog.catalogVersion`, `PhraseCatalog.phrases`, and `PhraseCatalog.status`
- [X] T014 [P] [US1] Implement bike-computer-only eligible effort signals, configurable low/standard/high/custom thresholds, and effort priority in `src/EffortContext.mc` for `data-model.md` `EffortContext.effortTimeEligible`, `EffortContext.slopeEligible`, `EffortContext.speedEligible`, `EffortContext.averageSpeedEligible`, `EffortContext.priorityContext`, and `EffortContext.capturedAt`
- [X] T015 [US1] Implement exact language/context matching and selection requests in `src/EncouragementCatalog.mc` for `data-model.md` `PhraseEntry.phraseId`, `PhraseEntry.language`, `PhraseEntry.context`, `PhraseEntry.text`, `SelectionRequest.requestId`, `SelectionRequest.effortContext`, `SelectionRequest.language`, `SelectionRequest.displayLimit`, and `SelectionRequest.startedAt`
- [X] T016 [US1] Implement accepted selected-phrase records in `src/EncouragementValidator.mc` for `data-model.md` `SelectedEncouragement.phraseId`, `SelectedEncouragement.text`, `SelectedEncouragement.language`, `SelectedEncouragement.context`, `SelectedEncouragement.validationResult`, and `SelectedEncouragement.selectedAt`
- [X] T017 [US1] Wire one-second visible-view refresh, activity timer/distance diagnostics, eligible selection, active-timer duration, average-speed fallback from distance/time, accepted-phrase rendering, 10-second phrase display, 60-second post-hide cooldown, and non-repeat behavior into `src/Widget.mc`

**Checkpoint**: User Story 1 works independently with network disabled and renders only a matching, accepted phrase.

---

## Phase 4: User Story 2 - Use the Feature Without Usage Fees (Priority: P2)

**Goal**: Ensure encouragement uses only packaged local phrases and requires no subscription, paid service, or network access.

**Independent Test**: Review the package and feature behavior, then confirm phrase selection works offline without service configuration or a paid-service dependency.

### Tests for User Story 2

- [ ] T018 [P] [US2] Add a contract test for local-only, no-fee phrase selection in `tests/contract/test_local_phrase_catalog.mc`

### Implementation for User Story 2

- [ ] T019 [US2] Add user-facing text explaining that encouragement uses prewritten offline phrases and requires no paid service in `resources/strings/strings.xml` and `src/Widget.mc`
- [ ] T020 [US2] Audit `manifest.xml`, `resources/`, and `src/` for external-service references and personal activity-data transmission, and record the result in `specs/004-on-device-llm-encouragement/research.md`

**Checkpoint**: User Story 2 works independently and demonstrates offline, no-fee use.

---

## Phase 5: User Story 3 - Continue Safely When No Phrase Is Available (Priority: P3)

**Goal**: Suppress invalid, unavailable, or mismatched phrases while keeping workout information usable.

**Independent Test**: Simulate an unavailable or incompatible catalog, unsupported system language, no matching context entry, malformed text, and effort ending before display; verify English fallback for unsupported system languages and no unsuitable phrase otherwise.

### Tests for User Story 3

- [ ] T021 [P] [US3] Add unit tests for missing, incompatible, malformed, wrong-language, wrong-context, empty, and over-limit entries in `tests/unit/test_phrase_failures.mc`
- [ ] T022 [P] [US3] Add integration tests for no-match, effort-end cancellation, and recovery on a later valid request in `tests/integration/test_phrase_recovery.mc`

### Implementation for User Story 3

- [ ] T023 [US3] Implement selection failure and recovery transitions in `src/EncouragementCatalog.mc` for `data-model.md` `SelectionState.status`, `SelectionState.lastError`, `SelectionState.lastAttemptAt`, and `SelectionState.previousPhraseId`
- [ ] T024 [US3] Reject malformed, empty, over-limit, wrong-language, wrong-context, and unsuitable entries in `src/EncouragementValidator.mc`, and suppress unavailable or stale phrases in `src/Widget.mc`

**Checkpoint**: User Story 3 leaves invalid and unavailable phrases hidden without blocking normal workout information.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Complete target-resource verification and validate the feature against its documented requirements.

- [ ] T025 [P] Record measured package size, peak memory, and selection latency for the Edge Explore in `specs/004-on-device-llm-encouragement/research.md`
- [ ] T026 [P] Finalize target-specific build and validation steps in `specs/004-on-device-llm-encouragement/quickstart.md`
- [ ] T027 Run all quickstart scenarios and applicable Connect IQ build, unit, integration, contract, simulator, and physical-device checks described in `specs/004-on-device-llm-encouragement/quickstart.md`
- [ ] T028 Review the implementation against `specs/004-on-device-llm-encouragement/spec.md`, `plan.md`, and `.specify/memory/constitution.md`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: Complete; no dependencies.
- **Foundational (Phase 2)**: Depends on Setup. The LLM feasibility result and scope revision are complete; catalog packaging tasks T008-T010 block user-story implementation.
- **User Stories (Phase 3+)**: Depend on the packaged catalog and successful resource-load verification in T008-T010.
- **Polish (Phase 6)**: Depends on the selected user stories being complete.

### User Story Dependencies

- **User Story 1 (P1)**: Starts after Phase 2; no dependency on User Stories 2 or 3.
- **User Story 2 (P2)**: Starts after Phase 2; its manifest/resource audit and user-facing disclosure must remain consistent with the local-only implementation.
- **User Story 3 (P3)**: Starts after Phase 2; failure handling builds on the catalog and validator from User Story 1.

### Within Each User Story

- Tests are written and run before their corresponding implementation.
- Catalog loading and effort-context data precede phrase selection.
- Phrase validation precedes widget rendering.
- Tasks touching `src/Widget.mc` or `src/EncouragementCatalog.mc` are serialized when they modify the same file.

### Parallel Opportunities

- Phase 1: T003 can run with T002; T004 can run alongside SDK verification.
- User Story 1: T011 and T012 can run in parallel; T014 can proceed in parallel with T013 after the tests are in place.
- User Story 2: T018 is independent of the user-facing text and audit tasks.
- User Story 3: T021 and T022 can run in parallel before implementation.
- Polish: T025 and T026 can run in parallel.

## Parallel Example: User Story 1

```text
Task: "T011 [P] [US1] Add unit tests in tests/unit/test_catalog_selection.mc"
Task: "T012 [P] [US1] Add offline integration test in tests/integration/test_local_phrase_selection.mc"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1 and the catalog resource foundation in Phase 2.
2. Complete Phase 3 User Story 1.
3. Validate context/language matching and offline operation on the simulator and target device.
4. Stop and validate the MVP independently before adding fee-disclosure and failure-recovery work.

### Incremental Delivery

1. Complete setup and supported resource packaging.
2. Add User Story 1 as the MVP.
3. Add User Story 2 to verify the no-fee, offline product experience.
4. Add User Story 3 to harden missing, invalid, and no-match behavior.
5. Run final resource, build, and device validation.

---

## Notes

- `[P]` tasks operate on different files or independent concerns.
- `[Story]` labels map user-story tasks to the specification.
- `data-model.md` is canonical for field constraints; implementing tasks cite each constrained field explicitly.
- The Edge Explore profile remains the only target; no LLM inference or external service is in scope.
