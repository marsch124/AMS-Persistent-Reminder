import Foundation
import SwiftUI
import UIKit
import ReminderCore

/// Keeps the list, reads and writes it on this iPhone, and tells the nudges when anything changes.
@MainActor
final class Store: ObservableObject {
    static let shared = Store()

    @Published private(set) var list = ReminderList()
    /// The clock the screens use; moves on every 10 seconds while the app is open.
    @Published var now = Date()
    /// 0.5 (pick 27): the bar "Ticked off: …" with Undo, shown for 5 seconds after a tick on the list.
    @Published var undoOffer: UndoOffer?
    /// 0.5 (pick 28): when the iCloud copy was last written.
    @Published private(set) var cloudSavedAt: Date?

    /// Why the nudges could not be planned the last time; nil when they were.
    @Published var nudgeProblem: String?
    /// The list's file is there but could not be opened (before the first unlock after a restart). Read again before any change.
    private(set) var listUnread = false

    struct UndoOffer: Equatable { var entryID: UUID; var title: String; var stamp = UUID() }

    /// UI tests and pictures: a list in memory only, never saved, no messages planned.
    let isTesting: Bool
    /// Plans real nudges: always in use, and in the one UI test that checks a nudge pops up.
    let nudgesOn: Bool
    private let fileURL: URL
    private let backupFolder: URL

    init() {
        let args = ProcessInfo.processInfo.arguments
        isTesting = args.contains("-uiTesting")
        nudgesOn = !isTesting || args.contains("-realNudges")
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("AMSPersistentReminder", isDirectory: true)
        fileURL = base.appendingPathComponent("reminders.json")
        backupFolder = base.appendingPathComponent("Safety copies", isDirectory: true)
        if isTesting {
            // Every test run starts with nudges on (no pause left over from an earlier run).
            UserDefaults.standard.removeObject(forKey: "nudgesPausedUntil")
            UserDefaults.standard.removeObject(forKey: "nudgesPaused")
            UserDefaults.standard.removeObject(forKey: "nudgesPausedFrom")
            list = args.contains("-sample") ? Sample.list(now: now, guide: args.contains("-guide")) : ReminderList()
            shortcutNames = args.contains("-sample") ? ["Call Robin Example", "Coffee timer", "Play morning music", "Weather today"] : []
            // 0.6: the guide's pictures show invented shortcut names only.
            if args.contains("-guide") { shortcutNames = ["Coffee timer", "Call Sam", "Open the garage", "Play morning music", "Weather today"] }
        } else {
            try? FileManager.default.createDirectory(at: backupFolder, withIntermediateDirectories: true)
            let fresh = !FileManager.default.fileExists(atPath: fileURL.path)
            load()
            cloudSavedAt = CloudCopy.lastSaved
            // A fresh install (no file yet) takes the iCloud copy by itself; a list that is there is never replaced.
            if fresh, list.reminders.isEmpty, list.done.isEmpty, let c = CloudCopy.read() {
                list = c.list
                save()
            }
        }
    }

    // MARK: Changes — each one saves and re-plans the nudges

    func add(_ r: Reminder) { change { $0.add(r) } }
    func update(_ r: Reminder) { change { $0.update(r) } }
    func delete(_ id: UUID) { change { $0.delete(id) } }
    func pause(_ id: UUID, until date: Date?) { change { $0.pause(id, until: date) } }
    func pause(_ id: UUID, from: Date?, until: Date?) { change { $0.pause(id, from: from, until: until) } }
    func snooze(_ id: UUID, to date: Date) {
        guard canChange() else { hold(HeldAnswer(kind: .later, reminder: id, at: Date(), to: date)); return }
        change { $0.snooze(id, to: date) }
    }
    func bringBack(_ entryID: UUID) { change { $0.bringBack(entryID) } }

