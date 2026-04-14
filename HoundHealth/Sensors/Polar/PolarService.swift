import Foundation

/// Sensor I/O contract. The live implementation wraps the RxSwift-based
/// Polar BLE SDK and exposes Swift Concurrency primitives only.
///
/// **Rule:** nothing outside `Services/Polar/` may import RxSwift. Add new
/// streams here as `AsyncThrowingStream` and bridge inside `LivePolarService`.
protocol PolarService: Sendable {
    func connect(deviceId: String) async throws
    func disconnect() async

    /// Continuous accelerometer stream. Configure rate/range via `start`.
    func accelerometerStream(
        sampleRate: AccelerometerRate,
        range: AccelerometerRange
    ) -> AsyncThrowingStream<AccelerometerSample, Error>

    func batteryLevel() async throws -> Int
}

enum AccelerometerRate: Int, Sendable {
    case hz25 = 25, hz50 = 50, hz100 = 100, hz200 = 200
}

enum AccelerometerRange: Int, Sendable {
    case g2 = 2, g4 = 4, g8 = 8
}

enum PolarError: Error, Sendable {
    case notConnected
    case deviceUnreachable(deviceId: String)
    case streamFailed(underlying: String)
    case unsupportedFeature
}
