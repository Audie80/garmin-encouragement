# Feature Specification: Contextual Effort Encouragement

**Feature Branch**: `[002-contextual-effort-encouragement]`

**Created**: 2026-12-13

**Status**: Draft

**Input**: User description: "The encouraging sentences must be displayed according to the context of the cyclist's effort. The context can vary with the road's slope percentage, current or average cycling speed, and sustained effort duration. These factors must come from bike-computer data. Heart rate must not be used to trigger encouragement."

## Clarifications

### Session 2026-12-13

- Q: How long should one encouragement stay visible? → A: Refresh on interval: hide briefly and show a different phrase periodically
- Q: When multiple signals indicate high effort, which phrase context should be displayed? → A: Effort-time priority, then slope, then speed
- Q: How long may a sensor reading be reused before it is considered stale? → A: 5 seconds
- Q: How should encouragement rotate while high effort continues? → A: Show each phrase for 10 seconds, then wait 60 seconds from its removal before showing another.
- Q: How should the cyclist configure effort thresholds? → A: Use a predefined intensity profile or custom local settings for duration, slope, speed, and average speed

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Receive Encouragement during High Effort (Priority: P1)

While cycling, the cyclist encounters a period of high effort. The widget recognizes the high-intensity context and promptly shows encouragement that fits that effort.

**Why this priority**: Contextually relevant encouragement is the primary purpose of this feature.

**Independent Test**: Reproduce each supported high-effort signal independently and verify that encouragement appears for every detected high-effort state.

**Acceptance Scenarios**:

1. **Given** the cyclist is riding and a high-effort signal is detected, **When** the widget evaluates the current effort context, **Then** it displays a short encouragement phrase.
2. **Given** an encouragement is displayed, **When** the cyclist's effort returns to a normal range, **Then** the encouragement is removed from the screen.

---

### User Story 2 - Recognize Steep Roads (Priority: P2)

A cyclist climbs a road with a steep slope. The widget recognizes that the sustained slope indicates high effort and provides encouraging wording for the climb.

**Why this priority**: Road gradient is one of the explicit effort signals and commonly correlates with demanding cycling.

**Independent Test**: Provide a high slope reading for the configured observation period and verify that a high-effort encouragement is selected.

**Acceptance Scenarios**:

1. **Given** the road slope reaches the configured high-slope threshold for the configured period, **When** the widget evaluates effort, **Then** it selects climb-oriented encouragement.
2. **Given** the road is descending or near level, **When** no high-effort signal is detected, **Then** the widget does not force climb-oriented encouragement.

---

### User Story 3 - Recognize Sudden Speed or Effort-Duration Conditions (Priority: P3)

A cyclist briefly increases speed or sustains a high-effort period for the configured duration. The widget recognizes that short-term exertion from bike-computer data and provides encouragement without waiting for a full workout summary.

**Why this priority**: Short-term speed and effort-duration changes provide immediate context for encouragement without using heart-rate data.

**Independent Test**: Present elevated current or average speed and sustained effort duration in separate test scenarios for the configured short periods and verify that encouragement is triggered.

**Acceptance Scenarios**:

1. **Given** sustained high cycling speed or average speed is detected for the configured short period, **When** the effort context is evaluated, **Then** encouragement appears promptly.
2. **Given** sustained effort duration reaches the configured high-effort threshold, **When** the effort context is evaluated, **Then** encouragement appears promptly.
3. **Given** multiple bike-computer signals indicate high effort, **When** the widget selects encouragement, **Then** it prioritizes effort time, followed by slope, then speed.

---

### Edge Cases

