import Foundation

/// What happened while the list could not be opened (the iPhone was restarted and not unlocked yet): a button on a nudge,
/// or a place reached. Kept in a small file and put on the list as soon as it opens.
public struct HeldAnswer: Codable, Equatable, Sendable {
    public enum Kind: String, Codable, Sendable { case done, later, place }
    public var kind: Kind
    public var reminder: UUID
    /// When it happened.
    public var at: Date
    /// "Later" only: the new time.
    public var to: Date?

    public init(kind: Kind, reminder: UUID, at: Date, to: Date? = nil) {
        self.kind = kind; self.reminder = reminder; self.at = at; self.to = to
    }
}

extension ReminderList {
    /// Puts them on the list in the order they happened. One for a reminder that is gone changes nothing.
    /// A "done" or "later" counts only when the reminder's time had come, and a reminder is ticked off once at most.
    /// Safe to do twice (the app stopped after the list was saved, before the file was removed): nothing moves again.
    public mutating func apply(_ held: [HeldAnswer]) {
        var ticked: Set<UUID> = []
        for h in held {
            guard let r = reminder(h.reminder), !done.contains(where: { $0.reminder.id == r.id && $0.doneAt >= h.at }) else { continue }
            switch h.kind {
            case .done: if r.due <= h.at, ticked.insert(r.id).inserted { tick(r.id, at: h.at) }
            case .later: if let to = h.to, r.due <= h.at { snooze(h.reminder, to: to) }
            case .place: reachedPlace(h.reminder, at: h.at)
            }
        }
    }
}
