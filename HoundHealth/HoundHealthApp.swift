import SwiftUI
import SwiftData
import Supabase

@main
struct HoundHealthApp: App {
    @State private var services: AppServices = .live()
    @State private var appState = AppState()
    @State private var router = AppRouter()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(services)
                .environment(appState)
                .environment(router)
        }
        .modelContainer(for: SessionRecord.self)
    }
}

/// Dependency container assembled at app launch and in previews/tests.
///
/// `@Observable` so it can be injected via `.environment(services)` and
/// pulled with `@Environment(AppServices.self)` in feature views when
/// constructing view models. The properties themselves are immutable —
/// the macro just gives us the environment hook.
@Observable
final class AppServices {
    let polar: any PolarService
    let metrics: HealthMetricsService
    let supabase: SupabaseClient

    init(polar: any PolarService, metrics: HealthMetricsService, supabase: SupabaseClient) {
        self.polar = polar
        self.metrics = metrics
        self.supabase = supabase
    }

    static func live() -> AppServices {
        let polar = LivePolarService()
        return AppServices(
            polar: polar,
            metrics: HealthMetricsService(polar: polar),
            supabase: makeSupabaseClient(environment: .local)
        )
    }

    static func preview() -> AppServices {
        let polar = FakePolarService()
        return AppServices(
            polar: polar,
            metrics: HealthMetricsService(polar: polar),
            supabase: makeSupabaseClient(environment: .local)
        )
    }
}