    /// Its shortcut runs: ticks it off when it is set to (with the happy buzz), and returns the link
    /// for the Shortcuts app.
    func runShortcut(_ id: UUID) -> URL? {
        guard let r = list.reminder(id), r.shortcutURL != nil else { return nil }
        var url: URL?
        let t = Date()
        change { url = $0.runShortcut(id, at: t) }
        if r.ticksWhenRun {
            Nudger.clearDelivered(for: id)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
        return url
    }

    // MARK: His shortcuts (sent back by the helper shortcut, kept for the picker)

    @Published private(set) var shortcutNames: [String] = UserDefaults.standard.stringArray(forKey: "shortcutNames") ?? []

    /// A link opened the app: the helper's list of shortcut names.
    func open(_ url: URL) {
        guard let names = ShortcutNames.read(url) else { return }
        shortcutNames = names
        if !isTesting { UserDefaults.standard.set(names, forKey: "shortcutNames") }
    }

    /// Ticks it off. Returns the Done entry's id (for Undo). On the list, it also offers the 5-second Undo bar.
    @discardableResult
    func tick(_ id: UUID) -> UUID? {
        let t = Date()
        guard canChange() else { hold(HeldAnswer(kind: .done, reminder: id, at: t)); return nil }
        var entry: DoneEntry?
        change { entry = $0.tick(id, at: t) }
        Nudger.clearDelivered(for: id)
        if let entry { undoOffer = UndoOffer(entryID: entry.id, title: entry.reminder.title) }
        return entry?.id
    }

    /// Undo from the bar.
    func undoTick(_ offer: UndoOffer) {
        undoOffer = nil
        bringBack(offer.entryID)
    }

    // MARK: Safety — replace the list with a copy (iCloud or a file); the list now is kept first

    /// Keeps the current file as a safety copy (never pruned by the daily "7 kept" rule), then replaces the list.
    func replaceList(with new: ReminderList) {
        if !isTesting, let data = try? JSONEncoder.reminders.encode(list) {
            let f = DateFormatter()
            f.dateFormat = "yyyy-MM-dd HH.mm.ss"
            let url = backupFolder.appendingPathComponent("before replacing \(f.string(from: Date())).json")
            try? data.write(to: url, options: .atomic)
        }
        undoOffer = nil
        change { $0 = new }
    }

    /// 0.5 (pick 11): the iPhone says he arrived at / left the place of this reminder: it starts nudging now.
    func reachedPlace(_ id: UUID) {
        catchUp()     // what was kept earlier goes first
        let t = Date()
        guard canChange() else { hold(HeldAnswer(kind: .place, reminder: id, at: t)); return }
        change { $0.reachedPlace(id, at: t) }
    }

    /// Skips this time of a repeating reminder (0.5).
    func skip(_ id: UUID) {
        let t = Date()
        change { $0.skip(id, at: t) }
        Nudger.clearDelivered(for: id)
    }

    // MARK: Before the first unlock after a restart

    /// False while the list cannot be opened (tried again first).
    private func canChange() -> Bool {
        if listUnread { load() }
        return !listUnread
    }

    /// Lies beside the list, but readable before the first unlock too: it holds no words, only which reminder, what and when.
    private var heldURL: URL { fileURL.deletingLastPathComponent().appendingPathComponent("held-answers.json") }

    private func heldAnswers() -> [HeldAnswer] {
        (try? Data(contentsOf: heldURL)).flatMap { try? JSONDecoder.reminders.decode([HeldAnswer].self, from: $0) } ?? []
    }

    private func hold(_ answer: HeldAnswer) {
        guard let data = try? JSONEncoder.reminders.encode(heldAnswers() + [answer]) else { return }
        guard (try? data.write(to: heldURL, options: [.atomic, .noFileProtection])) != nil else { return }
        // It is answered: its nudges stop now, not only after the unlock. After "later" the ones from the new time on stay.
        switch answer.kind {
        case .done: Nudger.clearPending(for: answer.reminder, before: .distantFuture); Nudger.clearDelivered(for: answer.reminder)
        case .later: if let to = answer.to { Nudger.clearPending(for: answer.reminder, before: to) }
        case .place: break
        }
    }

    /// The list can be opened again (iPhone unlocked, or the app starts): what was kept goes onto it, and all is planned.
    func catchUp() {
        guard !isTesting else { return }
        let wasUnread = listUnread
        guard canChange() else { return }
        let held = heldAnswers()
        if !held.isEmpty {
            change { $0.apply(held) }
            try? FileManager.default.removeItem(at: heldURL)
        } else if wasUnread {
            Nudger.plan(list.reminders)
            PlaceWatcher.shared.sync(list.reminders)
        }
    }

    private func change(_ edit: (inout ReminderList) -> Void) {
        now = Date()
        guard canChange() else { return }     // never an empty list over the real one
        var copy = list
        edit(&copy)
        list = copy
        save()
        Nudger.plan(list.reminders)
        PlaceWatcher.shared.sync(list.reminders)
    }

    /// Called when the app comes to the front: the clock, the tidy-up and the nudge plan.
    func refresh() {
        now = Date()
        if !isTesting {
            load()
            catchUp()
            var copy = list
            copy.forgetDone(olderThan: 30, at: now)
            if copy != list { list = copy; save() }
        }
        Nudger.plan(list.reminders)
        PlaceWatcher.shared.sync(list.reminders)
    }

    // MARK: The file

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else {
            listUnread = FileManager.default.fileExists(atPath: fileURL.path) && list == ReminderList()
            return
        }
        listUnread = false
        if let read = try? JSONDecoder.reminders.decode(ReminderList.self, from: data) {
            list = read
        } else {
            // Never overwrite a file we could not read: put it aside first.
            let aside = fileURL.deletingLastPathComponent()
                .appendingPathComponent("reminders-unreadable-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.copyItem(at: fileURL, to: aside)
        }
    }

    private func save() {
        guard !isTesting else { return }
        guard let data = try? JSONEncoder.reminders.encode(list) else { return }
        try? data.write(to: fileURL, options: .atomic)
        keepSafetyCopy(data)
        if let at = CloudCopy.write(list) { cloudSavedAt = at }
    }

    /// One safety copy a day, the last 7 days kept.
    private func keepSafetyCopy(_ data: Data) {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        let today = backupFolder.appendingPathComponent("reminders \(f.string(from: Date())).json")
        try? data.write(to: today, options: .atomic)
        let copies = (try? FileManager.default.contentsOfDirectory(at: backupFolder, includingPropertiesForKeys: nil)) ?? []
        let old = copies.filter { $0.lastPathComponent.hasPrefix("reminders ") }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }.dropFirst(7)
        old.forEach { try? FileManager.default.removeItem(at: $0) }
    }
}

