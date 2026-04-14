# Architecture

High-level shape of the Hound Health iOS app. Pair this with `spec.md` (domain) and `coding-standards.md` (style).

## Layered view

```
┌──────────────────────────────────────────────────────┐
│ Views (SwiftUI)                                      │  Features/*/...View.swift
│  - Dumb. Bind to view model. No business logic.      │
├──────────────────────────────────────────────────────┤
│ View Models (@Observable, @MainActor)                │  Features/*/...ViewModel.swift
│  - Hold UI state. Call services via protocols.       │
│  - Translate domain → view-friendly shape.           │
├──────────────────────────────────────────────────────┤
│ Services (protocols + live impls)                    │  Services/
│  - PolarService: sensor I/O (wraps Rx → AsyncStream) │
│  - PersistenceService: SwiftData reads/writes        │
│  - HealthMetricsService: orchestrates pipelines      │
├──────────────────────────────────────────────────────┤
│ Pure domain (no I/O, no async)                       │  SignalProcessing/, Models/
│  - BCG extraction, filters, peak detection           │
│  - Activity classification                           │
│  - Plain structs, deterministic, easy to test        │
├──────────────────────────────────────────────────────┤
│ Backend (Supabase)                                   │  supabase/
│  - Auth, Postgres, Storage, Edge Functions           │
│  - Local dev via Supabase CLI + Docker               │
│  - Migrations in supabase/migrations/                │
└──────────────────────────────────────────────────────┘
```

## The Rx boundary

The Polar BLE SDK is RxSwift-based. We isolate Rx behind `PolarService` so the rest of the app can stay on Swift Concurrency.

```swift
protocol PolarService {
    func connect(deviceId: String) async throws
    func disconnect() async
    func accelerometerStream() -> AsyncThrowingStream<AccelerometerSample, Error>
    func batteryLevel() async throws -> Int
}
```

The live implementation (`LivePolarService`) holds `DisposeBag`s and bridges each `Observable` to an `AsyncThrowingStream` using a continuation. **Nothing outside `Services/Polar/` should `import RxSwift`.**

Why: keeps view models and tests free of Rx schedulers, makes it trivial to swap in a `FakePolarService` that replays recorded sensor traces.

## Data flow (sensor → UI)

```
Polar H10 ──BLE──▶ LivePolarService (Rx → AsyncStream)
                          │
                          ▼
                  HealthMetricsService (actor)
                   ├─ buffers samples
                   ├─ calls BCGProcessor (pure)
                   ├─ calls ActivityClassifier (pure)
                   └─ writes results to PersistenceService
                          │
                          ▼
                  SwiftData store ──▶ ViewModel ──▶ SwiftUI View
```

