import Foundation

/// One 3-axis accelerometer reading from the Polar H10.
/// Units are milli-G (mG) as reported by the Polar SDK.
struct AccelerometerSample: Equatable, Sendable {
    /// Monotonic device timestamp in nanoseconds.
    let timestamp: UInt64
    let x: Int32
    let y: Int32
    let z: Int32
}
