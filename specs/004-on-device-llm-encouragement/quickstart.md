# Quickstart Validation

## Prerequisites

- Install and configure a supported Garmin Connect IQ SDK.
- Confirm the SDK and declared devices support the selected local model runtime.
- Install the application build on a compatible simulator and, after feasibility is approved, a physical supported bike computer.
- Use no network connection for no-network validation.

## Feasibility Check

1. Build a minimal app package containing the candidate model artifact.
2. Install it on a supported simulator and the narrowest supported physical device.
3. Verify model discovery, load, generation, memory, storage, and timeout behavior.
4. Record SDK/API, package size, peak memory, generation latency, and battery impact.
5. Stop if the runtime is unsupported, incompatible, non-simulatable, or non-submittable.

## Run Scenarios

### Local generation

1. Set the bike-computer language and start an active cycling workout.
2. Produce an eligible high-effort context.
3. Request an encouragement.
4. Confirm the response appears within 5 seconds, stays within display limits, and matches the configured language.
5. Disconnect network access and repeat.

### 60-second refresh

1. Keep high effort continuously eligible.
2. Confirm one visible encouragement appears and refreshes no more than once per 60 seconds.
3. End high effort and confirm the phrase clears or enters the unobtrusive idle state.

### Missing or incompatible model

1. Remove or replace the model resource with an incompatible artifact.
2. Start the widget during high effort.
3. Confirm no invalid text appears and normal workout information remains usable.

### Output rejection

Test empty, over-limit, wrong-language, and unsupported-claim responses. Confirm each result is rejected and never drawn.

### Recovery

1. Start with model unavailable.
2. Restore a valid model resource or recover runtime availability.
3. Trigger a later eligible high-effort request.
4. Confirm generation resumes and no stale phrase is presented as live.

## Expected Results

- 100% of no-network runs remain local.
- At least 95% of eligible requests complete with an accepted phrase within 5 seconds on supported devices.
- 100% of accepted displayed phrases match language and display limits.
- 100% of missing, incompatible, and unacceptable outputs remain hidden.
