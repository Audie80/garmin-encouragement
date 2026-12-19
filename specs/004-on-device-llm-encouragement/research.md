# Phase 0 Research

## Decision: Feasibility spike before implementation

**Decision**: Implement only after a focused on-device feasibility spike proves that Connect IQ supports bundled model assets and local inference on the declared devices.

**Rationale**:
- The specification requires generation to run on the bike computer with no internet or paid service.
- Garmin's public Connect IQ overview establishes supported app APIs and SDK tooling but does not document a general on-device language-model/runtime API.
- A remote model or paired-phone inference would violate FR-002 and FR-011.
- Static or templated phrases would not satisfy FR-001's local small-language-model requirement.

**Alternatives considered**:
- Remote inference service: rejected because it requires network/service access and transmits or exposes activity context.
- Paired-phone generation: rejected because locality means the bike computer and because assumptions and no-phone operation are not allowed.
- Prewritten phrase rotation: rejected because it does not perform local model generation.
- Hybrid pre-generation at build time: rejected because it is not context-sensitive generation at request time.

## Unknown: Runtime and SDK support

**Decision**: Treat as unresolved until the SDK spike.

**Rationale**: Connect IQ resource packaging may support bundled files, but official documentation reviewed does not show a supported LLM format, loader, or inference API.

**Required spike evidence**:
1. Exact SDK baseline and minimum device API level.
2. Supported way to bundle model weights within an app package.
3. Device/runtime API or officially supported library that executes local inference.
4. Real memory, storage, startup, generation-time, and battery measurements.
5. App-review acceptance for the resulting package.

## Decision: Architecture boundaries

**Decision**: Separate generation lifecycle, effort-context selection, and output validation.

**Rationale**: This keeps unsupported model states isolated from the widget and allows deterministic testing of success and rejection paths.

## Decision: Validation-first behavior

**Decision**: Every phrase must pass configured-language, display-length, and prohibited-content checks before display.

**Rationale**: FR-006 and FR-007 require deterministic rejection of untrusted model output; model prompting alone cannot provide a reliable safety boundary.

**Alternatives considered**:
- Display model output directly: rejected.
- Retry without timeout or length limits: rejected because it risks blocking and resource exhaustion.
- Safe remote fallback: rejected by the local-only requirement.

## References

- [Garmin Connect IQ Overview](https://developer.garmin.com/connect-iq/overview/)
- [Garmin Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/)
- [Garmin Connect IQ Core Topics](https://developer.garmin.com/connect-iq/core-topics/)
- [Garmin App Review Guidelines](https://developer.garmin.com/connect-iq/app-review-guidelines/)

## T001 Verification Record

**Checked**: 2026-12-19

**Result**: Complete. The official Garmin Connect IQ SDK compiler and simulator dependencies are available from the repository environment.

**Evidence**:
- Installed SDK: Connect IQ 9.3.1 at `/home/audie/.Garmin/ConnectIQ/Sdks/connectiq-sdk-lin-9.3.1-2026-12-07-7ab200325`.
- Installed OpenJDK 17 because the SDK compiler launcher requires `java`.
- Installed `libusb-1.0-0`, required by the simulator executable.
- From the repository root, the SDK compiler reports `Connect IQ Compiler version: 9.3.1`.
- `ldd` reports no unresolved shared-library dependencies for the simulator executable.
- The SDK's `bin` directory is not on `PATH`; invoke `monkeyc` and `connectiq` by absolute path or add that `bin` directory to the shell `PATH`.
