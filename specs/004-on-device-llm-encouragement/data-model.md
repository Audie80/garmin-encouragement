# Data Model

## Local Language Model

- `modelId`: stable bundled-model identifier
- `formatVersion`: model/runtime compatibility version
- `supportedLanguage`: language variants supported by the model
- `status`: `UNLOADED`, `LOADING`, `READY`, `GENERATING`, `UNAVAILABLE`, `INCOMPATIBLE`, or `REJECTED`

Rules:
- Must be read-only resource data included in the app package.
- Must not contain credentials or personal data.
- Must reject mismatched runtime/model versions.

## Effort Context

- `heartRateEligible`: boolean
- `slopeEligible`: boolean
- `speedEligible`: boolean
- `priorityContext`: `HEART_RATE`, `SLOPE`, `SPEED`, or `NONE`
- `capturedAt`: monotonic timestamp

Rules:
- A context is valid for at most 5 seconds.
- Priority is heart rate, then slope, then speed.
- Normal effort produces no generation request.

## Generation Request

- `requestId`: local ephemeral identifier
- `effortContext`: selected effort context
- `language`: configured bike-computer language
- `displayLimit`: maximum supported character count
- `startedAt`: monotonic timestamp

Rules:
- No activity sensor values or request identifiers leave the device.
- Requests expire when the 5-second result deadline is reached or effort ends.

## Generated Encouragement

- `text`: raw generated text
- `normalizedText`: deterministic display-safe text
- `language`: detected or declared language
- `validationResult`: `ACCEPTED`, `EMPTY`, `TOO_LONG`, `WRONG_LANGUAGE`, `UNSUPPORTED_CLAIM`, `SHAME`, or `INVALID`
- `generatedAt`: monotonic timestamp

Rules:
- Empty or over-limit text is rejected.
- Unsupported language is rejected.
- Medical, health, performance, shaming, and fear-based claims are rejected.
- Only accepted text may enter the display state.

## Generation State

- `status`: model lifecycle status
- `lastError`: non-sensitive failure category
- `lastAttemptAt`: monotonic timestamp
- `retryAllowedAt`: monotonic timestamp

Transitions:
- `UNLOADED` -> `LOADING` -> `READY`
- `READY` -> `GENERATING` -> `READY`
- `READY`/`LOADING` -> `UNAVAILABLE`
- `UNLOADED` -> `INCOMPATIBLE`
- `GENERATING` -> `REJECTED` -> `READY`
- `UNAVAILABLE` -> `READY` only after successful availability check or retry
