<!--
Sync Impact Report:
- Version change: 1.1.0 -> 1.2.0
- Modified principles: none
- Added sections: Connect IQ Platform Compliance principle, README and Specification Synchronization principle
- Removed sections: none
- Deferred: none
-->

# Garmin Encouragement Constitution

## Core Principles

### I. User-Centered Encouragement
Features MUST produce supportive, accurate, and actionable encouragement grounded in the
user's Garmin activity data. The product MUST NOT invent performance, health, or goal data,
and it MUST avoid shaming, fear-based framing, or claims that imply medical authority.

### II. Privacy and Data Minimization
Garmin activity data and derived personal insights MUST be collected only when required for
a stated feature. Production and test systems MUST minimize identifiers, restrict access, and
avoid storing credentials or sensitive payloads. Logs MUST NOT include tokens, secrets, or
unnecessary personal activity records.

### III. Correctness and Testable Behavior (NON-NEGOTIABLE)
Behavioral changes MUST have focused automated tests that cover the affected success path and
relevant failure or edge conditions. Tests MUST fail before fixes when reproducing a defect.
Pull requests MUST pass the applicable test and lint suite before merge.

### IV. Reliable and Accessible Integration
Garmin API and product integrations MUST handle unavailable services, rate limits, invalid
responses, and stale or partial data explicitly. User-facing output MUST remain readable and
usable across the supported interfaces, with clear loading, empty, and error states.

### V. Simplicity and Maintainability
Implementation MUST prefer the smallest solution that fully satisfies the requirement.
Configuration and abstractions MUST be justified by present needs rather than hypothetical
future requirements. Public behavior and project conventions MUST remain documented closely
to the relevant implementation.

### VI. Garmin Connect IQ Platform Compliance
The application MUST be implemented and maintained as a Garmin bike-computer widget in
accordance with the Connect IQ platform recommendations and supported APIs. Development MUST
target compatible devices, use supported SDK capabilities, respect platform memory and runtime
constraints, and remain suitable for Garmin app submission. Platform guidance is authoritative
at https://developer.garmin.com/connect-iq/overview/.

### VII. README and Specification Synchronization
Repository behavior, targets, setup commands, constraints, and user-facing scope that change in a
feature specification MUST be reflected in `README.md` before implementation is complete. A change
MUST update the specification, relevant design artifacts, and README together when they describe the
same fact. The `.specify/scripts/bash/check-readme-sync.sh` script MUST pass before completion.

## Additional Constraints

- Secrets and credentials MUST remain outside source control and MUST be loaded through the
  project's supported configuration mechanism.
- Dependency changes MUST be necessary for a requirement or security issue and MUST not be
  introduced solely to duplicate existing capabilities.
- Product calculations MUST be deterministic from available inputs or MUST clearly communicate
  uncertainty. Data refresh and synchronization behavior MUST preserve or explain existing
  user data.
- Widget behavior MUST use only supported Connect IQ interfaces for the declared device and SDK
  range, and it MUST avoid assumptions that are not guaranteed across supported devices.

## Development Workflow

- Work MUST begin from a written feature specification or defect statement that defines scope,
  acceptance criteria, and verification expectations.
- Plans and implementation tasks MUST identify affected code, test coverage, data handling, and
  integration risks before substantial work begins.
- Changes MUST preserve established user behavior unless the specification explicitly defines
  and communicates a behavior change.
- Code review MUST verify constitutional compliance, including privacy, test coverage,
  accessibility, and unnecessary complexity.

## Governance

This constitution supersedes informal project conventions. Project specifications, plans, and
tasks MUST be consistent with it. Ambiguities MUST be resolved by the least complex
interpretation that preserves the Core Principles.

Amendments require a documented rationale, a version update, an amended review of this
document, and an update to the Sync Impact Report. Amendments that redefine or remove a
principle or materially change governance require a MAJOR bump. New principles or materially
expanded sections require a MINOR bump. Wording, clarification, and non-semantic corrections
require a PATCH bump.

Compliance MUST be reviewed for every specification and implementation change. Reviewers MUST
identify exceptions explicitly and provide a documented migration or remediation plan before
approval.

**Version**: 1.2.0 | **Ratified**: 2026-12-13 | **Last Amended**: 2026-12-20