- What happens when sensor or context data is unavailable or stale?
- How does the widget respond when slope, speed, average-speed, and effort-duration signals disagree?
- How does the widget avoid repeated encouragement while an effort remains continuously high?
- What happens when multiple high-effort periods occur close together?
- How does the widget handle a return to normal effort after a high-effort period?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The widget MUST evaluate road slope percentage, current or average cycling speed, and sustained effort duration as distinct effort-context signals sourced from the bike computer.
- **FR-002**: The widget MUST classify effort as high intensity only when a supported bike-computer signal indicates high slope, high short-term speed or average speed, or sustained effort duration at the configured threshold.
- **FR-002a**: When multiple bike-computer signals indicate high effort, the widget MUST select the encouragement context in this priority order: effort time, slope, then speed.
- **FR-003**: The widget MUST identify high slope effort when the road slope meets the selected 3%, 5%, or 8% preset, or the validated custom slope threshold, continuously for the configured observation period.
- **FR-004**: The widget MUST identify high short-term speed effort when current or average speed remains above the configured positive threshold for at least the selected sustained-effort duration of 30, 60, or 120 seconds.
- **FR-005**: The widget MUST identify high effort duration when the bike-computer effort timer reaches the configured sustained-effort duration while the measured slope or speed remains above its configured threshold.
- **FR-006**: The widget MUST display an encouragement phrase only when high effort is detected and MUST not display encouragement continuously.
- **FR-007**: High-effort encouragement MUST follow the bike-computer language configured in the system settings.
- **FR-008**: While high effort remains eligible, the widget MUST display each encouragement phrase for no more than 10 seconds, then remain without a phrase for at least 60 seconds before showing another. The 60-second delay MUST begin when the previous phrase is hidden.
- **FR-009**: The widget MUST hide encouragement and reset its display and cooldown timers promptly when high-effort signals are no longer present.
- **FR-010**: The widget MUST not infer a high-effort state from unavailable, invalid, or sensor data older than 5 seconds.
- **FR-011**: The widget MUST not display encouragement if the slope, speed, average-speed, or effort-duration signal is unavailable and no valid high-effort state is detected.
- **FR-014**: The widget MUST NOT use heart rate or other non-bike-computer measurements to determine, trigger, or prioritize effort encouragement.
- **FR-015**: The widget MUST provide predefined effort profiles: low, standard, and high sensitivity.
- **FR-016**: The widget MUST allow custom configuration of minimum sustained-effort duration, high-slope threshold, high current-speed threshold, and high average-speed threshold.
- **FR-017**: Sustained-effort duration choices MUST include 30, 60, and 120 seconds.
- **FR-018**: High-slope presets MUST include 3%, 5%, and 8%; custom slope values MUST remain within 0% and 100%.
- **FR-019**: Speed and average-speed thresholds MUST be expressed in the bike-computer configured speed unit and MUST have valid positive values.
- **FR-020**: Effort threshold settings MUST be stored locally on the bike computer and MUST NOT require an account or network connection.
- **FR-021**: Threshold settings SHOULD only be editable while the cyclist is stopped or the app is not in active workout mode.
- **FR-012**: Encouragement text MUST remain supportive and MUST NOT claim unsupported performance, health, or medical conclusions.

### Key Entities *(include if feature involves data)*

- **Effort Context**: The current assessment of slope percentage, current or average speed, effort duration, and whether high effort is detected.
- **Effort Signal**: An observed bike-computer slope, speed, average-speed, or effort-duration measurement with a timestamp and validity state.
- **Effort Threshold Profile**: Local settings defining sensitivity, minimum sustained-effort duration, high-slope threshold, high current-speed threshold, and high average-speed threshold.
- **Encouragement Phrase**: Short text associated with a context such as climbing, fast effort, or sustained effort duration.
- **Ride State**: Whether the cyclist is in an active workout and which display mode is appropriate.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: High-effort encouragement is triggered within 10 seconds of the configured effort condition being sustained.
- **SC-002**: Every phrase is hidden within 10 seconds, and no new phrase appears until at least 60 seconds after the previous phrase was hidden while effort remains continuously high.
- **SC-003**: In testing, at least 95% of valid high-effort scenarios trigger the appropriate encouragement.
- **SC-004**: In testing, at least 95% of invalid, unavailable, or stale sensor scenarios do not trigger high-effort encouragement.
- **SC-005**: In testing, 100% of normal-effort periods show no encouragement phrase.

## Assumptions

- Slope, current speed, average speed, and effort-duration observations may arrive at different times and must be evaluated against their latest valid bike-computer values.
- Slope, speed, average-speed, and effort-duration thresholds use configured bike-computer values rather than fixed or assumed cyclist physiology thresholds.
- The default profile is `standard`, with 60 seconds of sustained effort, 5% slope, and 25 km/h for the speed threshold.
- `low`, `standard`, `high`, and `custom` profiles are available; low uses 3% / 20 km/h / 120 seconds, standard uses 5% / 25 km/h / 60 seconds, and high uses 8% / 30 km/h / 30 seconds.
- Average speed uses the bike-computer value for the entire current ride; no shorter moving window is used.
- Effort threshold settings are stored locally and may be edited while stopped or outside active workout mode.
- Encouragement is intentionally dormant outside high-effort periods and is not a constant widget message.
- Available sensor data is used only for real-time effort context and is not retained for a personal history unless required by a later feature.
- The bike-computer supplies or exposes current road slope percentage, cycling speed, average speed, and effort duration through supported platform capabilities.
- Heart-rate readings and any other non-bike-computer measurements are outside scope and must not influence effort eligibility.
- A short observation period is intended to mean a brief, rolling time window rather than the full workout duration.

