# DOINK - GitHub Copilot Instructions

## Product
DOINK is an independently developed Android-first vehicle and architecture identification app. Use original branding, assets, and implementation.

## Current milestone: v0.1
Build the Flutter UI foundation only:
- English-language dark interface.
- Distinct industrial / automotive scanner visual language.
- Home, Scanner, Collection, History, and Settings screens.
- Scanner is a simulation in v0.1. Do not add camera permissions or pretend that recognition works.
- No backend, AI API, authentication, or real vehicle database yet.

## Stack
- Flutter / Dart
- Riverpod for state management where state is shared or non-trivial.
- GoRouter for navigation.
- Material 3 primitives, heavily themed to avoid default Material appearance.

## Architecture
Use feature-first organization:
- `core/`: app-wide configuration, navigation, theme, networking and persistence abstractions.
- `features/<feature>/data`: repositories and data sources.
- `features/<feature>/domain`: entities, repository contracts, use cases.
- `features/<feature>/presentation`: screens, widgets, and providers.
- `shared/`: reusable UI components and shared value types.

Do not put business logic in widgets. Keep widgets small and composable. Prefer immutable models and `const` constructors where practical.

## Visual rules
- Background: near-black green (`#080B0B`).
- Surfaces: dark charcoal-green (`#111717`, `#182020`).
- Accent: acid/lime green (`#B7E34A`).
- Secondary text: muted grey-green (`#899692`).
- Use thin borders, compact uppercase labels, tracking/letter spacing, restrained glow, and technical status indicators.
- Avoid gradients, oversized rounded cards, generic dashboards, bright blue/purple accents, and default Material styling.
- Keep the interface legible and usable on narrow Android screens.
- All user-facing strings must be English in v0.1.

## Engineering rules
- Null-safe Dart.
- No hard-coded API keys or secrets.
- No network calls in widgets.
- Handle loading, empty, and error states explicitly when real data is introduced.
- Do not infer engine variant, trim, year, security equipment, or exact vehicle identity from an image unless the data source supports it.
- Clearly distinguish detected facts from uncertain AI predictions.
- Add widget tests for new screens and unit tests for domain logic.
- Run `dart format .`, `flutter analyze`, and `flutter test` after meaningful changes.

## Scope control
Do not implement future features unless requested. v0.2 will introduce camera capture; v0.3 will introduce recognition behind an abstract service interface; later milestones will add vehicle data lookup and persistence.
