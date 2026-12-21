# Feature Specification: Offline Contextual Encouragement

**Feature Branch**: `[004-on-device-llm-encouragement]`

**Created**: 2026-12-13

**Status**: Draft

**Input**: User decision: keep the Garmin Edge Explore and replace local LLM generation with prewritten offline phrases.

## Clarifications

### Session 2026-12-20

- Q: Which threshold values define the low, standard, and high effort profiles? → A: low requires 3% slope, 20 km/h, and 120 seconds; standard requires 5% slope, 25 km/h, and 60 seconds; high requires 8% slope, 30 km/h, and 30 seconds.
- Q: Over which period should average speed be calculated? → A: Use the average speed for the entire current ride; no shorter moving window should be used.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Receive Contextual Encouragement Offline (Priority: P1)

A cyclist receives a short, supportive phrase selected from a phrase library packaged with the Garmin bike-computer application. The phrase is selected locally for the current eligible effort and resolved catalog language: French for a French system language and English otherwise.

**Why this priority**: Immediate, context-appropriate encouragement is the defining user benefit, and it must work without network access.

**Independent Test**: Disable network access, trigger an eligible high-effort context, and verify that a suitable packaged phrase in the resolved catalog language appears without interrupting workout information.

**Acceptance Scenarios**:

1. **Given** a compatible bike computer has the application installed and high effort is detected, **When** an encouragement is due, **Then** a matching prewritten phrase is selected from the on-device library.
2. **Given** the bike computer has no internet connection, **When** a phrase is selected, **Then** the feature remains available without contacting an external service.
3. **Given** a phrase is displayed, **When** it is checked, **Then** it matches the resolved catalog language and eligible effort context and fits the supported display length.
4. **Given** high effort remains eligible, **When** a phrase has been displayed for 10 seconds and then hidden for 60 seconds, **Then** the next matching phrase may appear without repeating the immediately preceding phrase when another matching phrase is available.
5. **Given** multiple valid phrases match the first eligible effort context, **When** the first phrase is selected after app startup, **Then** selection is pseudo-random rather than fixed to the first catalog entry.

### User Story 2 - Use the Feature Without Usage Fees (Priority: P2)

A cyclist uses the offline phrase library without a subscription, per-request charge, or paid service.

**Why this priority**: The user requires the encouragement feature to be free and independent of a service.

**Independent Test**: Review the packaged feature and its operating behavior to ensure that no paid service, subscription, or network access is required.

**Acceptance Scenarios**:

1. **Given** the application is installed on a supported device, **When** the cyclist receives an encouragement, **Then** no paid service or subscription is required.
2. **Given** network access is unavailable, **When** the cyclist enters a high-effort period, **Then** phrase selection does not depend on a remote service.

### User Story 3 - Continue Safely When No Phrase Is Available (Priority: P3)

A cyclist has a language other than English or French, a missing or invalid phrase library, or no phrase matching the current effort. The widget uses the English catalog for other system languages, avoids showing unsuitable text, and remains unobtrusive when a phrase cannot be selected.

**Why this priority**: A graceful empty state protects the rider from confusing output and preserves limited attention during a ride.

**Independent Test**: Simulate an unavailable or invalid library, an unsupported system language, and a context with no matching phrase; verify English fallback for unsupported system languages, no unsuitable text, and continued access to normal workout information.

**Acceptance Scenarios**:

1. **Given** the phrase library cannot be loaded or is incompatible, **When** encouragement is requested, **Then** no phrase is displayed and the widget remains usable.
2. **Given** the device language is neither English nor French, **When** encouragement is requested, **Then** the application selects an English phrase for the current effort context when available.
3. **Given** no phrase is available for the resolved catalog language and current effort context, **When** encouragement is requested, **Then** the application does not substitute a phrase from an unrelated context.
4. **Given** a phrase is empty, too long, malformed, or fails the supportive-content requirements, **When** it is evaluated for display, **Then** it is rejected rather than shown.
5. **Given** a later request has a valid matching phrase available, **When** it becomes due, **Then** the widget can resume displaying local encouragement.

### Edge Cases

