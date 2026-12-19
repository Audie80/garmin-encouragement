# Internal Generation Adapter Contract

This contract is internal to the widget; there is no network or external API.

## Initialize

**Input**: Bundled model resource metadata.

**Returns**:
- `READY`
- `INCOMPATIBLE`
- `UNAVAILABLE`

**Required behavior**:
- Never block normal widget drawing indefinitely.
- Never return personal activity data or credentials.

## Generate

**Input**:
- Effort priority context
- Configured language
- Maximum display length
- Maximum generation duration

**Returns**:
- Accepted `GeneratedEncouragement`
- `EMPTY`
- `TOO_LONG`
- `WRONG_LANGUAGE`
- `UNSUPPORTED_CLAIM`
- `SHAME`
- `TIMEOUT`
- `UNAVAILABLE`

**Required behavior**:
- Execute only on the bike computer.
- Complete or time out within the 5-second request budget.
- Abort if high effort ends before a result is valid.
- Return raw text only to the validator; the display layer must consume accepted text only.

## Recover

**Input**: Retry request or model availability signal.

**Returns**:
- `READY`
- `UNAVAILABLE`
- `INCOMPATIBLE`

**Required behavior**:
- Preserve cooldown to avoid repeated costly load attempts.
- Leave normal workout information available while recovery is pending.
