# AGENTS.md

## Purpose

This repository contains **GaBUS**, a legacy Flutter application with passenger, driver, and admin flows. The goal is to evolve this codebase toward the same architectural standard used in the recent **Pasugo** starter project.

Treat the architecture below as the **target state for all new work and migrations**. Existing legacy folders may remain temporarily, but they are migration sources, not the long-term structure.

Architectural reference: the Pasugo starter project's `AGENTS.md` conventions for Clean Architecture, SOLID, feature-first organization, DI, and scalable presentation flow.

## Required Architecture

- Use feature-first organization under `lib/features/`
- Keep shared code in `lib/core/`
- Keep Clean Architecture layers inside each feature:
  - `0_data`
  - `1_domain`
  - `2_presentation` or `2_application`
- Use `flutter_bloc` for state management in new code
- Use event-driven `Bloc` for all new presentation state. Do not introduce new
  `Cubit` classes for new work or migrations.
- Use `get_it` for dependency injection
- Use `Either<Failure, T>` for repository and use case results
- Mirror production structure under `test/`
- Treat legacy folders as temporary migration sources only

## Target Feature Map

Use domain-owned features instead of technical buckets like `screens/`, `widgets/`, or `providers/`.

- `lib/features/auth/`
  - passenger, driver, and admin authentication/session flows
- `lib/features/passenger/booking/`
  - booking source selection, bus selection, seat selection, payment, receipt
- `lib/features/passenger/wallet/`
  - wallet balance, wallet transactions, booking deductions, refunds
- `lib/features/passenger/profile/`
  - edit profile, verification request submission, account details
- `lib/features/passenger/tracking/`
  - live bus location, map pickers, terminal bus lists, user location flows
- `lib/features/driver/trip_management/`
  - driver login, bus setup, route activation, seat occupancy, on-trip flows
- `lib/features/driver/earnings/`
  - driver receipts, daily earnings, per-trip earnings
- `lib/features/admin/verification/`
  - verification review, approval, and rejection flows
- `lib/features/admin/earnings/`
  - system earnings dashboards and summaries
- `lib/features/admin/fleet_tracking/`
  - admin live bus monitoring and route visibility
- `lib/features/shared/schedules/` or `lib/features/shared/routes/`
  - shared route metadata, stops, schedules, and reusable transport domain rules

Feature names may evolve, but ownership must stay explicit and feature-first.

## Dependency Rules

Allowed flow:

```text
UI -> Bloc -> UseCase -> Domain Repository -> Data Repository Impl -> Data Source
```

Forbidden:

- UI calling Firebase, APIs, or local storage directly
- blocs creating repositories, Firebase clients, or HTTP clients directly
- domain importing data layer code
- feature presentation importing another feature's data layer
- business logic inside widgets
- shared logic duplicated across features
- new `ChangeNotifier`/`Provider` based app architecture for new code
- new `Cubit`-based presentation architecture for new code

## Layer Rules

### `0_data`

- Concrete data sources
- Models, DTOs, and mapping
- Repository implementations
- Firebase, API, storage, and platform integrations
- Serialization and persistence concerns

### `1_domain`

- Entities
- Value objects when needed
- Repository contracts
- Use cases
- Failures and domain-level rules

### `2_presentation` / `2_application`

- Blocs
- Events and states
- Screens
- Widgets
- `ScreenProvider + ViewStates` support code when used

## Firebase Rules

- `firebase_auth`, `cloud_firestore`, `firebase_database`, and `firebase_storage` may only be imported in bootstrap code or feature `0_data` layer code
- Realtime Database paths, Firestore collection names, and storage references must be centralized in feature data sources, constants, or helpers
- Do not hardcode Firebase calls inside screens, widgets, blocs, or domain use cases
- Do not hardcode Firebase configuration inline inside feature code; use centralized bootstrap/config
- Multi-step wallet, refund, booking, cancellation, and seat update flows must be orchestrated behind repository and use case boundaries

## Migration Rules For Legacy Code

The current repo contains legacy folders such as:

- `lib/screens/`
- `lib/widgets/`
- `lib/providers/`
- `lib/models/`
- `lib/common/`
- `lib/admin/`
- `lib/bus/`

Rules:

1. Do not add new features or major new business logic into those legacy folders.
2. Only touch legacy files for bug fixes, migration adapters, extraction work, or temporary compatibility wiring.
3. All new substantial work must go under `lib/features/` and `lib/core/`.
4. When migrating a legacy flow, extract domain entities, repository contracts, use cases, and data sources first; then replace state management and simplify the UI.
5. Replace `Provider`/`ChangeNotifier` gradually with `Bloc` feature by feature.
6. Delete legacy code only after routes, dependency injection, and tests are migrated.

## Implementation Rules

1. Add new capabilities as features, not as miscellaneous service files or more root-level providers.
2. Keep use cases narrow and single-purpose.
3. Keep repository interfaces cohesive and domain-named.
4. Register every new dependency in `lib/dependencies_injection.dart`.
5. Add routes in `lib/core/routes/app_router.dart` for navigable screens.
6. Add app-scope bloc providers in `lib/core/providers/bloc_providers.dart` only when necessary.
7. Reuse `core/` utilities before creating new shared code.
8. Add or update tests for any new logic.
9. For feature screens using BLoC, follow `ScreenProvider + ViewStates`: keep `<feature>_screen.dart` thin and stateless with `BlocConsumer`, and keep form controllers/local UI state in `view_states/<feature>_screen_loaded.dart`.
10. Generate maintainable and scalable code: keep files, classes, and methods focused; prefer composition and abstractions over duplicated logic, giant screens, giant blocs, or large conditional branches.
11. Add purposeful comments or Dart doc comments in generated code so future maintainers can quickly understand the purpose of each new file, class, complex method, important state flow, and any non-obvious constraint or tradeoff.
12. Comments must explain intent, responsibilities, contracts, or why a decision exists. Do not add noisy comments that only restate obvious syntax.
13. All injected dependencies must use named `required` constructor parameters. Do not use positional constructor injection for use cases, repositories, blocs, data sources, services, or widgets with collaborators.
14. Preferred pattern: `const GetPassengerWalletUseCase({required this.repository});`
15. Do not return `null` to represent failures in new domain and data code. Return a `Failure` through `Either`.
16. Keep shared widgets presentational whenever possible; business decisions belong in use cases and bloc handlers.
17. Keep passenger, driver, and admin behavior isolated by feature ownership instead of adding large role-based branches inside shared files.
18. Realtime seat state, bus location state, wallet state, and booking state must have explicit lifecycle handling and cleanup logic.

## What Can Change

- App niche details and transport-specific subfeatures
- Feature names
- Entity names
- Firebase paths, APIs, and data models
- Branding, theme, copy, and assets
- UI composition and interaction patterns

## What Must Stay Stable

- Folder structure under `lib/features/` and `lib/core/`
- Clean Architecture boundaries
- SOLID design
- Maintainable and scalable design discipline
- DI-based construction
- Bloc-driven presentation flow
- Use case driven business flow
- Test mirroring
- No business logic inside widgets
- No direct Firebase access outside bootstrap or `0_data`

## Delivery Standard

Before finishing, ensure:

- dependencies are wired
- routes are wired
- new code lives in `features/` or `core/`
- no major new logic was added to legacy folders unless it is migration glue
- features compile structurally
- tests exist for changed logic
- generated code includes maintainability-minded structure and useful comments where context is not obvious
- no architectural shortcuts were introduced

If a decision is ambiguous, choose structural consistency over speed.