extension JSONEncoder {
    static let reminders: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return e
    }()
}

extension JSONDecoder {
    static let reminders: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()
}

/// The made-up list for UI tests and pictures (never his real data).
enum Sample {
    /// `guide` (0.6): the guide's pictures, taken late in the day too — the Today ones stay within the next hour.
    static func list(now: Date, guide: Bool = false) -> ReminderList {
        let cal = Calendar.current
        let tomorrow = cal.date(byAdding: .day, value: 1, to: now)!
        if guide {
            var g = list(now: now)
            for i in g.reminders.indices {
                if g.reminders[i].title == "Call the dentist" { g.reminders[i].due = now.addingTimeInterval(25 * 60) }
                if g.reminders[i].title == "Water the plants" { g.reminders[i].due = now.addingTimeInterval(50 * 60); g.reminders[i].colour = .blue }
            }
            return g
        }
        var l = ReminderList(reminders: [
            Reminder(title: "Take vitamins", due: now.addingTimeInterval(-12 * 60), repeats: .daily, nudgeMinutes: 5, colour: .green),
            Reminder(title: "Call the dentist", due: now.addingTimeInterval(2 * 3600), nudgeMinutes: 10, shortcut: "Call dentist"),
            Reminder(title: "Water the plants", due: now.addingTimeInterval(5 * 3600), repeats: .weekly, nudgeMinutes: 15, colour: .teal),
            Reminder(title: "Pay the parking", due: at(hour: 9, minute: 0, on: tomorrow), nudgeMinutes: 15),
        ])
        l.done = [
            DoneEntry(reminder: Reminder(title: "Book the car service", due: now.addingTimeInterval(-3 * 3600)), doneAt: now.addingTimeInterval(-3 * 3600 + 60), nudges: 1),
            DoneEntry(reminder: Reminder(title: "Morning walk", due: now.addingTimeInterval(-2 * 3600)), doneAt: now.addingTimeInterval(-2 * 3600 + 11 * 60), nudges: 3),
        ]
        return l
    }
}
