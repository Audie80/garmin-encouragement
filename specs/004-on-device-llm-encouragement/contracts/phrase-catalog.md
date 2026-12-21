# Internal Phrase Catalog Contract

This contract is internal to the widget. It reads a packaged local resource; there is no network or external API.

## Load

**Input**: Bundled phrase catalog resource.

**Returns**:
- `READY`
- `INCOMPATIBLE`
- `UNAVAILABLE`

**Required behavior**:
- Do not block normal widget drawing indefinitely.
- Reject unsupported catalog schema versions and malformed entries.
- Do not expose personal activity data or credentials.

## Select

**Input**:
- Eligible effort priority context
- Resolved catalog language (`fr` only for a French system language, otherwise `en`)
- Maximum display length
- Current monotonic timestamp

**Returns**:
- Accepted `SelectedEncouragement`
- `NO_MATCH`
- `EMPTY`
- `TOO_LONG`
- `WRONG_LANGUAGE`
- `WRONG_CONTEXT`
- `UNSUPPORTED_CLAIM`
- `SHAME`
- `INVALID`
- `UNAVAILABLE`

**Required behavior**:
- Select only a prewritten phrase with an exact resolved-language and context match.
- Complete within the 2-second request budget.
- Abort if high effort ends before the phrase is valid for display.
- Return accepted text only to the display layer.
- Avoid the immediately preceding phrase when another matching phrase is available.

## Retry

**Input**: Later eligible selection request.

**Returns**:
- `READY`
- `NO_MATCH`
- `UNAVAILABLE`
- `INCOMPATIBLE`

**Required behavior**:
- A failed selection must not prevent a later request from attempting to load/select again.
- Keep normal workout information available while the catalog is unavailable.
