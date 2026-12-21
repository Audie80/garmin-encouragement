# Data Model

## Phrase Catalog

- `catalogVersion`: catalog schema version used to check compatibility
- `phrases`: read-only collection of phrase entries
- `status`: `UNLOADED`, `READY`, `UNAVAILABLE`, or `INCOMPATIBLE`

Rules:
- Packaged as a static local application resource.
- Contains no credentials or personal data.
- Incompatible catalog versions are rejected.
- Only languages and contexts represented by valid entries are available.

## Phrase Entry

- `phraseId`: stable identifier unique within the catalog
- `language`: locale tag for the phrase
- `context`: `EFFORT_TIME`, `SLOPE`, or `SPEED`
- `text`: prewritten encouragement

Rules:
- `text` must be non-empty, within the widget's supported display limit, and reviewed against the supportive-content requirements in `spec.md`.
- The entry's language and context must match the request before it can be selected.
- Catalog entries are immutable at runtime.

## Effort Context

- `effortTimeEligible`: boolean
- `slopeEligible`: boolean
- `speedEligible`: boolean
- `averageSpeedEligible`: boolean
- `priorityContext`: `EFFORT_TIME`, `SLOPE`, `SPEED`, or `NONE`
- `capturedAt`: monotonic timestamp

Rules:
- A context is valid for at most 5 seconds.
- Priority is effort time, then slope, then speed.
- The only eligible sources are bike-computer speed, average speed, effort duration, and slope percentage. Heart rate is excluded.
- Normal effort produces no selection request.

## Effort Threshold Profile

- `profileName`: `low`, `standard`, `high`, or `custom`
- `sustainedEffortDurationSeconds`: integer number of seconds
- `slopeThresholdPercent`: number between 0 and 100
- `currentSpeedThreshold`: positive number in bike-computer configured speed units
- `averageSpeedThreshold`: positive number in bike-computer configured speed units
- `averageSpeedWindow`: `CURRENT_RIDE`

Rules:
- Supported duration choices are 30, 60, or 120 seconds.
- Preset slope thresholds are 3%, 5%, and 8%; custom slope thresholds remain within 0% to 100%.
- The predefined profiles are: low = 3% slope, 20 km/h, 120 seconds; standard = 5% slope, 25 km/h, 60 seconds; high = 8% slope, 30 km/h, 30 seconds.
- Speed values are stored and evaluated in the bike-computer configured unit after converting the predefined km/h values.
- Average speed is the entire-current-ride value; no rolling-window duration is used.
- The default profile is `standard`, with 60 seconds, 5% slope, and 25 km/h as defaults.
- Settings are stored locally through bike-computer application properties and are not transmitted.
- Threshold settings may be edited while stopped or outside active workout mode.

## Selection Request

- `requestId`: local ephemeral identifier
- `effortContext`: selected eligible effort context
- `language`: resolved catalog language (`fr` only for a French system language, otherwise `en`)
- `displayLimit`: maximum supported character count
- `startedAt`: monotonic timestamp

Rules:
- No activity sensor values or request identifiers leave the device.
- Requests are canceled when the 5-second context validity expires or effort ends.

## Selected Encouragement

- `phraseId`: identifier of the selected catalog entry
- `text`: prewritten phrase
- `language`: catalog entry language
- `context`: catalog entry context
- `validationResult`: `ACCEPTED`, `EMPTY`, `TOO_LONG`, `WRONG_LANGUAGE`, `WRONG_CONTEXT`, `UNSUPPORTED_CLAIM`, `SHAME`, or `INVALID`
- `selectedAt`: monotonic timestamp

Rules:
- The selected entry must match the resolved request language and priority context.
- Empty, over-limit, malformed, unsupported-language, or context-mismatched text is rejected.
- Only accepted text may enter the display state.
- The immediately preceding phrase is excluded from selection when another matching phrase exists.

## Selection State

- `status`: `UNLOADED`, `READY`, `SELECTING`, `UNAVAILABLE`, `NO_MATCH`, `INCOMPATIBLE`, or `REJECTED`
- `lastError`: non-sensitive failure category
- `lastAttemptAt`: monotonic timestamp
- `previousPhraseId`: identifier used to avoid an immediate repeat

Transitions:
- `UNLOADED` -> `READY` or `UNAVAILABLE` after catalog load
- `READY` -> `SELECTING` -> `READY` after an accepted selection
- `READY` -> `NO_MATCH` when no entry matches language and context
- `READY` -> `REJECTED` when a matching entry fails validation
- `UNLOADED` -> `INCOMPATIBLE` when catalog schema does not match
- `UNAVAILABLE`/`NO_MATCH`/`REJECTED` -> `READY` on a later successful load or valid request
