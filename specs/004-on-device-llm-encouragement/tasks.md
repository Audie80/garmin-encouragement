# Tasks: On-Device LLM Encouragement

**Input**: Design documents from `/specs/004-on-device-llm-encouragement/`

**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [contracts/generation-adapter.md](./contracts/generation-adapter.md), [quickstart.md](./quickstart.md)

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Establish the Connect IQ project and validation environment.

- [X] T001 Verify the official Connect IQ SDK is installed and usable from the repository root per `specs/004-on-device-llm-encouragement/quickstart.md`
- [X] T002 Create the feature source structure in `src/`, including `EncouragementModel.mc`, `EncouragementValidator.mc`, `EffortContext.mc`, and `Widget.mc`
- [X] T003 [P] Create the test structure in `tests/unit/`, `tests/integration/`, and `tests/contract/`
- [X] T004 [P] Pin the SDK baseline and supported bike-computer target matrix in `specs/004-on-device-llm-encouragement/research.md`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Prove the Connect IQ runtime can support local LLM generation before any story implementation.

**CRITICAL**: No substantive user-story implementation may begin until the feasibility gate passes.

- [ ] T005 Confirm official SDK support for a bundled model artifact and local inference API, and record the evidence in `specs/004-on-device-llm-encouragement/research.md`
- [ ] T006 Create a minimal model-package feasibility build in `src/` and the Connect IQ resource configuration
- [ ] T007 Build and install the feasibility package on a supported simulator and narrowest supported physical bike computer
- [ ] T008 Measure package size, peak memory, storage use, load latency, generation latency, battery impact, and 5-second deadline compliance; document results in `specs/004-on-device-llm-encouragement/research.md`
- [ ] T009 Stop at this gate and report a specification change if the runtime is unsupported, incompatible, non-simulatable, or unsuitable for app submission
- [ ] T010 [P] Implement the Local Language Model lifecycle fields, including `data-model.md` `LocalLanguageModel.status` and `LocalLanguageModel.formatVersion`, in `src/EncouragementModel.mc`
- [ ] T011 [P] Implement effort eligibility fields and priority context for `data-model.md` `EffortContext.heartRateEligible`, `EffortContext.slopeEligible`, `EffortContext.speedEligible`, `EffortContext.priorityContext`, and `EffortContext.capturedAt` in `src/EffortContext.mc`
- [ ] T012 [P] Implement the generation request fields from `data-model.md`, including `GenerationRequest.effortContext`, `GenerationRequest.language`, `GenerationRequest.displayLimit`, `GenerationRequest.startedAt`, and `GenerationRequest.requestId`, in `src/EncouragementModel.mc`
- [ ] T013 [P] Implement untrusted-output types for `data-model.md` `GeneratedEncouragement.text`, `GeneratedEncouragement.normalizedText`, `GeneratedEncouragement.language`, `GeneratedEncouragement.validationResult`, and `GeneratedEncouragement.generatedAt` in `src/EncouragementValidator.mc`
- [ ] T014 [P] Implement the lifecycle transitions for `data-model.md` `GenerationState.status`, `GenerationState.lastError`, `GenerationState.lastAttemptAt`, and `GenerationState.retryAllowedAt` in `src/EncouragementModel.mc`
- [ ] T015 [P] Implement the internal Initialize, Generate, and Recover contract in `src/EncouragementModel.mc` according to `specs/004-on-device-llm-encouragement/contracts/generation-adapter.md`
- [ ] T016 [P] Configure focused unit, integration, and contract test entry points in `tests/unit/`, `tests/integration/`, and `tests/contract/`

**Checkpoint**: Platform feasibility is proven, and shared model, effort, validation, and adapter foundations are ready.

---

## Phase 3: User Story 1 - Generate Encouragement on the Bike Computer (Priority: P1) MVP

**Goal**: Generate and display a short, contextual, language-matched encouragement locally with no network dependency.

**Independent Test**: Disable network access, trigger an eligible high-effort context, and verify that a supported bike computer generates and displays an accepted local phrase within 5 seconds.

### Tests for User Story 1

- [ ] T017 [P] [US1] Add an adapter contract test in `tests/contract/test_generation_adapter.mc` for Initialize, Generate, and Recover return states
- [ ] T018 [P] [US1] Add a no-network integration test in `tests/integration/test_local_generation.mc` that verifies generation uses no external service
- [ ] T019 [P] [US1] Add a unit test in `tests/unit/test_generation_context.mc` for effort priority and 5-second context behavior
- [ ] T020 [P] [US1] Add a unit test in `tests/unit/test_generation_timing.mc` for 5-second request completion and high-effort cancellation

### Implementation for User Story 1

- [ ] T021 [US1] Implement local model loading and generation in `src/EncouragementModel.mc` without network or paired-phone inference
- [ ] T022 [US1] Wire current eligible effort context into local generation prompts in `src/EffortContext.mc` and `src/EncouragementModel.mc`
- [ ] T023 [US1] Apply the configured bike-computer language and display limit to generation in `src/EncouragementModel.mc`
- [ ] T024 [US1] Add accepted-phrase-only rendering and 60-second refresh behavior in `src/Widget.mc`

**Checkpoint**: User Story 1 works independently with network disabled and produces only accepted local generation.

---

## Phase 4: User Story 2 - Use the Feature Without Usage Fees (Priority: P2)

**Goal**: Ensure the bundled local model requires no subscription, per-request charge, or remote inference dependency.

**Independent Test**: Review the bundle and operating behavior, then verify that generation succeeds offline without any paid-service configuration or network request.

### Tests for User Story 2

