# Implementation Plan: On-Device LLM Encouragement

**Branch**: `004-on-device-llm-encouragement` | **Date**: 2026-12-19 | **Spec**: [spec.md](./spec.md)

## Summary

Add local, context-aware encouragement generation to the Garmin Connect IQ bike-computer widget. The implementation should bundle a small, compatible model and an inference/runtime adapter in the app package, use the existing effort-context priority, validate every generated phrase before display, and suppress all output if model loading or inference is unavailable.

The plan is feasibility-gated: the public Connect IQ documentation available during planning does not establish a supported on-device LLM API or native runtime. Implementation must begin with a Connect IQ SDK feasibility spike that proves model packaging, loading, inference, memory, and submission compatibility on the supported device matrix.

## Technical Context

**Language/Version**: Monkey C with the project Connect IQ SDK; exact SDK baseline is NEEDS CLARIFICATION until the SDK spike

**Primary Dependencies**: Connect IQ supported APIs plus a bundled model/inference runtime; runtime format and available SDK integration are NEEDS CLARIFICATION

**Storage**: Read-only bundled model package resource; no personal activity history or generated-phrase history is required

**Testing**: Connect IQ simulator and on-device tests for lifecycle, model load, inference, output validation, and resource limits; exact project test harness is NEEDS CLARIFICATION

**Target Platform**: Compatible Garmin bike-computer widgets; supported device IDs and minimum SDK/API level are NEEDS CLARIFICATION

**Project Type**: Garmin Connect IQ widget with no external inference service

**Performance Goals**: 95% of eligible requests produce an accepted phrase within 5 seconds; model state changes must not block the normal widget screen

**Constraints**: Offline operation, no personal activity transmission, limited memory/storage/CPU/battery, supported display length, 60-second refresh behavior, and graceful model failure

**Scale/Scope**: One local model, one generation adapter, effort-context input, and output-safety validation

## Constitution Check

*GATE: CONDITIONAL PASS before implementation; the platform-feasibility gate must pass before substantive code.*

- I. User-Centered Encouragement: Pass. Output remains supportive and is constrained to the existing effort context.
- II. Privacy and Data Minimization: Pass. Generation can run entirely in-process; no effort, phrase, or personal payload leaves the device.
- III. Correctness and Testable Behavior: Pass in plan. Success and failure paths require focused simulator and on-device tests.
- IV. Reliable and Accessible Integration: Pass in plan. Missing/incompatible model and timeout states must have explicit fallbacks.
- V. Simplicity and Maintainability: Pass in plan. One runtime adapter and one validator should be introduced; no remote service or speculative cache.
- VI. Garmin Connect IQ Compliance: BLOCKED. Public SDK/API support for bundling and executing a small language model is not established.

**Gate decision**: Do not implement inference until a device/SDK feasibility spike proves it uses supported Connect IQ capabilities or an officially supported extension. If unsupported, the feature scope must be amended to an alternative that does not falsely claim on-device LLM generation.

## Post-Design Constitution Re-check

- User-centered output: Maintained. The model remains one generation source, with deterministic validation and no unsupported claims.
- Privacy: Maintained. The design has no external service, payload transport, or personal-data persistence.
- Testability: Maintained. Unit, integration, contract, simulator, and physical-device checks are identified.
- Reliability: Maintained. Missing, incompatible, timeout, and rejected-output states remain explicit and non-blocking.
- Simplicity: Maintained. The implementation boundaries are limited to model lifecycle, effort context, validation, and display.
- Connect IQ compliance: **Blocked until feasibility proof**. The design must not proceed to substantive implementation without a supported runtime and device matrix.

## Project Structure

### Documentation (this feature)

```text
specs/004-on-device-llm-encouragement/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
└── tasks.md
```

### Source Code (repository root)

```text
src/
├── EncouragementModel.mc
├── EncouragementValidator.mc
├── EffortContext.mc
└── Widget.mc

tests/
├── unit/
├── integration/
└── contract/
```

**Structure Decision**: A small Connect IQ widget source tree is preferred. The feature should add a model lifecycle adapter and validator only; it should not introduce a server, remote inference client, or persistent personal-data storage.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| Connect IQ on-device LLM support is unconfirmed | The feature cannot be implemented safely or compliantly until runtime support is proven | A remote service violates the specification; a static phrase set is not LLM generation |
