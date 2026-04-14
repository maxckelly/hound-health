import Foundation
import SwiftData

/// A persisted recording session — one continuous stretch of sensor capture.
@Model
final class SessionRecord {
    var id: UUID
    var startedAt: Date
    var endedAt: Date?
    var deviceId: String
    /// Average BCG-derived heart rate over the session, if computed.
    var averageBpm: Int?
    /// Notes/tags entered by the user.
    var notes: String

    init(
        id: UUID = UUID(),
        startedAt: Date,
        endedAt: Date? = nil,
        deviceId: String,
        averageBpm: Int? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.deviceId = deviceId
        self.averageBpm = averageBpm
        self.notes = notes
    }
}
