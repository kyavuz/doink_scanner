# GitHub Copilot implementation prompt — DOINK v0.1

Read `.github/copilot-instructions.md` and `.github/agents/doink-ui.agent.md` first.

Your task is to complete and polish the DOINK v0.1 Flutter UI foundation.

## Product direction
Create a distinctive, original interface for an automotive intelligence app. It should feel like a compact scanner terminal, not a generic car marketplace or admin dashboard. Use an English interface and a dark near-black green palette with restrained lime accents.

## Deliverables
1. Verify the project compiles and fix any issues in the existing scaffold.
2. Implement consistent app-wide spacing, typography, borders, and reusable components.
3. Finish these screens:
   - Home: DOINK branding, system status, prominent Start Vehicle Scan action, scan/saved counters, recent activity empty state.
   - Scanner: simulated camera viewport, technical framing overlay, status labels, capture button, simulated analysis state. Clearly label it as simulation.
   - Collection: empty state and a reusable saved-record card component (do not present fake data as a real scan).
   - History: empty state and reusable scan history row.
   - Settings: language (English display only for now), appearance, app version, privacy information.
4. Add widget tests for app launch, navigation destinations, and scanner simulation.
5. Ensure layouts work on narrow phones and handle safe areas.

## Constraints
- Do not add real camera access in v0.1.
- Do not add AI/API calls, backend, authentication, or database.
- Do not add placeholder buttons that appear functional but do nothing.
- Use only original or properly licensed artwork, logos, and assets.
- Keep business logic out of widgets.
- Avoid unnecessary dependencies.

## Acceptance criteria
- `flutter pub get` succeeds.
- `dart format .` succeeds.
- `flutter analyze` has no errors.
- `flutter test` passes.
- All visible text is English.
- Scanner simulation is clearly identified as a prototype.
- Navigation between all five main sections works.

At the end, provide a concise summary of files changed, commands run, and known limitations.
