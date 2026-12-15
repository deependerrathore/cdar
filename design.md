# design.md — cdar

CDAR/CDV workbench for French e-invoicing (FNFE CTC schematrons v1.4.0 + Z12-012 v1.5).

## Tokens
- bg: #ffffff; ink: #1a1d21; muted: #5c636e (4.6:1 vs bg); hairline: #d8dce2
- accent: #0f5bd7 (ONE accent, used for links/primary button/focus only)
- type: system-ui stack; scale 13/15/20/28px; weights 400/600 only
- spacing: 4 8 12 16 24 32 48 64
- radius: 6px buttons/inputs, cards square; no shadows; hairline borders
- motion: 150ms ease-out; respect prefers-reduced-motion
- severity colors (data, not accent): error #b3261e, warn #8a5a00, ok #1e6b3a

## Layout
- Top nav bar (hairline bottom): "cdar" wordmark + Generate / Validate / Docs / Examples
- Single column, max-width 960px, 24px gutters; forms = label above input, 12px gaps
- XML output: monospace pre, hairline border, copy + download buttons
- Tables: hairline rows, 13px, left-aligned

## Rules
- No emoji icons, no gradients, no second accent, :focus-visible = 2px accent outline
- FR labels where the source spec is FR; EN hints in muted text