Key invariants:
- Sample ingestion runs **off the main actor** inside `HealthMetricsService` (an `actor`).
- Pure processors take `[AccelerometerSample]` and return value types — no captured state, no I/O.
- Persisted writes happen in batches (don't write per sample).

## Module layout

Feature code lives under `Modules/<Feature>/`. Shared infrastructure — the
navigation shell, design system, sensor stack, signal processing, and
SwiftData models — lives outside `Modules/` so feature modules can depend
on it without depending on each other.

```
HoundHealth/
├── HoundHealthApp.swift          App entry point, dependency wiring (AppServices)
├── Info.plist
│
├── AppShell/                     Navigation root and top-level app state
│   ├── AppState.swift                @Observable: isAuthenticated, signIn/signOut
│   ├── AppRouter.swift               @Observable: selectedTab + per-tab typed paths
│   ├── AppTab.swift                  enum of tabs in the authenticated experience
│   ├── RootView.swift                hard swap: AuthWall ↔ MainTabView
│   └── MainTabView.swift             TabView host; each tab wraps a NavigationStack
│
├── DesignSystem/                 Shared visual language
│   └── Theme.swift                   colors, typography, gradients, button styles
│
├── Core/                         Shared data and infrastructure
│   └── Models/                       plain value types + SwiftData @Model
│       ├── AccelerometerSample.swift
│       ├── HeartRateSample.swift
│       └── SessionRecord.swift       SwiftData @Model
│
├── Sensors/                      Shared sensor stack (used by feature modules)
│   ├── Polar/
│   │   ├── PolarService.swift            protocol
│   │   ├── LivePolarService.swift        Rx → async bridge (only file that imports RxSwift)
│   │   └── FakePolarService.swift        replays recorded traces, used in previews + tests
│   ├── SignalProcessing/
│   │   └── BCGProcessor.swift            pure: accelerometer → heart rate
│   └── HealthMetrics/
│       └── HealthMetricsService.swift    actor; orchestrates pipelines
│
└── Modules/                      Feature modules — one folder per feature
    └── Auth/
        └── Screens/
            ├── AuthWallScreen.swift
            └── AuthWallViewModel.swift
```

**Per-module conventions:**

- Each feature module owns its screens under `Screens/` (flat — screen +
  view model side by side; promote to a `Screens/<Name>/` subfolder once a
  screen grows child components).
- Screens are named `<Name>Screen.swift` (PascalCase, `Screen` suffix —
  not `View`). View models are named `<Name>ViewModel.swift`.
- Feature-owned services (e.g. an `AuthService`) live in
  `Modules/<Feature>/Services/`. Cross-cutting infra does not — put that
  in `Sensors/`, `Core/`, etc.
- Each module with navigable screens defines its own `Route` enum
  alongside its screens (e.g. `Modules/Dogs/DogsRoute.swift`) and gets a
  matching typed path on `AppRouter` plus a `NavigationStack` in
  `MainTabView`. Route enums stay *per feature* so `AppRouter` never grows
  a mega-enum.
- Feature modules may depend on `Core`, `Sensors`, `DesignSystem`, and
  `AppShell`, but not on each other's internals. Cross-feature navigation
  goes through `AppRouter`.

## Dependency injection

Wire concrete services in `HoundHealthApp.swift` and pass them down via initializer injection / `.environment`. No DI container, no service locators, no singletons.

```swift
@main
struct HoundHealthApp: App {
    @State private var services = AppServices.live()  // or .preview() in #Preview
    var body: some Scene {
        WindowGroup {
            DashboardView(viewModel: DashboardViewModel(services: services))
        }
    }
}
```

## Background BLE

Per spec, the app declares `bluetooth-central` background mode and `NSBluetoothAlwaysUsageDescription`. iOS will throttle background streaming — when the app backgrounds, `HealthMetricsService` should switch to **burst sampling** (200 Hz for ~30 s every few minutes) instead of continuous streaming, and consider the H10's on-device recording as a fallback for long stretches out of BLE range.

## Backend (Supabase)

The backend is a Supabase project in `supabase/`, run locally via Docker during development.

```
supabase/
├── config.toml       Project configuration (ports, auth settings, etc.)
├── migrations/       SQL migrations (applied in order)
├── functions/        Deno edge functions
└── seed.sql          Test data loaded on db reset
```

The iOS app will communicate with Supabase via the `supabase-swift` SDK (not yet added to the project). The Supabase client will be wrapped behind service protocols following the same pattern as `PolarService` — a protocol in the feature's `Services/` folder, a live implementation using the SDK, and a fake for tests/previews.

Key local endpoints:
- **API:** `http://127.0.0.1:54321`
- **Database:** `postgresql://postgres:postgres@127.0.0.1:54322/postgres`
- **Studio:** `http://127.0.0.1:54323`
- **Mailpit:** `http://127.0.0.1:54324`

## Testing strategy

- **Pure modules** (`SignalProcessing/`, `Models/`) — unit tests with recorded `.json`/`.csv` sensor traces as fixtures. Most of the test surface lives here.
- **Services** — test against `FakePolarService` that replays the same fixtures.
- **View models** — test with fake services + assert published state.
- **Views** — SwiftUI previews + occasional snapshot tests; no exhaustive UI tests.
