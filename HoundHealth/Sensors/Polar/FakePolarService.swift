import Foundation

/// In-memory Polar service that replays a fixed accelerometer trace.
/// Use this in `#Preview`, in unit tests for view models, and during
/// development when no H10 is to hand.
final class FakePolarService: PolarService, @unchecked Sendable {
    private let trace: [AccelerometerSample]
    private let interval: Duration

    init(
        trace: [AccelerometerSample] = FakePolarService.syntheticRestingDog(),
        interval: Duration = .milliseconds(5)  // 200 Hz
    ) {
        self.trace = trace
        self.interval = interval
    }

    func connect(deviceId: String) async throws {}
    func disconnect() async {}

    func accelerometerStream(
        sampleRate: AccelerometerRate,
        range: AccelerometerRange
    ) -> AsyncThrowingStream<AccelerometerSample, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                for sample in trace {
                    if Task.isCancelled { break }
                    continuation.yield(sample)
                    try? await Task.sleep(for: interval)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    func batteryLevel() async throws -> Int { 87 }

    /// Tiny synthetic trace: a 1.5 Hz sinusoid (~90 BPM) on the Z axis.
    /// Replace with real recorded fixtures from `Tests/Fixtures/` once captured.
    static func syntheticRestingDog() -> [AccelerometerSample] {
        let sampleRate = 200
        let durationSeconds = 10
        let frequencyHz = 1.5
        let amplitude: Double = 30  // mG

        return (0..<(sampleRate * durationSeconds)).map { i in
            let t = Double(i) / Double(sampleRate)
            let z = Int32(amplitude * sin(2 * .pi * frequencyHz * t))
            return AccelerometerSample(
                timestamp: UInt64(i) * 5_000_000,
                x: 0,
                y: 0,
                z: z
            )
        }
    }
}
