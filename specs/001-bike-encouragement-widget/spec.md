# Feature Specification: Garmin Bike Encouragement Widget

**Feature Branch**: `[001-bike-encouragement-widget]`

**Created**: 2026-12-13

**Status**: Draft

**Input**: User description: "The app is a Garmin bike computer widget. This widget displays on the bike computer screen short phrases of encouragement, which the cyclist can read during their workout."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - View Encouragement During a Ride (Priority: P1)

A cyclist opens the widget while a workout is active and sees a short, positive phrase on the bike computer screen. The phrase remains readable while the cyclist focuses on riding.

**Why this priority**: This is the core value of the widget and must work as an independently useful feature.

**Independent Test**: Start a ride with the widget visible and verify that readable encouragement appears without requiring any other feature.

**Acceptance Scenarios**:

1. **Given** the bike computer is showing an active cycling workout, **When** the cyclist opens the encouragement widget, **Then** one short encouragement phrase is visible on the screen.
2. **Given** the widget is open during a ride, **When** an encouragement appears, **Then** it remains visible for no more than 10 seconds and is unobstructed.

---

### User Story 2 - Receive Fresh Encouragement (Priority: P2)

A cyclist keeps the widget open through a longer ride and sees different encouragement phrases so the display feels varied rather than repetitive.

**Why this priority**: Rotating phrases improve continued engagement during workouts after the initial view.

**Independent Test**: Keep the widget open through multiple refresh intervals and verify that the displayed phrase changes.

**Acceptance Scenarios**:

1. **Given** the widget is open, **When** a phrase has been hidden for 60 seconds and high effort remains eligible, **Then** a different encouragement phrase appears.
2. **Given** several phrases are available, **When** a rotation occurs, **Then** the widget does not repeat the immediately previous phrase.

---

### User Story 3 - Understand an Unavailable Widget State (Priority: P3)

A cyclist opens or observes the widget when encouragement is temporarily unavailable. The screen communicates this clearly instead of appearing broken or blank.

**Why this priority**: A visible fallback preserves trust and prevents a confusing error state during a workout.

**Independent Test**: Start the widget without any available encouragement data and verify that a concise fallback state is displayed.

**Acceptance Scenarios**:

1. **Given** no encouragement phrase is available, **When** the widget opens, **Then** the screen shows a brief neutral fallback message.
2. **Given** a fallback message is shown, **When** encouragement becomes available again, **Then** the widget replaces the fallback with a normal encouragement phrase.

---

### Edge Cases

- What happens when a phrase is too long for the available bike-computer display area?
- How does the widget behave if encouragement data is unavailable at startup or becomes unavailable during a ride?
- What happens if the workout ends or moves out of the active riding state?
- How does the widget handle rapid screen refreshes or repeated widget openings?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The widget MUST display short, positive encouragement phrases during an active cycling workout.
- **FR-002**: Each phrase MUST fit within the supported bike-computer display area without clipping or overlapping other content.
- **FR-003**: The widget MUST remain usable while the cyclist is riding and MUST NOT require text entry or other distracting interactions.
- **FR-004**: The widget MUST support phrase rotation so the displayed encouragement can change over time.
- **FR-005**: Consecutive rotations MUST not repeat the immediately previous encouragement phrase.
- **FR-006**: The widget MUST show a concise fallback message when an encouragement phrase is unavailable.
- **FR-007**: The widget MUST return to normal encouragement automatically when phrase availability is restored.
- **FR-008**: Encouragement content MUST be supportive and MUST NOT make unsupported health, performance, or medical claims.
- **FR-009**: The widget MUST avoid displaying sensitive user information or credentials.
- **FR-010**: The widget MUST hide each encouragement phrase after 10 seconds and MUST NOT present an expired phrase as current.
- **FR-011**: The widget MUST provide a clear visual state when there is no active cycling workout.
- **FR-012**: The widget MUST handle repeated opening and closing without losing its ability to display encouragement.
- **FR-013**: Encouragement phrases MUST use the language configured in the bike-computer settings.

### Key Entities *(include if feature involves data)*

- **Encouragement Phrase**: A short, positive text string suitable for on-screen display, including the visible text and availability state.
- **Cycling Workout State**: The current ride context indicating whether a workout is active or inactive.
- **Widget Display State**: The current screen condition, such as encouragement, fallback, or no-active-workout.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: At least 95% of available encouragement phrases fit completely within the supported display area.
- **SC-002**: Cyclists can view an encouragement phrase within 2 seconds of opening the widget during an active workout.
- **SC-003**: At least 90% of test users identify the displayed phrase as easy to read while cycling.
- **SC-004**: No active-workout screen is left blank or visually confusing when encouragement is unavailable.
- **SC-005**: Users receive a different phrase on at least 90% of consecutive successful rotations.

## Assumptions

- Encouragement phrases follow the language configured in the bike-computer settings.
- The widget supports a portrait or landscape bike-computer screen with a compact text layout.
- Phrase rotation is automatic and does not require cyclist interaction.
- The widget is used during a cycling workout, but it remains safe and comprehensible outside active ride states.
- No persistent personal profile or health-history data is required for the first version.
