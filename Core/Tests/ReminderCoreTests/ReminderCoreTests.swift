import XCTest
@testable import ReminderCore

/// One small test per rule.
final class ReminderCoreTests: XCTestCase {
    var cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Stockholm")!
        return c
    }()

    func d(_ day: Int, _ hour: Int, _ minute: Int = 0, month: Int = 11) -> Date {
        cal.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
    }

    func testNudgesAreCountedFromTheDueTime() {
        let r = Reminder(title: "Vitamins", due: d(19, 8), nudgeMinutes: 5)
        XCTAssertEqual(r.nudgesSoFar(at: d(19, 7, 59)), 0)
        XCTAssertEqual(r.nudgesSoFar(at: d(19, 8)), 1)
        XCTAssertEqual(r.nudgesSoFar(at: d(19, 8, 12)), 3)
        XCTAssertEqual(r.nextNudge(after: d(19, 8, 12)), d(19, 8, 15))
    }

    func testTickingAOneOffMovesItToDone() {
        var list = ReminderList(reminders: [Reminder(title: "Call", due: d(19, 11), nudgeMinutes: 10)])
        let id = list.reminders[0].id
        let e = list.tick(id, at: d(19, 11, 25), calendar: cal)
        XCTAssertTrue(list.reminders.isEmpty)
        XCTAssertEqual(list.done.count, 1)
        XCTAssertEqual(e?.nudges, 3)
        XCTAssertEqual(e?.howText, "After 3 nudges")
    }

    func testTickingARepeatingOneMovesItOn() {
        var list = ReminderList(reminders: [Reminder(title: "Stretch", due: d(19, 21), repeats: .daily)])
        list.tick(list.reminders[0].id, at: d(19, 21, 3), calendar: cal)
        XCTAssertEqual(list.reminders[0].due, d(20, 21))
        // Ticked early (before its time) a weekly one still moves on a week.
        var w = ReminderList(reminders: [Reminder(title: "Plants", due: d(19, 18), repeats: .weekly)])
        w.tick(w.reminders[0].id, at: d(19, 9), calendar: cal)
        XCTAssertEqual(w.reminders[0].due, d(26, 18))
        XCTAssertEqual(w.done.first?.howText, "On time")
    }

    func testMonthlyKeepsItsDay() {
        let r = Reminder(title: "Rent", due: cal.date(from: DateComponents(year: 2027, month: 1, day: 31, hour: 9))!, repeats: .monthly)
        let feb = r.nextOccurrence(after: r.due, calendar: cal)!
        XCTAssertEqual(cal.component(.day, from: feb), 28)
        let afterFeb = r.nextOccurrence(after: feb, calendar: cal)!
        XCTAssertEqual(cal.component(.day, from: afterFeb), 31)
    }

    func testBringBackUndoesATick() {
        var list = ReminderList(reminders: [
            Reminder(title: "One-off", due: d(19, 8)),
            Reminder(title: "Daily", due: d(19, 9), repeats: .daily),
        ])
        let a = list.tick(list.reminders[0].id, at: d(19, 10), calendar: cal)!
        let b = list.tick(list.reminders[0].id, at: d(19, 10), calendar: cal)!
        list.bringBack(a.id)
        list.bringBack(b.id)
        XCTAssertTrue(list.done.isEmpty)
        XCTAssertEqual(list.reminders.map(\.due).sorted(), [d(19, 8), d(19, 9)])
    }

    func testSectionsAndTodayCounts() {
        var list = ReminderList(reminders: [
            Reminder(title: "Waiting", due: d(19, 8)),
            Reminder(title: "Today", due: d(19, 18)),
            Reminder(title: "Tomorrow", due: d(20, 9)),
            Reminder(title: "Later", due: d(25, 9)),
        ])
        list.done = [DoneEntry(reminder: Reminder(title: "x", due: d(19, 7)), doneAt: d(19, 7, 30), nudges: 1),
                     DoneEntry(reminder: Reminder(title: "y", due: d(18, 7)), doneAt: d(18, 7, 30), nudges: 1)]
        let s = list.sections(at: d(19, 9), calendar: cal)
        XCTAssertEqual([s.waiting, s.today, s.tomorrow, s.later].map { $0.map(\.title) },
                       [["Waiting"], ["Today"], ["Tomorrow"], ["Later"]])
        let c = list.todayCounts(at: d(19, 9), calendar: cal)
        XCTAssertEqual(c.done, 1)
        XCTAssertEqual(c.toGo, 2)
    }

    func testQuickTimesAndTheEveningRule() {
        XCTAssertEqual(QuickTime.evening.date(from: d(19, 9), calendar: cal), d(19, 19))
        XCTAssertEqual(QuickTime.evening.title(at: d(19, 9), calendar: cal), "This evening")
        XCTAssertEqual(QuickTime.evening.date(from: d(19, 20), calendar: cal), d(20, 19))
        XCTAssertEqual(QuickTime.evening.title(at: d(19, 20), calendar: cal), "Tomorrow evening")
        XCTAssertEqual(QuickTime.tomorrowMorning.date(from: d(19, 23), calendar: cal), d(20, 8))
        XCTAssertEqual(QuickTime.inTenMinutes.date(from: d(19, 9, 3), calendar: cal), d(19, 9, 13))
    }

    func testThePlanTakesTheEarliestNudgesAcrossAllReminders() {
        let a = Reminder(title: "A", due: d(19, 8), nudgeMinutes: 5)
        let b = Reminder(title: "B", due: d(19, 8, 7), nudgeMinutes: 10)
        let p = NudgePlan.plan([a, b], from: d(19, 8, 6), limit: 4)
        XCTAssertEqual(p.map(\.date), [d(19, 8, 7), d(19, 8, 10), d(19, 8, 15), d(19, 8, 17)])
        XCTAssertEqual(p.map(\.number), [1, 3, 4, 2])
        XCTAssertEqual(NudgePlan.plan([a, b], from: d(19, 9)).count, NudgePlan.limit)
    }

    func testWords() {
        XCTAssertEqual([1, 2, 3, 4, 11, 12, 21, 22, 113].map(Words.ordinal),
                       ["1st", "2nd", "3rd", "4th", "11th", "12th", "21st", "22nd", "113th"])
        let r = Reminder(title: "Vitamins", due: d(19, 8), nudgeMinutes: 5)
        XCTAssertEqual(Words.rowLine(r, at: d(19, 8, 12), calendar: cal), "Nudging every 5 min · 3rd nudge")
        let w = Reminder(title: "Plants", due: d(19, 18), repeats: .weekly)
        XCTAssertEqual(Words.rowLine(w, at: d(19, 9), calendar: cal), "Every Thursday")
    }

    func testAnOldOrDamagedFileStillReads() throws {
        let json = #"{"reminders":[{"title":"Only a title"}],"somethingNew":1}"#
        let list = try JSONDecoder().decode(ReminderList.self, from: Data(json.utf8))
        XCTAssertEqual(list.reminders.first?.title, "Only a title")
        XCTAssertEqual(list.reminders.first?.nudgeMinutes, 5)
        XCTAssertTrue(list.done.isEmpty)
    }

    func testOldDoneEntriesAreTidiedAway() {
        var list = ReminderList()
        list.done = [DoneEntry(reminder: Reminder(title: "old", due: d(1, 8, month: 10)), doneAt: d(1, 8, month: 10), nudges: 1),
                     DoneEntry(reminder: Reminder(title: "new", due: d(18, 8)), doneAt: d(18, 8), nudges: 1)]
        list.forgetDone(olderThan: 30, at: d(19, 9), calendar: cal)
        XCTAssertEqual(list.done.map(\.reminder.title), ["new"])
    }

    // 0.6.1: what happened before the first unlock goes onto the list later, with its own time; one that is gone changes nothing.
    func testHeldAnswersGoOntoTheList() throws {
        var list = ReminderList()
        let a = Reminder(title: "Bins", due: d(19, 8)), b = Reminder(title: "Plants", due: d(19, 8))
        [a, b].forEach { list.add($0) }
        let held = [HeldAnswer(kind: .done, reminder: a.id, at: d(19, 9)), HeldAnswer(kind: .later, reminder: b.id, at: d(19, 9), to: d(19, 12)),
                    HeldAnswer(kind: .done, reminder: UUID(), at: d(19, 9))]
        list.apply(try JSONDecoder().decode([HeldAnswer].self, from: JSONEncoder().encode(held)))
        XCTAssertEqual(list.done.map(\.reminder.title), ["Bins"])
        XCTAssertEqual(list.done.first?.doneAt, d(19, 9))
        var plain = ReminderList(); plain.add(b); plain.snooze(b.id, to: d(19, 12))
        XCTAssertEqual(list.reminders, plain.reminders)
    }

    // 0.6.1: two held "done" for one daily reminder move it one day only, also when they are applied twice.
    func testTwoHeldDonesMoveOneDay() {
        var list = ReminderList()
        let r = Reminder(title: "Bins", due: d(19, 8), repeats: .daily)
        list.add(r)
        let held = [HeldAnswer(kind: .done, reminder: r.id, at: d(19, 9)), HeldAnswer(kind: .done, reminder: r.id, at: d(19, 10))]
        list.apply(held)
        let once = list
        XCTAssertEqual(list.reminder(r.id)?.due, d(20, 8))
        XCTAssertEqual(list.done.count, 1)
        list.apply(held)
        XCTAssertEqual(list, once)
        // "Later", then "done": the second time changes nothing either.
        var other = ReminderList(); other.add(r)
        let both = [HeldAnswer(kind: .later, reminder: r.id, at: d(19, 9), to: d(19, 10)), HeldAnswer(kind: .done, reminder: r.id, at: d(19, 11))]
        other.apply(both)
        let after = other
        XCTAssertEqual(other.done.count, 1)
        other.apply(both)
        XCTAssertEqual(other, after)
    }

    // 0.2: a reminder can run an Apple Shortcut.
    func testShortcutLinkAndOldFiles() throws {
        let r = Reminder(title: "Call Robin", due: Date(), shortcut: "  Call Robin Example ")
        XCTAssertEqual(r.shortcut, "Call Robin Example")
        XCTAssertEqual(r.shortcutURL?.absoluteString, "shortcuts://run-shortcut?name=Call%20Robin%20Example")
        XCTAssertEqual(Reminder.shortcutURL(for: "A & B+C")?.absoluteString, "shortcuts://run-shortcut?name=A%20%26%20B%2BC")
        XCTAssertNil(Reminder(title: "x", due: Date(), shortcut: "   ").shortcutURL)
        // A list saved by 0.1 (no shortcut field) still opens, and a saved shortcut comes back.
        let old = #"{"id":"7C9A2D1E-0000-4000-8000-000000000001","title":"Old","due":0,"repeats":"never","nudgeMinutes":5,"created":0}"#
        XCTAssertNil(try JSONDecoder().decode(Reminder.self, from: Data(old.utf8)).shortcut)
        let back = try JSONDecoder().decode(Reminder.self, from: JSONEncoder().encode(r))
        XCTAssertEqual(back.shortcut, "Call Robin Example")
    }

    // 0.3: running the shortcut ticks the reminder off, unless that is switched off; old files tick too.
    func testRunningTheShortcutTicksItOff() throws {
        var list = ReminderList()
        let on = Reminder(title: "Call", due: d(19, 8), shortcut: "Call Robin")
        let off = Reminder(title: "Music", due: d(19, 8), shortcut: "Play", tickWhenRun: false)
        let none = Reminder(title: "Plain", due: d(19, 8))
        [on, off, none].forEach { list.add($0) }
        XCTAssertNotNil(list.runShortcut(on.id, at: d(19, 9), calendar: cal))
        XCTAssertNotNil(list.runShortcut(off.id, at: d(19, 9), calendar: cal))
        XCTAssertNil(list.runShortcut(none.id, at: d(19, 9), calendar: cal))
        XCTAssertEqual(list.reminders.map(\.title), ["Music", "Plain"])
        XCTAssertEqual(list.done.map(\.reminder.title), ["Call"])
        let old = #"{"title":"Old","shortcut":"Call"}"#
        XCTAssertTrue(try JSONDecoder().decode(Reminder.self, from: Data(old.utf8)).ticksWhenRun)
    }

    // 0.3: the helper shortcut sends his shortcut names back; the picker sorts and searches them.
    // 0.5.2: the helper (new name) and its old name "AMS Reminder List" never show in the list.
    func testShortcutNamesFromTheHelper() {
        let url = URL(string: "amsreminder://shortcuts?names=Play%20music%0ACall%20Robin%20Example%0A%0AAMS%20Reminder%20List%0AAMS%20Persistent%20Reminder%20Helper%0Aair%20quality%0APlay%20music")!
        let names = ShortcutNames.read(url)
        XCTAssertEqual(names, ["air quality", "Call Robin Example", "Play music"])
        XCTAssertNil(ShortcutNames.read(URL(string: "https://example.com/shortcuts?names=x")!))
        XCTAssertEqual(ShortcutNames.filter(names ?? [], "robin call"), ["Call Robin Example"])
    }

    // 0.3: a repeating reminder can wear a colour; a one-off one never shows it; an unknown colour reads as none.
    func testOnlyRepeatingRemindersShowTheirColour() throws {
        var r = Reminder(title: "Call", due: Date(), repeats: .daily, colour: .teal)
        XCTAssertEqual(r.shownColour, .teal)
        r.repeats = .never
        XCTAssertNil(r.shownColour)
        let back = try JSONDecoder().decode(Reminder.self, from: JSONEncoder().encode(Reminder(title: "x", due: Date(), repeats: .weekly, colour: .pink)))
        XCTAssertEqual(back.shownColour, .pink)
        let odd = #"{"title":"Odd","repeats":"daily","colour":"gold"}"#
        let read = try JSONDecoder().decode(Reminder.self, from: Data(odd.utf8))
        XCTAssertEqual(read.title, "Odd")
        XCTAssertNil(read.colour)
    }

    // 0.4: a paused reminder gets no nudges until its pause ends, then they start again; the others go on.
    func testAPausedReminderWaitsUntilThePauseEnds() throws {
        let resume = Pause.tomorrow(after: d(19, 9), calendar: cal)
        XCTAssertEqual(resume, d(20, 8))
        let paused = Reminder(title: "Vitamins", due: d(19, 8), nudgeMinutes: 5, pausedUntil: resume)
        let other = Reminder(title: "Call", due: d(19, 8), nudgeMinutes: 5)
        let plan = NudgePlan.plan([paused, other], from: d(19, 9))
        XCTAssertTrue(plan.filter { $0.reminderID == paused.id }.allSatisfy { $0.date >= resume })
        XCTAssertEqual(plan.first?.reminderID, other.id)
        XCTAssertEqual(NudgePlan.plan([paused], from: d(19, 9)).first?.date, d(20, 8))
        XCTAssertEqual(Words.rowLine(paused, at: d(19, 9), calendar: cal), "Paused until tomorrow 08:00")
        XCTAssertEqual(Pause.text(d(23, 8), at: d(19, 9), calendar: cal), "until Mon 23 Nov, 08:00")
        let back = try JSONDecoder().decode(Reminder.self, from: JSONEncoder().encode(paused))
        XCTAssertEqual(back.pausedUntil, resume)
        XCTAssertFalse(paused.isPaused(at: d(20, 8)))
    }

    // 0.4: pausing all nudges plans them only from the pause's end; Off plans none.
    func testPausingAllNudges() {
        let r = Reminder(title: "Vitamins", due: d(19, 8), nudgeMinutes: 5, louder: false)
        let plan = NudgePlan.plan([r], from: d(19, 9), allPausedUntil: d(23, 8))
        XCTAssertEqual(plan.first?.date, d(23, 8))
        XCTAssertTrue(NudgePlan.plan([r], from: d(19, 9), allPausedUntil: Pause.forever).isEmpty)
        XCTAssertEqual(NudgePlan.plan([r], from: d(19, 9), allPausedUntil: d(19, 8, 30)).first?.date, d(19, 9, 5))
        XCTAssertEqual(Words.rowLine(r, at: d(19, 9), allPausedUntil: Pause.forever, calendar: cal), "Paused until you turn them on")
    }
}
