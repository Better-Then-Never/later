# Blockers and limits (Figma profile flow, 2 Nov 2026)

What could not be done, or not verified, while designing the profile area in Figma
(file `rDjGzKKbcqpnzJHCBqXTJv`, page `15 · Profile and related`).

## Tool limits

| What | Why | What was done instead |
|---|---|---|
| Keyframe (timeline) animations | `node.animations` is read-only in the Figma Plugin API and there is no API to create a timeline, so nothing can be authored through `use_figma`. | Motion is in prototype transitions with the exact `AppMotion` curves and durations, Smart Animate between variants (interactive components) and looping "after delay" demos on `16 · Motion spec`. |
| MP4 previews (`export_video`) | Needs a timeline node, which cannot be created (above). | None; the loops on the Motion spec page play in present mode. |
| A real 3D flip of the Later card | Figma cannot rotate around the Y axis. | The demo squashes the card to its edge and opens it on the other side (same 350 ms); the app uses rotateY. |
| The photo strip appearing at a scroll position | Prototypes cannot trigger on a scroll offset. | The own profile scrolls (fixed status bar, buttons, nav bar); the scrolled state is its own frame, reached by tapping the postcard name area or from its start point. |
| Pull-to-open on the postcard | Figma has drag triggers but no "pull past the top". | Tap the postcard to open or close it (Smart Animate, 350 ms fast-out-slow-in). |
| Raster icons as vectors | The app's icons are PNG (72 files); `createImageAsync` is not available and no tracing tool is available in this sandbox. | The icons already imported as images on page `2 · Icons` (an earlier session) are used as components; dark versions are separate components swapped in dark frames. |

## Not verified

- **The phone pass on the current app** (Phase 1 step 2) was not repeated for every state in light and dark: the phone is the owner's own (production account), so only the pages already visited on 2 Nov were photographed (own profile three states, notifications, settings, edit profile, stamp sheet, Later card both sides, achievements, streak, passport, my friends; local only in `build/dev/shots/`). Empty, error and long-text states come from the code, not from screenshots.
- **Contrast**: checked by eye against the token values (text/secondary on bg/page and brand/green-text on surface are the known AA pairs from the polish work); not measured frame by frame.
- **Fonts**: Inria Sans has no Cyrillic in the app or in Figma. Russian frames use PT Sans (the G-02 proposal on `1 · Foundations`), pending the owner's choice.

## Owner decisions needed

See the "Open questions" list on page `17 · Redlines and notes` and in PROFILE_FLOW_REPORT.md.
