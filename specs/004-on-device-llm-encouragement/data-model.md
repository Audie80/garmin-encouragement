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
- `context`: `HEART_RATE`, `SLOPE`, or `SPEED`
- `text`: prewritten encouragement

Rules:
- `text` must be non-empty, within the widget's supported display limit, and reviewed against the supportive-content requirements in `spec.md`.
- The entry's language and context must match the request before it can be selected.
- Catalog entries are immutable at runtime.

## Effort Context

- `heartRateEligible`: boolean
- `slopeEligible`: boolean
- `speedEligible`: boolean
- `priorityContext`: `HEART_RATE`, `SLOPE`, `SPEED`, or `NONE`
- `capturedAt`: monotonic timestamp

Rules:
- A context is valid for at most 5 seconds.
- Priority is heart rate, then slope, then speed.
- Normal effort produces no selection request.

## Selection Request

- `requestId`: local ephemeral identifier
- `effortContext`: selected eligible effort context
- `language`: configured bike-computer language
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
- The selected entry must match request language and priority context.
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
