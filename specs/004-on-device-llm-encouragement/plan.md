# Implementation Plan: Offline Contextual Encouragement

**Branch**: `004-on-device-llm-encouragement` | **Date**: 2026-12-19 | **Spec**: [spec.md](./spec.md)

## Summary

Add a local, context-aware phrase catalog to the Garmin Connect IQ widget. The app packages reviewed, prewritten encouragement phrases and selects a matching phrase using the current effort context and resolved catalog language: French only for a French system language, English otherwise. It performs no language-model inference and requires no network or paid service.

The original LLM feasibility investigation is complete: the official Connect IQ SDK 9.3.1 does not document an on-device LLM runtime, while static JSON resources are supported on the target API profile. The implementation therefore uses the supported static-resource mechanism and verifies package, memory, and selection performance on the Edge Explore.

## Technical Context

**Language/Version**: Monkey C with Connect IQ SDK 9.3.1

**Primary Dependencies**: Connect IQ supported APIs and static `jsonData` application resources; no inference runtime or external service

**Storage**: Read-only packaged phrase catalog; no personal activity history or phrase history is persisted

**Testing**: Connect IQ compiler, simulator, focused unit tests for selection/validation, and on-device checks for target resource constraints

**Target Platform**: Garmin Edge Explore (hardware part number 010-02029-00), Connect IQ device ID `edgeexplore`, API level 3.1 / Connect IQ 3.1.3

**Project Type**: Garmin Connect IQ widget with a local phrase catalog

**Performance Goals**: At least 95% of eligible requests with a matching phrase display an accepted result within 2 seconds; selection must not block normal widget drawing

**Constraints**: Offline operation, no personal activity transmission, limited memory/storage/CPU/battery, supported display length, resolved catalog language (French for French system settings and English otherwise), contextual eligibility, 10-second phrase display followed by a 60-second cooldown starting when the phrase is hidden, and locally stored configurable effort profiles. Eligible effort signals are bike-computer slope percentage, current or average speed, and effort duration only; heart rate is excluded.

**Scale/Scope**: One packaged phrase catalog, one pseudo-random selector constrained by exact language/context matches, effort-context input, and phrase validation before display

## Constitution Check

*GATE: PASS before implementation, subject to normal target-device verification.*

- I. User-Centered Encouragement: Pass. Phrases are curated, context-matched, and constrained to supportive content.
- II. Privacy and Data Minimization: Pass. The catalog is static; activity context remains local and is not persisted.
- III. Correctness and Testable Behavior: Pass in plan. Focused tests cover selection, validation, no-match, and failure paths.
- IV. Reliable and Accessible Integration: Pass. Missing or invalid catalog entries result in no phrase and leave the workout screen usable; unsupported system languages resolve to the English catalog.
- V. Simplicity and Maintainability: Pass. A static catalog and lightweight pseudo-random selection replace an unsupported inference dependency.
- VI. Garmin Connect IQ Compliance: Pass in design. The target uses documented Connect IQ APIs and static JSON resources available at API level 3.1.

## Post-Design Constitution Re-check

- User-centered output: Maintained through curated phrase review and context matching.
- Privacy: Maintained; no remote service, transmission, or personal-data persistence.
- Testability: Focused unit and device scenarios are specified.
- Reliability: Missing, incompatible, invalid, and no-match states remain explicit and non-blocking.
- Simplicity: No model runtime, inference adapter, or network client is introduced.
- Connect IQ compliance: The implementation uses documented resource loading and is verified against the declared Edge Explore profile.

## Project Structure

### Documentation (this feature)

The README, feature specification, quickstart, data model, and task list must describe the same supported target, catalog languages, contexts, build workflow, and validation limits. Any change to these facts requires updating every affected artifact and running `.specify/scripts/bash/check-readme-sync.sh`.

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
manifest.xml
monkey.jungle
src/
├── EncouragementApp.mc
├── EncouragementCatalog.mc
├── EncouragementValidator.mc
├── EffortContext.mc
└── Widget.mc

resources/
├── drawables/
│   ├── drawables.xml
│   └── launcher_icon.svg
├── jsonData/
│   ├── jsonResources.xml
│   └── phrase-catalog.json
└── strings/
    └── strings.xml

tests/
├── unit/
├── integration/
└── contract/
```

**Structure Decision**: Keep the small widget source tree. Replace the empty model module with a catalog selector; keep validation, effort-context, and widget boundaries. Use the SDK project descriptor `monkey.jungle`, declare the manifest entry point, and register the read-only `jsonData` resource in `resources/jsonData/jsonResources.xml`; store the phrase catalog in `resources/jsonData/phrase-catalog.json`. Do not add a server, remote inference client, or persistent personal-data storage.
