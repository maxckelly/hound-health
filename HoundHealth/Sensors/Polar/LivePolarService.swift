import Foundation
// TODO: import PolarBleSdk
// TODO: import RxSwift  // ← only this file may import RxSwift

/// Live Polar H10 service. Wraps the Rx-based Polar BLE SDK and bridges
/// every `Observable` to an `AsyncThrowingStream` so callers stay on
/// Swift Concurrency.
///
/// Implementation outline (fill in once Polar SDK is added via SPM):
///
/// 1. Hold a `PolarBleApi` instance configured with the features we need
///    (HR, online streaming, battery, device info — see spec.md).
/// 2. For each subscription, store the `Disposable` in a `DisposeBag` keyed
///    to the `AsyncThrowingStream.Continuation` so we can tear it down on
///    cancellation.
/// 3. Translate `RxError` and Polar SDK errors into `PolarError` at the boundary.
final class LivePolarService: PolarService, @unchecked Sendable {
    // @unchecked: holds Rx DisposeBags which aren't Sendable. Confined to
    // an internal serial queue — see `queue` below.
    private let queue = DispatchQueue(label: "com.houndhealth.polar")

    init() {
        // TODO: configure PolarBleApi with required features.
    }

    func connect(deviceId: String) async throws {
        // TODO: bridge api.connectToDevice(deviceId) → async throws.
        throw PolarError.notConnected
    }

    func disconnect() async {
        // TODO: api.disconnectFromDevice + clear DisposeBags.
    }

    func accelerometerStream(
        sampleRate: AccelerometerRate,
        range: AccelerometerRange
    ) -> AsyncThrowingStream<AccelerometerSample, Error> {
        AsyncThrowingStream { continuation in
            // TODO: subscribe to api.startAccStreaming(...).
            // For each PolarAccData sample, yield AccelerometerSample(...).
            // On error → continuation.finish(throwing: PolarError.streamFailed).
            // On termination → dispose of the Rx subscription.
            continuation.onTermination = { _ in
                // TODO: dispose
            }
        }
    }

    func batteryLevel() async throws -> Int {
        // TODO: bridge api.getBatteryLevel(deviceId) → async.
        throw PolarError.notConnected
    }
}
