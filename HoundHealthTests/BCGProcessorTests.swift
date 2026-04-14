import Testing
@testable import HoundHealth

struct BCGProcessorTests {
    @Test
    func returnsNilForTooShortWindow() {
        let samples = (0..<100).map { i in
            AccelerometerSample(timestamp: UInt64(i), x: 0, y: 0, z: 0)
        }
        #expect(BCGProcessor.extractHeartRate(from: samples, sampleRate: 200) == nil)
    }

    // TODO: load recorded fixtures from HoundHealthTests/Fixtures/ and assert
    // extracted BPM is within ±5 of the ground truth from the vet/manual count.
    // Add tests for: clean rest, walking (should reject), sleeping, post-exercise.
}
