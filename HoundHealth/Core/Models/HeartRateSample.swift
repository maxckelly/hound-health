import Foundation

/// A heart rate measurement, tagged with its provenance so we never confuse
/// BCG-derived HR with skin-contact ECG/BLE HR.
struct HeartRateSample: Equatable, Sendable {
    enum Source: String, Sendable {
        case bcg          // extracted from accelerometer ballistocardiography
        case ecg          // raw single-lead ECG, requires skin contact
        case bleHrService // standard BLE HR characteristic — unreliable on dogs
    }

    let timestamp: Date
    let bpm: Int
    let source: Source
    /// 0...1 confidence from the extractor; nil if not applicable.
    let confidence: Double?
}