- What happens when the configured system language has no packaged phrase catalog?
- What happens when no phrase matches the selected high-effort context?
- How does the widget behave if the library is missing, corrupted, or incompatible?
- What happens when a phrase is empty, too long for the display, or malformed?
- How does the application handle prewritten text that contains unsupported health, performance, or medical claims?
- What happens when high effort ends while an encouragement is due?
- How does the widget avoid repeating phrases when a context has a small catalog?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The application MUST include a curated library of prewritten encouragement phrases as local application resources; it MUST NOT require or claim language-model generation.
- **FR-002**: The application MUST select a phrase on the bike computer using the current eligible effort context and the resolved catalog language.
- **FR-003**: The application MUST select or display encouragement only during eligible high-intensity efforts, in accordance with the contextual effort requirements.
- **FR-004**: A displayed phrase MUST match the resolved catalog language, the selected effort context, and the supported display length.
- **FR-005**: The application MUST use only local resources and MUST NOT require an internet connection, external inference service, subscription, or per-request fee.
- **FR-006**: The application MUST reject empty, malformed, over-limit, wrong-language, or context-mismatched phrases before display.
- **FR-007**: Every packaged phrase MUST be supportive and MUST NOT contain unsupported medical, health, or performance claims, shaming, or fear-based language.
- **FR-008**: If the phrase library is unavailable or no valid matching phrase exists, the application MUST NOT display an unsuitable or unrelated phrase.
- **FR-009**: The application MUST remain usable and preserve the rider's ability to view other workout information when encouragement is unavailable.
- **FR-010**: The phrase library and selection MUST respect the supported device's available memory, storage, processing, and battery constraints.
- **FR-011**: The application MUST NOT send effort measurements, selected phrases, or other personal activity data to an external service.
- **FR-012**: The application MUST make clear to users that encouragement uses prewritten phrases stored locally and does not require a paid service.
- **FR-013**: While high effort remains eligible, the application MUST display each phrase for no more than 10 seconds, begin a 60-second cooldown when that phrase is hidden, and MUST avoid immediately repeating a phrase when another valid phrase is available.
- **FR-014**: Effort eligibility MUST be derived only from bike-computer data: slope percentage, current speed, average speed, or sustained effort duration.
- **FR-015**: Heart-rate data MUST NOT trigger, select, validate, or prioritize encouragement.
- **FR-016**: Effort thresholds MUST support low, standard, and high predefined profiles plus a custom profile. The low profile MUST use a 3% slope threshold, 20 km/h, and 120 seconds; standard MUST use 5%, 25 km/h, and 60 seconds; high MUST use 8%, 30 km/h, and 30 seconds.
- **FR-017**: Configurable sustained-effort duration MUST support 30, 60, and 120 seconds.
- **FR-018**: Configurable slope presets MUST include 3%, 5%, and 8%, with custom values restricted to 0% through 100%.
- **FR-019**: Configurable current-speed and average-speed thresholds MUST use the bike-computer configured speed unit and positive values. Predefined profile values of 20, 25, and 30 km/h MUST be converted to the configured unit before use. Average speed MUST be the bike-computer value for the entire current ride, without a shorter moving window.
- **FR-020**: Effort threshold settings MUST be stored locally and remain available offline without an account or network service.
- **FR-021**: Threshold settings SHOULD be editable only while stopped or outside active workout mode.
- **FR-022**: The application MUST select a pseudo-random phrase from the valid entries matching the resolved catalog language and effort context, so the first phrase is not fixed to catalog order. It MUST avoid the immediately preceding phrase when another valid match exists.
- **FR-023**: The application MUST use the French catalog only when the device system language is French, and MUST use the English catalog for English and all other system languages.

### Key Entities *(include if feature involves data)*

- **Phrase Catalog**: The versioned, read-only collection of curated phrases packaged with the application, indexed by language and effort context.
- **Effort Context**: Current eligible high-intensity effort information used to choose the relevant phrase group.
- **Selected Encouragement**: A prewritten phrase checked for language, context, content, and display constraints before presentation.
- **Selection State**: Whether the catalog is ready, unavailable, incompatible, has no matching phrase, or has produced an accepted/rejected selection.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In 100% of tested no-network scenarios on the supported device, phrase selection works without contacting an external service.
- **SC-002**: At least 95% of eligible requests with a matching catalog entry display an acceptable phrase within 2 seconds.
- **SC-003**: 100% of displayed phrases match the resolved catalog language, selected effort context, and supported display length.
- **SC-004**: 100% of tested missing-library, no-match, or invalid-phrase scenarios avoid displaying unsuitable text while preserving access to workout information; unsupported system languages use English phrases when a matching context entry exists.
- **SC-005**: Users can use the feature without a subscription, per-request charge, or paid service.
- **SC-006**: The phrase catalog and selection remain within the supported device memory and package constraints.

## Documentation Impact

- The README MUST reflect the supported Edge Explore target, catalog languages and contexts, offline behavior, setup commands, and validation scenarios.
- Changes to the SDK, target device, catalog schema/size, supported languages, effort contexts, or build/test workflow MUST update `README.md`, this specification, and the related design artifacts together.
- A README/specification change is complete only when `.specify/scripts/bash/check-readme-sync.sh` passes.

## Assumptions

- The supported target remains the Garmin Edge Explore (2018 generation), Connect IQ device ID `edgeexplore`, API level 3.1 / Connect IQ 3.1.3.
- Current speed and average speed may provide the `SPEED` context; slope percentage may provide `SLOPE`; sustained effort duration may provide `EFFORT_TIME`.
- The implementation MUST NOT depend on or infer a heart-rate source.
- The default effort profile is `standard`; its defaults are 60 seconds of sustained effort, 5% slope, and 25 km/h for both current-speed and whole-ride average-speed thresholds.
- Threshold preferences are local application properties and are not transmitted or persisted as personal activity history. Average-speed eligibility uses the whole-ride average supplied by the bike computer.
- Phrases are included in the application package as static local resources; phrase selection is pseudo-random among valid exact matches and does not involve inference.
- The French catalog is selected only for a French system language. English is the default catalog for English and all other system languages.
- The contextual effort specification defines eligibility, context priority, and refresh interval.
- Catalog entries are reviewed as supportive content before packaging and checked at runtime for structural, language, context, and display constraints.
- If acceptable local selection is unavailable, the widget remains unobtrusive and does not substitute remotely generated text.
- Phrase choice is pseudo-random within exact valid resolved-language/context matches; effort eligibility, context priority, and phrase validation remain rule-based.
