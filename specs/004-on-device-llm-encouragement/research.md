# Phase 0 Research

## Decision: Use a packaged offline phrase catalog

**Decision**: Keep the Garmin Edge Explore target and replace on-device LLM generation with a curated catalog of prewritten phrases packaged as static local resources.

**Rationale**:
- The target runs Connect IQ API level 3.1 / Connect IQ 3.1.3, and the official SDK 9.3.1 does not document an on-device LLM inference runtime.
- The Connect IQ resource compiler supports static resources, including `jsonData`, and the target profile exposes `Application.loadResource()`.
- A packaged phrase catalog satisfies offline operation and uses supported platform capabilities without requiring custom, unverified model inference.
- The user selected this alternative after reviewing the feasibility finding.

**Alternatives considered**:
- Custom Monkey C LLM inference: not validated, and not justified against the 1 MiB widget memory limit or target performance constraints.
- Remote inference service: rejected because it requires network/service access and risks transmitting activity context.
- Paired-phone generation: rejected because the selected target is the bike computer and local operation must not depend on a phone.

## Decision: Catalog organization and selection

**Decision**: Store curated phrases as read-only entries indexed by language and eligible effort context. Select a pseudo-random valid entry from the exact language/context matches, seeding the SDK random generator once per app process with the current system timer. Exclude the immediately previous phrase when another valid match exists. Determine effort context using bike-computer slope percentage, current or average speed, and effort duration; apply effort-time priority, then slope, then speed.

**Rationale**: Pseudo-random selection varies the first phrase across app launches while remaining lightweight and testable; it does not misrepresent phrase lookup as language-model generation. French is selected only for a French system language, with English as the fallback for all other system languages. Heart-rate data is intentionally outside the effort source model. If a match is unavailable for the resolved language and context, the widget must remain unobtrusive rather than use an unrelated context.

## Decision: Phrase validation

**Decision**: Review phrase content before packaging and validate structure, language, context, and display length before rendering.

**Rationale**: Curated phrases avoid untrusted model output, while runtime validation still protects against malformed, incompatible, or mismatched catalog entries.

## T005 Connect IQ Model Runtime Feasibility

**Result**: No official, documented local ML/LLM inference runtime or model-loading API was found in the installed Connect IQ 9.3.1 SDK or its API documentation. This finding closed the original LLM feasibility gate and led to the user-approved offline catalog scope.

**What the SDK does support**:
- The Connect IQ resource compiler supports static resources, including `jsonData`, which can store structured data in an application and load it on demand through `Application.loadResource()`.
- The Edge Explore API 3.1 profile exposes JSON data resources and `Application.loadResource()`.

**What it does not establish for this target**:
- The documented Toybox API namespaces contain no ML, neural-network, TensorFlow, ONNX, or LLM inference module.
- `Application.DynamicResource` is documented only since API level 6.0.3; its documented resource types are images, audio, and persisted content. It is not available on the Edge Explore's API level 3.1 profile and is not a model inference API.
- No Garmin-supported model format, model weights loader, inference execution API, or on-device LLM runtime was identified.

**Decision**: Do not implement or claim on-device LLM generation. Implement a static local phrase catalog and a locally seeded pseudo-random selector instead. Verify package size, memory use, and selection latency on the target device.

**Official references**:
- [Connect IQ Resources](https://developer.garmin.com/connect-iq/core-topics/resources/)
- [Toybox.Application API](https://developer.garmin.com/connect-iq/api-docs/Toybox/Application.html)
- [Toybox.Application.DynamicResource API](https://developer.garmin.com/connect-iq/api-docs/Toybox/Application/DynamicResource.html)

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

The target device matrix remains pinned to this Edge Explore profile. The implementation uses supported static resources and must stay within the target package and widget memory limits.
