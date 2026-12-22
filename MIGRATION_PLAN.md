# GaBUS Migration Plan

Last updated: 2026-03-28

## Objective

Migrate GaBUS from the legacy `screens/widgets/providers` structure into the Pasugo-style target architecture:

- `lib/core/`
- `lib/features/`
- Clean Architecture layers:
  - `0_data`
  - `1_domain`
  - `2_presentation`

The migration must keep the app usable while progressively removing direct Firebase access, business logic in widgets, and legacy provider-driven app structure.

## Current Status

### Completed

- Architecture scaffold created under `lib/core/` and `lib/features/`
- Dependency injection bootstrap established in `lib/dependencies_injection.dart`
- Passenger auth sign-in migrated to feature auth
- Passenger registration and forgot-password migrated to feature auth
- Splash/session verification migrated off legacy `AuthProvider`
- Legacy `AuthProvider` removed
- Logout/session mutation moved behind feature auth use case
- Passenger wallet read-side access added under `features/passenger/wallet`
- Latest passenger booking read-side access added under `features/passenger/booking`
- Legacy passenger wallet/booking/logout UI rewired to feature access points

### In Progress

- Passenger wallet write-side migration
- Passenger booking write-side migration

### Pending

- Passenger profile migration
- Shared schedules/routes/travel core extraction
- Driver feature migration
- Admin feature migration
- Final legacy removal and hardening

## Working Rules

1. Do not add new business logic to `lib/screens/`, `lib/widgets/`, `lib/providers/`, `lib/admin/`, or `lib/bus/`.
2. All new logic must land in `lib/features/` or `lib/core/`.
3. Legacy files may be touched only for wrappers, adapters, migration glue, or bug fixes.
4. Migrate by business capability, not by file.
5. Each phase should end with verification:
   - `dart analyze`
   - targeted `flutter test`
   - old path reduced or wrapped

## Phase Roadmap

## Phase 1: Foundation And Target Structure
Status: `completed`

### Goals

- Establish the target folder structure
- Introduce DI and bootstrap boundaries
- Define the repo-wide architecture contract

### Delivered

- `AGENTS.md`
- `lib/core/`
- `lib/features/`
- `lib/dependencies_injection.dart`
- test mirroring structure under `test/features/`

### Exit Criteria

- new work has a clear target location
- DI exists for migrated features
- architecture contract is documented

## Phase 2: Auth And Session Boundary
Status: `completed`

### Goals

- Make `features/auth` the owner of passenger auth flows
- Remove legacy provider-based auth bridging
- Keep route names and visible behavior stable

### Delivered

- passenger login, register, forgot password
- current session access
- email verification refresh
- logout use case
- legacy auth screen wrappers
- removal of `lib/providers/auth_provider.dart`

### Remaining For This Area

- optional future session cubit/bloc for app-wide auth state
- removal of dead methods from legacy `AuthService` after dependent writes are migrated

### Exit Criteria

- no legacy `AuthProvider`
- no direct `FirebaseAuth.signOut()` in passenger UI
- auth flows operate through feature-layer use cases/repositories

## Phase 3: Passenger Read-Side Extraction
Status: `completed`

### Goals

- Move passenger read concerns out of legacy widgets/screens
- Put wallet and latest booking reads behind feature repositories/use cases

### Delivered

- wallet balance read access
- wallet transaction history stream access
- booking charge history stream access
- latest passenger booking stream access
- legacy passenger widgets rewired to feature access helpers

### Main Feature Areas

- `lib/features/passenger/wallet/`
- `lib/features/passenger/booking/`

### Exit Criteria

- passenger wallet/booking reads no longer depend on direct Firebase calls inside legacy UI for these migrated paths
- read-side feature tests exist

## Phase 4: Passenger Wallet Write Side
Status: `in_progress`

### Goals

- Move wallet mutations into `features/passenger/wallet`
- Remove wallet write logic from legacy screens/services

### Scope

- cash in / top up
- add wallet funds
- deduct fare from wallet
- refund credit application
- wallet history persistence rules

### Current Legacy Sources

- `lib/screens/wallet_screens.dart`
- `lib/screens/pay_now_screen.dart`
- `lib/screens/authentication/users/auth_service.dart`
- refund logic in `lib/widgets/booking_card.dart`

### Work Items

- add wallet write repository contract
- extract wallet mutation data source methods
- create use cases for:
  - top up wallet
  - deduct from wallet
  - apply refund credit
