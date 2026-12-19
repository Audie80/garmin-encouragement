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
- The SDK's `bin` directory is added to the user's Bash `PATH` in `~/.bashrc`; `monkeyc` and `connectiq` resolve in an interactive shell.

## T004 SDK Baseline and Supported Target Device

**SDK baseline**: Connect IQ 9.3.1, installed from the official Linux SDK package on 2026-12-19. Compiler verification from the repository root returned `Connect IQ Compiler version: 9.3.1`.

**Supported target**: Garmin Edge Explore (2018 generation), hardware part number `010-02029-00`, Connect IQ device ID `edgeexplore`, API level 3.1 / Connect IQ version 3.1.3.

**Verification**: After the project owner installed the API level 3.1 device pack using SDK Manager, the SDK profile became available at `~/.Garmin/ConnectIQ/Devices/edgeexplore`. Its `compiler.json` identifies display name `Edge® Explore`, device ID `edgeexplore`, hardware part number `010-02029-00`, device group `API level 3.1`, and Connect IQ version `3.1.3`. The widget memory limit reported by the profile is 1,048,576 bytes.

The target device matrix is pinned to this Edge Explore profile. T005 must still establish whether Connect IQ supports the required bundled model packaging and local inference on this device before implementation proceeds.
