# StoryYou — first visual overhaul (M14 UI)

Owner selected the public brand **StoryYou**, tagline **Every story begins with
you.** This pass changes Flutter and Android visible labels, keeps the existing
package ID, save database, scenario IDs and all story/RPG rules unchanged. The
legacy theme file remains frozen. The old logo and Android splash assets are
intentionally retained until the original brand artwork can be generated.

## Visual system

Dedicated dark/light Material theme with midnight violet surfaces, higher
contrast accent buttons, more compact navigation indicators, consistent rounded
cards, typography hierarchy and reusable section headings, badges and avatars.
No dependency, network artwork request, blur or continuous animation added.

Discover has a welcome panel, cover-led featured card, genre rail, content-mode
badges and a clearer explore action. Adventures highlight actual saved
checkpoints and branching status (not invented completion percentages).
Scenario entry has a cover hero, cast portrait fallback, experience cards and
the same revision, consent and player-name controls. Reader keeps selectable
prose and scrollable action controls, adds a compact persistent Journal/Respond
or Cancel bar that disappears with the keyboard, and a dedicated composer card.
Journal meters use existing visible RPG resources, cumulative XP, inventory and
party status. Cast portraits resolve only public mapped assets; confirmed local
presence remains a separate projection. Timeline checkpoints have visual
markers; this is not yet a complete branch graph. Settings gain section
hierarchy without changing provider options or save semantics.

The CI release-mode resource verification now resolves the compiled manifest
resource ID in the AAPT2 table rather than assuming unoptimized ZIP paths,
which failed after the previous release APK compiled. It continues checking
source backup/privacy rules, compiled manifest references and compiled roots.
The new brand label and receipt names are checked. Release signing remains
debug by default until the owner configures their durable distribution key.

Existing reader/home/detail/settings tests now mount the StoryYou theme.
Additional contrast and narrow-screen tests and resource-resolution tests
are included. Actual screenshots, Android device acceptance, and full
verification of this commit require the new CI run. Remaining visual work:
original logo, launcher/splash, all remaining story artwork, and deeper
branch visualization. No public release or main merge is performed.

## Reading-first refinement

Owner approved the visual system but required that the story remain the focal
point on small phones. Standard reader controls now share a compact metadata
and navigation row, with 20dp icons and 48dp targets. The app bar is 52dp and
the quick action bar uses one small journal shortcut and a single Respond
button; it disappears while the keyboard is open. Composer decorative
headers and excess padding are reduced without shrinking adjustable prose.
Scene artwork is a preview capped at 164dp or 24% of viewport height, whichever
is smaller; tapping opens an explicit larger illustration. Missing images
still occupy no space. Focus mode persists as an optional presentation
preference and hides artwork and the extra action bar without overriding
the saved artwork preference or text settings. Scene navigation, actions,
errors and cancellation remain available. The default serialized preference
shape is unchanged; old installs load focus mode off. Home navigation and
cast/header ornaments are smaller too.

Previous UI commit passed strict analysis and 528 tests; its sole failing
test still expected the former startup label. Updated that expectation
without changing the failure/retry behavior. Added compact viewport, focus
mode persistence, art preview/expansion and preference validation tests.
The current commit must pass CI and Android acceptance before a new APK is
presented as verified. No new artwork or package ID changes.
