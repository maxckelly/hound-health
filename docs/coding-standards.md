# Coding Standards

Style and conventions for Hound Health. Keep this short and enforceable.

## Swift language

- **Swift Concurrency over Combine.** Use `async`/`await`, `AsyncStream`, `actor`. Combine only when an Apple API forces it.
- **No RxSwift outside `Services/Polar/`.** Bridge at the boundary.
- **`@Observable` over `ObservableObject`.** We're iOS 17+; the macro is the default.
- **`let` by default**, `var` only when mutation is needed.
- **Value types by default.** Reach for `class` when you need identity, reference semantics, or `actor` isolation.
- **No force unwraps** (`!`) in app code. Permitted in tests against fixtures you control.
- **No `try!` / `fatalError` in shipped paths.** Surface errors through `throws` or a `Result`-shaped return.
- **Avoid `@unchecked Sendable`.** If you reach for it, document why in a comment on the same line.

## Naming

- Types: `UpperCamelCase`. Methods, properties, cases: `lowerCamelCase`.
- Protocols describe capability (`PolarService`), not "I"-prefixed.
- Test functions read as sentences: `@Test func detectsRestingHeartRateFromCleanTrace()`.
- Files contain one primary type and are named after it.

## SwiftUI

- Views are **dumb**. No business logic, no service calls, no `Task { }` doing real work — that lives in the view model.
- One `@Observable` view model per screen, marked `@MainActor`.
- Inject dependencies through the view model's `init`. Do not pull from `@Environment` for services.
- Provide a `#Preview` for every view, wired to `FakePolarService` / fixture data.

## Concurrency

- UI state mutation → main actor.
- Sensor processing → off-main, inside an `actor` or detached `Task`.
- Never block the main thread on signal processing or persistence.
- Cancel `Task`s on view disappear when they outlive the view's relevance.

## Error handling

- Domain errors are typed (`enum PolarError: Error`), not stringly-typed.
- Convert SDK errors at the boundary in `LivePolarService` — callers should never see an `RxError`.
- View models map errors to user-facing state (`enum LoadState { case idle, loading, loaded(T), failed(UserFacingError) }`), not raw `Error`.

## Testing

- **Swift Testing** (`import Testing`, `@Test`, `#expect`) for unit tests.
- **XCTest** only for UI tests where Swift Testing isn't supported yet.
- Pure signal-processing code is the priority test surface — feed it recorded fixtures, assert against known-good outputs.
- Fixtures live in `HoundHealthTests/Fixtures/` as `.json` or `.csv`. Keep them small; large traces go in Git LFS if we ever need them.
- Tests must be deterministic and runnable offline. Never hit the network or a real H10 in CI.

## Formatting & lint

- **swift-format** (Apple) is the formatter — config in `.swift-format`. Run `swift-format format -i -r HoundHealth HoundHealthTests` before committing.
- **SwiftLint** is the linter — config in `.swiftlint.yml`. CI fails on lint errors (warnings allowed).
- Don't hand-format. If swift-format and your aesthetic disagree, swift-format wins.

## Comments & docs

- Comment **why**, not **what**. The code already says what.
- Public types and non-obvious functions get `///` doc comments.
- TODOs include an owner or a tracking note: `// TODO: BCG peak detection — currently a stub, see spec.md §"Signal Processing"`.

## Dependencies

- Add a dependency only when the alternative is meaningfully worse than rolling it ourselves.
- Sensor I/O → Polar BLE SDK (required).
- Charts → Swift Charts (built-in).
- Don't add: Alamofire, SnapKit, third-party DI containers, Combine helper libraries.

## Domain conventions

- Heart rate units: **BPM** (`Int` for display, `Double` for math).
- Time: `Date` for wall-clock, `TimeInterval` for durations, sample timestamps as monotonic `UInt64` ns when ingesting from the SDK.
- Accelerometer: store in **mG** as the SDK reports it; convert at the display layer if needed.
- Always tag a metric with whether it came from BCG, ECG, or BLE HR — they're not interchangeable.
