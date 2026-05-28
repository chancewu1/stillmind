import Foundation
import SwiftData

@Model
final class BreathingSession {
    var id: UUID
    var date: Date
    var durationMinutes: Int
    var feeling: String

    init(durationMinutes: Int, feeling: String) {
        self.id = UUID()
        self.date = Date()
        self.durationMinutes = durationMinutes
        self.feeling = feeling
    }
}

@Model
final class JournalEntry {
    var id: UUID
    var date: Date
    var happiness: String
    var anxiety: String
    var pursuit: String

    init(happiness: String, anxiety: String, pursuit: String) {
        self.id = UUID()
        self.date = Date()
        self.happiness = happiness
        self.anxiety = anxiety
        self.pursuit = pursuit
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
}

@Model
final class AttachmentRecord {
    var id: UUID
    var date: Date
    var attachment: String
    var canSurvive: Bool
    var source: String
    var reflection: String

    init(attachment: String, canSurvive: Bool, source: String, reflection: String) {
        self.id = UUID()
        self.date = Date()
        self.attachment = attachment
        self.canSurvive = canSurvive
        self.source = source
        self.reflection = reflection
    }
}