- [ ] T025 [P] [US2] Add a contract test in `tests/contract/test_free_local_use.mc` proving no paid-service or subscription dependency is referenced
- [ ] T026 [P] [US2] Add an offline integration test in `tests/integration/test_offline_generation.mc` that repeats local generation with network access disabled

### Implementation for User Story 2

- [ ] T027 [US2] Package the candidate model as a read-only application resource using the supported Connect IQ resource mechanism
- [ ] T028 [US2] Add local-generation and no-paid-service user-facing text to `src/Widget.mc` and the app resource files
- [ ] T029 [US2] Audit `src/` and app resources for remote inference URLs, credentials, and external activity-data transmission

**Checkpoint**: User Story 2 works independently and demonstrates offline, no-fee local generation.

---

## Phase 5: User Story 3 - Continue Safely When Generation Is Unavailable (Priority: P3)

**Goal**: Hide invalid or unsuitable model output and keep the widget usable when loading or generation fails.

**Independent Test**: Simulate missing, corrupt, incompatible, timeout, empty, over-limit, wrong-language, and unsuitable model results, then verify no invalid text is displayed and the widget recovers.

### Tests for User Story 3

- [ ] T030 [P] [US3] Add validator unit tests in `tests/unit/test_encouragement_validator.mc` for `data-model.md` `GeneratedEncouragement.validationResult` rejection values
- [ ] T031 [P] [US3] Add missing-model and incompatible-model tests in `tests/unit/test_model_state.mc` for `data-model.md` `LocalLanguageModel.status`
- [ ] T032 [P] [US3] Add timeout and effort-end cancellation tests in `tests/integration/test_generation_failure.mc`
- [ ] T033 [P] [US3] Add recovery tests in `tests/integration/test_generation_recovery.mc` for `data-model.md` `GenerationState.status`

### Implementation for User Story 3

- [ ] T034 [US3] Implement deterministic language, display-length, and prohibited-content validation in `src/EncouragementValidator.mc`
- [ ] T035 [US3] Implement missing, corrupt, incompatible, unavailable, timeout, and rejected-output handling in `src/EncouragementModel.mc`
- [ ] T036 [US3] Implement unobtrusive fallback and preserve normal workout rendering in `src/Widget.mc`
- [ ] T037 [US3] Implement cooldown and recovery retries for `data-model.md` `GenerationState.retryAllowedAt` in `src/EncouragementModel.mc`

**Checkpoint**: All user stories are independently testable, and invalid or unavailable generation never reaches the display.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Complete final resource, performance, documentation, and submission checks.

- [ ] T038 [P] Add model lifecycle, privacy, and failure-state documentation to `specs/004-on-device-llm-encouragement/quickstart.md`
- [ ] T039 [P] Add a device matrix and measured resource budget to `specs/004-on-device-llm-encouragement/research.md`
- [ ] T040 Run the complete quickstart validation scenarios in `specs/004-on-device-llm-encouragement/quickstart.md`
- [ ] T041 Run all applicable Connect IQ build, lint, unit, integration, contract, simulator, and physical-device checks
- [ ] T042 Review the final implementation against `specs/004-on-device-llm-encouragement/spec.md` and `.specify/memory/constitution.md`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies; can start immediately.
- **Foundational (Phase 2)**: Depends on Setup completion and contains the mandatory Connect IQ feasibility gate.
- **User Stories (Phase 3+)**: Depend on the feasibility gate and foundational implementation.
- **Polish (Phase 6)**: Depends on all selected user stories being complete.

### User Story Dependencies

- **User Story 1 (P1)**: Starts after Phase 2; no dependency on User Stories 2 or 3.
- **User Story 2 (P2)**: Starts after the local adapter and bundle mechanism are established in Phase 2.
- **User Story 3 (P3)**: Starts after the model lifecycle and validator foundations are established in Phase 2.

### Within Each User Story

- Tests must be written and verified to fail before implementation.
- Contract and state models precede services and rendering.
- Core generation precedes widget integration.
- Recovery and fallback depend on the lifecycle and validator foundations.

---

## Parallel Opportunities

- Phase 1: T003 can run with T002, and T004 can run with SDK verification.
- Phase 2: T010-T016 can proceed in parallel after the T005-T009 feasibility gate passes.
- User Story 1: T017-T020 tests can run in parallel.
- User Story 2: T025-T026 tests can run in parallel.
- User Story 3: T030-T033 tests can run in parallel.
- Different user stories may proceed in parallel after Phase 2, but each still depends on the platform gate.

## Parallel Example: User Story 1

```text
Task: "T017 [P] [US1] Add adapter contract test in tests/contract/test_generation_adapter.mc"
Task: "T018 [P] [US1] Add no-network integration test in tests/integration/test_local_generation.mc"
Task: "T019 [P] [US1] Add effort-context unit test in tests/unit/test_generation_context.mc"
Task: "T020 [P] [US1] Add generation timing unit test in tests/unit/test_generation_timing.mc"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1 setup.
2. Complete and pass the Phase 2 feasibility gate.
3. Complete Phase 3 User Story 1.
4. Stop and validate no-network local generation independently.
5. Only proceed to usage-fee and failure-recovery stories after the MVP passes.

### Incremental Delivery

1. Complete setup and the feasibility gate.
2. Add User Story 1 as the MVP.
3. Add User Story 2 to confirm free, offline use.
4. Add User Story 3 to harden failure handling.
5. Run final cross-cutting validation.

---

## Notes

- `[P]` tasks operate on different files or independent concerns.
- `[Story]` labels are used only for user-story phases.
- The feasibility gate is intentionally blocking because remote or paired-phone generation would violate the specification.
- `data-model.md` field constraints are cited at the implementing task that introduces each constrained field or state.
