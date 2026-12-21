# Quickstart Validation

## Prerequisites

- Install and configure Connect IQ SDK 9.3.1 with the Edge Explore (`edgeexplore`) API 3.1 device profile.
- Build the application with a packaged, read-only phrase catalog resource.
- Install the application on the Edge Explore simulator and, when available, the physical target device.
- Use no network connection for offline validation.

## Catalog Coverage

The packaged catalog includes locale `en` and locale `fr`. French is selected only when the device system language is French; English is selected for English and every other system language. Each language/context pair contains 50 entries:

| Language | EFFORT_TIME | SLOPE | SPEED |
|---|---|---|---|
| `en` (default) | 50 entries | 50 entries | 50 entries |
| `fr` | 50 entries | 50 entries | 50 entries |

Every entry is a supportive prewritten phrase with no unsupported medical, health, or performance claim, shaming, or fear-based language. The catalog resource uses `catalogVersion: 1` and each entry has a unique `phraseId`.

## README Synchronization

After modifying the specification or catalog, verify that public project documentation remains accurate:

```sh
.specify/scripts/bash/check-readme-sync.sh
```

## Edge Explore Package Verification

Build and run the package integration test for `edgeexplore`:

```sh
monkeyc -d edgeexplore -f monkey.jungle -o build/offline-encouragement.prg -y build/developer-key.der -l 2
monkeyc -d edgeexplore -f build/test-monkey.jungle -t -o build/offline-encouragement-test.prg -y build/developer-key.der -l 2
monkeydo build/offline-encouragement-test.prg edgeexplore -t
```

The test must confirm that `Rez.JsonData.PhraseCatalog` loads, has catalog version `1`, and contains 300 phrase entries.

## Run Scenarios

### Context and language selection

1. Set the bike-computer language to French, English, or any other system language, and start an active cycling workout.
2. Produce an eligible high-effort context.
3. Confirm a French phrase appears for French, and an English phrase appears for English or any other system language, matching the selected effort context within 2 seconds.
4. If multiple effort signals are eligible, confirm the existing context priority is applied.
5. Keep high effort continuously eligible; confirm each phrase disappears after 10 seconds and the next phrase does not appear until 60 seconds after the previous phrase disappeared.
6. Confirm the immediately preceding phrase is not repeated when another matching phrase is available.
7. Repeat the first eligible `SPEED` selection across several app launches and confirm it is not fixed to the first catalog entry.
8. Confirm the diagnostics update during GPX playback and show the timer state, activity distance, duration, and average speed; the timer should be `ON` during active recording. When the SDK average is unavailable, verify that the displayed average is derived from activity distance and duration.

### Effort threshold configuration

1. Open the widget settings and select `low`, `standard`, `high`, or `custom`.
2. Confirm the standard defaults: 60 seconds of sustained effort, 5% slope, and 25 km/h for both current and whole-ride average speed.
3. Verify the duration choices 30, 60, and 120 seconds.
4. Verify the slope presets 3%, 5%, and 8%; confirm custom values remain from 0% through 100%.
5. Configure positive current-speed and average-speed thresholds in the bike-computer speed unit.
6. Confirm settings remain after restart, remain available offline, and can only be changed while stopped or outside active workout mode.

### Offline operation

1. Disconnect network access.
2. Repeat a matching high-effort request.
3. Confirm phrase selection succeeds without network traffic or a paid-service configuration.

### Fallback language or missing context

1. Set a system language other than English or French.
2. Trigger an eligible effort context and confirm an English phrase for that context appears.
3. Trigger a context with no matching entry and confirm no phrase from an unrelated context appears.
4. Confirm normal workout information remains available.

### Missing, incompatible, or invalid catalog

1. Remove the catalog resource, change its schema version, or provide an invalid test entry.
2. Start the widget during eligible high effort.
3. Confirm no invalid phrase appears and normal workout information remains usable.

Test empty, over-limit, wrong-language, and wrong-context entries. Confirm each entry is rejected before rendering.

### Effort end

1. Trigger an eligible phrase selection.
2. End high effort before display.
3. Confirm the pending phrase is canceled and no stale encouragement is presented.

## Expected Results

- 100% of no-network runs select only from local resources.
- At least 95% of eligible requests with matching catalog entries display an accepted phrase within 2 seconds.
- 100% of displayed phrases match the resolved catalog language, effort context, and display limits.
- 100% of missing, incompatible, no-match, and invalid catalog scenarios keep unsuitable text hidden and preserve normal workout information.
- Package and runtime resource use remain within the Edge Explore's supported limits.
