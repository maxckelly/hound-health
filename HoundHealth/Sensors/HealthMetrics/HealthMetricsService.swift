import Foundation

/// Orchestrates sensor capture → signal processing → metric output.
///
/// Lives off the main actor (it's an `actor`) so the BCG/respiration
/// pipelines can run without blocking the UI. View models await its
/// async API; persisted writes are batched, not per-sample.
actor HealthMetricsService {
    private let polar: any PolarService
    private var buffer: [AccelerometerSample] = []
    private var streamTask: Task<Void, Never>?

    init(polar: any PolarService) {
        self.polar = polar
    }

    /// Begin capturing accelerometer data and emitting heart-rate samples
    /// derived via BCG. Per spec, we burst-sample at 200 Hz / ±4G for BCG.
    func startBCGCapture() -> AsyncStream<HeartRateSample> {
        AsyncStream { continuation in
            let task = Task {
                let stream = await polar.accelerometerStream(
                    sampleRate: .hz200,
                    range: .g4
                )
                do {
                    for try await sample in stream {
                        await self.append(sample)
                        if let hr = await self.tryExtractHeartRate() {
                            continuation.yield(hr)
                        }
                    }
                } catch {
                    // TODO: surface PolarError to caller via a separate channel.
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    func stop() {
        streamTask?.cancel()
        streamTask = nil
        buffer.removeAll(keepingCapacity: false)
    }

    // MARK: - Internal

    private func append(_ sample: AccelerometerSample) {
        buffer.append(sample)
        // Keep ~30s window at 200 Hz = 6000 samples.
        if buffer.count > 6_000 {
            buffer.removeFirst(buffer.count - 6_000)
        }
    }

    /// Run BCG extraction over the current window. Returns nil if there
    /// isn't enough data, or the dog is moving too much for a clean read.
    private func tryExtractHeartRate() -> HeartRateSample? {
        guard buffer.count >= 1_200 else { return nil }  // ≥6s @ 200Hz
        let result = BCGProcessor.extractHeartRate(from: buffer, sampleRate: 200)
        guard let result else { return nil }
        return HeartRateSample(
            timestamp: Date(),
            bpm: result.bpm,
            source: .bcg,
            confidence: result.confidence
        )
    }
}
