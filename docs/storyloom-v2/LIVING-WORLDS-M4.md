# Living Worlds M4 — Visual roleplay
- Text-only; no voice, microphone, audio or speech APIs.
- A single narration request now asks for exact cast-name labels on quoted speech lines. A conservative local parser separates multiple speakers from narration. No extra AI call and no arbitrary asset paths.
- Confirm speaker presence at the accepted turn's checkpoint before showing a compact portrait. Old or unlabelled prose stays readable and never guesses a portrait. Historical turns use bounded cached checkpoint lookups.
- Use installed, mapped scene backgrounds behind the scroll viewport; switch with authoritative location changes. Missing/unknown artwork uses the theme surface. Existing preview widget remains available for legacy tests but is not mounted by the reader.
- Independent background and portrait preferences; quick background menu toggle; 70–100% bubble opacity (85% default) applies only to surfaces when mapped art is present. Text and labels stay opaque. Focus mode intentionally hides all artwork.
- Settings and visual parsing do not modify saved narration or world state. No new asset generation, expression variants, or free-form travel changes in M4.
- Known limitations: speaker labels depend on provider compliance, and location coverage is limited to authored mappings. No portrait is shown on an ambiguous, unlabelled, unconfirmed or unmapped reply. Device readability and live Gemini output need verification.
