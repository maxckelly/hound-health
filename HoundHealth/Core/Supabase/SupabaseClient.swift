import Foundation
import Supabase

enum SupabaseEnvironment {
    case local
    case production(url: URL, anonKey: String)

    var url: URL {
        switch self {
        case .local:
            URL(string: "http://127.0.0.1:54321")!
        case .production(let url, _):
            url
        }
    }

    var anonKey: String {
        switch self {
        case .local:
            "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0"
        case .production(_, let anonKey):
            anonKey
        }
    }
}

func makeSupabaseClient(environment: SupabaseEnvironment = .local) -> SupabaseClient {
    SupabaseClient(
        supabaseURL: environment.url,
        supabaseKey: environment.anonKey,
        options: .init(auth: .init(emitLocalSessionAsInitialSession: true))
    )
}
