import Foundation
// TODO: import Accelerate when implementing the real bandpass + peak detection.

/// Pure (no I/O, no async) ballistocardiography processor.
///
/// Takes a window of accelerometer samples and tries to extract a heart
/// rate from the J-wave peaks in the 1–3 Hz band. See `spec.md` §"BCG
/// Heart Rate Detection" for the underlying signal model and validation
/// references.
///
/// **Pure by design** — no shared state, no captured I/O. Easy to test
/// against recorded fixtures.
enum BCGProcessor {
    struct Result: Equatable, Sendable {
        let bpm: Int
        /// 0...1, based on signal quality / motion artifact estimation.
        let confidence: Double
    }

    /// Extract a heart rate estimate from the given window. Returns nil if
    /// the window is too short, too noisy, or motion-corrupted.
    ///
    /// - Parameters:
    ///   - samples: time-ordered accelerometer samples (any axes; impl picks).
    ///   - sampleRate: samples per second (typically 200).
    static func extractHeartRate(
        from samples: [AccelerometerSample],
        sampleRate: Int
    ) -> Result? {
        // TODO: real implementation
        // 1. Pick most-energetic axis (typically Z when sensor is neck-mounted).
        // 2. Bandpass filter 1–3 Hz with vDSP biquad.
        // 3. Reject window if motion energy in 3–10 Hz band exceeds threshold.
        // 4. Peak-detect J-waves; convert mean inter-peak interval to BPM.
        // 5. Confidence = SNR-based score.
        //
        // Dog resting HR per spec: 60–140 BPM. Reject anything outside
        // 30–220 BPM as obviously wrong.
        guard samples.count >= sampleRate * 6 else { return nil }
        return nil
    }
}