- move wallet write orchestration out of `AuthService`
- rewire `WalletScreen` and payment flow to wallet use cases
- add repository and use case tests

### Exit Criteria

- `AuthService` no longer owns wallet behavior
- `WalletScreen` does not perform wallet business logic directly
- fare deduction and top-up flows are use case driven

## Phase 5: Passenger Booking Write Side
Status: `in_progress`

### Goals

- Move booking mutations and cancellation rules into `features/passenger/booking`
- Remove booking/refund business logic from widgets

### Scope

- create booking transaction record
- mirror booking to `allTransactions`
- cancel booking
- refund computation
- seat release/update in Realtime Database
- booking receipt persistence

### Current Legacy Sources

- `lib/screens/pay_now_screen.dart`
- `lib/widgets/booking_card.dart`
- `lib/providers/receipt_provider.dart`
- seat and route providers involved in payment/cancellation flow

### Work Items

- create booking write repository contract
- extract payment confirmation write logic
- extract cancellation + refund use case
- centralize Realtime Database seat update paths
- move receipt/booking write orchestration out of UI callbacks
- add tests for:
  - successful booking write
  - insufficient balance handling
  - cancellation refund rule
  - seat release/update orchestration

### Exit Criteria

- `booking_card.dart` is no longer executing booking business logic
- `pay_now_screen.dart` is orchestration only
- booking mutation rules live in use cases/repositories

## Phase 6: Passenger Profile
Status: `pending`

### Goals

- Create `features/passenger/profile`
- Move profile/account behavior out of legacy screen code

### Scope

- load profile
- update profile
- change password
- email/profile verification actions if needed

### Current Legacy Sources

- `lib/screens/edit_profile_screen.dart`
- `lib/screens/verification/verification_screen.dart`

### Exit Criteria

- no direct Firestore profile writes in legacy profile UI
- profile logic covered by feature tests

## Phase 7: Shared Travel Core
Status: `pending`

### Goals

- Extract shared route/schedule/travel concepts into reusable feature/core modules
- Reduce repeated transport logic across passenger, driver, and admin sides

### Scope

- route metadata
- schedules
- terminals/stops
- shared trip/time formatting rules where appropriate
- shared travel entities

### Current Legacy Sources

- route/schedule providers
- booking-related schedule screens
- driver/admin schedule consumers

### Exit Criteria

- duplicated travel metadata logic is centralized
- passenger/driver/admin flows reuse common travel abstractions

## Phase 8: Driver Migration
Status: `pending`

### Goals

- Migrate driver flows into:
  - `features/driver/trip_management`
  - `features/driver/earnings`

### Scope

- driver auth
- bus setup/forms
- route activation
- seat occupancy handling
- driver receipts and earnings

### Current Legacy Sources

- `lib/bus/`

### Exit Criteria

- driver behavior no longer depends on `lib/bus/` as the main business layer
- new driver logic follows the same DI/use case/repository pattern

## Phase 9: Admin Migration
Status: `pending`

### Goals

- Migrate admin flows into:
  - `features/admin/verification`
  - `features/admin/earnings`
  - `features/admin/fleet_tracking`

### Scope

- admin auth
- verification review
- system earnings dashboards
- fleet/bus tracking

### Current Legacy Sources

- `lib/admin/`

### Exit Criteria

- admin behavior is feature-owned
- admin side no longer grows through legacy folders

## Phase 10: Legacy Removal And Hardening
Status: `pending`

### Goals

- Remove dead legacy paths
- make the feature-first structure the real app architecture
- tighten quality gates

### Work Items

- delete unused wrappers/providers/services
- remove dead auth methods from `AuthService`
- remove dead wallet/booking legacy paths after mutation migration
- add CI checks for analyze and tests
- gradually fix inherited info-level lint debt

### Exit Criteria

- legacy folders are migration remnants, not active business owners
- feature-first structure is the default for all new work
- CI protects architecture and regressions

## Recommended Execution Order From Today

1. Finish Phase 4: passenger wallet write side
2. Finish Phase 5: passenger booking write side
3. Do Phase 6: passenger profile
4. Then Phase 7: shared travel core
5. Then Phase 8 and Phase 9: driver and admin migration
6. End with Phase 10: legacy removal and hardening

## Definition Of Done Per Phase

A phase is considered done only when:

- the business capability has a feature owner under `lib/features/`
- Firebase access for that capability is inside `0_data`
- UI calls use cases or feature access points, not raw Firebase
- DI is wired
- targeted tests exist
- legacy path is reduced to wrapper/adaptor level or removed
