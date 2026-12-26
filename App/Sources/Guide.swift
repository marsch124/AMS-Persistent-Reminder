import Foundation

/// The words of "How it works" and "What's new". Every release adds its entry at the top of `news`
/// and changes the parts of `guide` that it touched.
enum Guide {
    /// One part of How it works (0.6): a title in its part's colour, one picture of the real screen
    /// (day and night, invented values) and short lines of one sentence each.
    /// The first `marked` lines start with the number of a circle drawn in the picture.
    struct Part: Identifiable {
        enum Tint { case orange, blue, purple, green }
        let title: String
        var tint: Tint = .blue
        /// Name of the picture in Guide.xcassets ("guide-…"), or nil for a part without a screen.
        var picture: String? = nil
        var marked = 0
        let lines: [String]
        var id: String { title }
    }

    struct Release: Identifiable {
        let version: String
        let date: String
        let items: [String]
        var id: String { version }
    }

    /// The course for this app: a practice screen in the browser (26 Nov 2026).
    static let courseURL = URL(string: "https://claude.ai/artifact/4SiuBoiG4XH4BLZ1qJMf3s")!

    /// Every detail that is not here is in Docs/SPEC.md.
    static let guide: [Part] = [
        Part(title: "What this app is", tint: .orange, lines: [
            "It keeps nudging you about a reminder until you tick it off.",
            "Type “persistent” in the iPhone search to find it.",
            "Your list lives on this iPhone, with a copy in your iCloud.",
        ]),
        Part(title: "The Reminders screen", tint: .orange, picture: "guide-reminders", marked: 5, lines: [
            "“Waiting for you” (orange) holds what is nudging you now; Today, Tomorrow and Later follow.",
            "Tap the circle or the title to tick a reminder off, with Undo for 5 seconds.",
            "Tap the time or the pencil to change the reminder.",
            "Tap the round orange plus for a new reminder, or hold it and say the reminder.",
            "The green ring counts what you ticked off today; tap it to see Done.",
            "A repeating reminder stands in a frame of the colour you gave it.",
        ]),
        Part(title: "Swiping a row", tint: .orange, picture: "guide-row", marked: 3, lines: [
            "Later moves it to In 15 minutes, In 1 hour, Tonight 19:00 or Tomorrow 08:00.",
            "Pause stops its nudges until tomorrow, over the weekend or until a day you pick.",
            "Delete removes the reminder.",
            "Swipe a row to the right for the green Done, and on a repeating one the grey Skip.",
            "Press and hold a row to run its shortcut, make its call or open its link.",
        ]),
        Part(title: "A new reminder", tint: .blue, picture: "guide-new", marked: 5, lines: [
            "Type what to remind you of.",
            "Quick times: In 10 min, In 1 hour, This evening or Tomorrow 8:00.",
            "Or pick the day: Today, Tomorrow or a day in the calendar.",
            "Then tap the hour, and the minutes under it.",
            "This blue line says when it starts nudging.",
            "Cancel leaves without saving, Save keeps it.",
        ]),
        Part(title: "Repeat and colour", tint: .blue, picture: "guide-repeat", marked: 4, lines: [
            "Repeat: Never, Daily, Weekly, Monthly, or every few hours or days.",
            "On days lets you tap the weekdays you want.",
            "Count from when I tick it off: the next time counts from when you did it.",
            "A repeating reminder can wear a colour; the crossed circle means none.",
        ]),
        Part(title: "How it nudges", tint: .purple, picture: "guide-nudging", marked: 4, lines: [
            "Nudge me every: how often it nudges you until you tick it off.",
            "Nudge more often when I don’t react: from the 4th nudge, twice as often and louder.",
            "Sound: each reminder can have its own; tap one to hear it.",
            "Stop nudging at: no more nudges after that time on its day.",
            "The first nudge comes right at the time, also on the lock screen.",
        ]),
        Part(title: "Pause, shortcut, note and link", tint: .purple, picture: "guide-extras", marked: 5, lines: [
            "Pause nudges: Tomorrow, Weekend or a day you pick, back at 08:00.",
            "Shortcut: type the name of an Apple Shortcut or tap Pick; Try it runs it once.",
            "Tick off when it runs: running the shortcut also ticks the reminder off.",
            "Note: a few words that show on the list and in the nudge.",
            "Call or open: a contact or number to call, or a web address to open.",
        ]),
        Part(title: "Your shortcuts", tint: .purple, picture: "guide-shortcuts", marked: 2, lines: [
            "Tap a shortcut to put it on the reminder, or search for it at the bottom.",
            "Load again fetches the list after you make new shortcuts.",
            "An iPhone app cannot see your shortcuts, so the helper “AMS Persistent Reminder Helper” reads them.",
            "The first time, add the helper, then tap Load my shortcuts; answer Allow if the iPhone asks.",
        ]),
        Part(title: "Starting at a place", tint: .blue, picture: "guide-place", marked: 5, lines: [
            "Switch on Start at a place, and the day and the hour go away.",
            "Name the place, then tap Use where I am now.",
            "The map shows the place and its circle.",
            "Choose how close: 100, 200 or 500 metres.",
            "Choose When I arrive or When I leave.",
            "It nudges even while the app is closed, so allow location Always.",
        ]),
        Part(title: "Answering a nudge", tint: .purple, lines: [
            "Press and hold a nudge for its buttons: Done and three later times.",
            "Done ticks it off without opening the app.",
            "A shortcut, a call or a link comes first, for example “Run: Coffee timer”.",
        ]),
        Part(title: "Speaking a new reminder", tint: .orange, lines: [
            "Hold the round plus, say “Call Sam tomorrow at 3” and let go.",
            "The new page opens filled in; check it and tap Save.",
            "It understands at 3, half past 4, in 20 minutes, tomorrow, tonight and the weekdays.",
        ]),
        Part(title: "Done", tint: .green, picture: "guide-done", lines: [
            "The ring shows how many of today’s reminders you ticked off.",
            "Each line says On time, After 3 nudges or Skipped.",
            "Ticked one by mistake? Swipe it left and tap Bring back.",
            "Lines older than 30 days go away by themselves.",
        ]),
        Part(title: "Settings", tint: .purple, picture: "guide-settings", marked: 2, lines: [
            "Done: everything you ticked off, today and before.",
            "Pause all nudges: Tomorrow, Weekend, a day you pick, or Off.",
            "Nudge me every sets what a new reminder starts with.",
            "Quiet hours: no nudges in between, for example 22:00 to 07:00.",
        ]),
        Part(title: "Keep it safe", tint: .blue, picture: "guide-settings-safe", marked: 3, lines: [
            "Keep a copy in iCloud brings your list back on a new iPhone.",
            "Bring back from iCloud puts that copy back, after a safety copy of your list.",
            "Save a copy makes a file in Files, and Bring back a copy reads one.",
            "Later buttons on a nudge (at the top): pick the three times your nudges offer.",
            "The app also keeps a safety copy every day, for 7 days.",
        ]),
        Part(title: "A gentle limit", tint: .purple, lines: [
            "Your iPhone lets an app plan about 60 nudges ahead.",
            "A reminder left for many hours may go quiet; opening the app wakes it up.",
        ]),
        Part(title: "Signs in this app", tint: .orange, lines: [
            "Round orange button with a white plus: make a new reminder, or hold it to speak one.",
            "Round green button with a ring and a number: how many you ticked off today.",
            "Empty circle at the left of a row: not done yet.",
            "Green tick: done.",
            "Orange: the time has come and the reminder is nudging you.",
            "Small circling arrows: the reminder repeats.",
            "Small purple pause mark (two short upright lines): the reminder is paused until the time its line names.",
            "Colour frame, bar, circle and repeat mark: the colour you gave a repeating reminder.",
            "Crossed circle in the colour row: no colour.",
            "Ring around a colour dot: the colour you chose.",
            "Small pencil under the time: change the reminder.",
            "Purple play mark: a shortcut.",
            "Purple: Settings, nudges and pausing them.",
            "Small blue map mark: the reminder starts at a place.",
            "Grey “Stopped nudging at 18:00”: its stop time has passed for today.",
            "“Skipped” in Done: you skipped that time of a repeating reminder.",
            "Bar “Ticked off: …” with Undo: tap Undo within 5 seconds to bring it back.",
            "Filled chip (blue on a reminder, purple in Settings): the one you chose.",
            "Teal cloud: Keep it safe — the iCloud copy and the copy files.",
            "Blue: the Today group.",
            "Black circle with a number (white by night), here in How it works: points to the line with the same number.",
        ]),
    ]

    static let news: [Release] = [
        Release(version: "0.6.1", date: "26 Dec 2026", items: [
            "Fixed: a nudge that is still wanted is never taken away first any more. Before, the app took all planned nudges away and set them again, so closing it at that moment could lose some. Now each one is replaced in its place.",
            "Fixed: planning nudges no longer holds up the screen when the system is slow to answer. Before, the app could stand still for a moment. Now it happens in the background, one change after the other.",
            "Fixed: a button on a nudge (Done, In 10 minutes …) now finishes only when the new nudges are set. Before, the iPhone could stop the app a moment too early.",
            "Fixed: after a restart of the iPhone, before you unlock it the first time, the app cannot read your list. Now it leaves the nudges and the watched places as they are. Before, it could take them away.",
            "Fixed: a button pressed on a nudge, or a place reached, before that first unlock is kept. It goes onto your list after you unlock, the next time the app wakes or opens. After Done the reminder's nudges stop at once. Before, the button was lost.",
            "New: if nudges could not be planned, the Reminders screen says so and why. Before, it said nothing.",
            "Your reminders and settings are untouched; nothing else changed.",
        ]),
        Release(version: "0.6", date: "15 Dec 2026", items: [
            "New: How it works is now a picture guide. Before: 16 parts of words only, 0 pictures, about 3,500 words. Now: 16 parts, 11 of them with a picture of the real screen, and about 1,000 words.",
            "New: the pictures follow your iPhone’s look, by day and by night, and show invented reminders only.",
            "New: busy pictures carry black numbered circles (white by night), 38 in all; the line with the same number says what that spot does.",
            "New: tap a picture to see it bigger, with its lines under it; pinch or double-tap to zoom, and Done closes it.",
            "New: each line is one short sentence; parts without a screen of their own (Answering a nudge, Speaking a new reminder, A gentle limit) keep a few lines only.",
            "New: the first line of How it works opens the course “Persistent Reminder Tour”, a practice screen in the browser.",
            "Changed: the parts are now What this app is, The Reminders screen, Swiping a row, A new reminder, Repeat and colour, How it nudges, Pause, shortcut, note and link, Your shortcuts, Starting at a place, Answering a nudge, Speaking a new reminder, Done, Settings, Keep it safe, A gentle limit and Signs in this app.",
            "Changed: “Signs in this app” has 21 signs (was 19), now one short line each, and gains the numbered circle; the hold-to-speak plus and the Undo bar now have a line each.",
            "Good to know: every detail the old long guide gave is kept in the app’s written specification. Your reminders and settings are untouched; nothing else changed.",
        ]),
        Release(version: "0.5.2", date: "20 Nov 2026", items: [
            "Changed: the helper shortcut that reads your shortcut names for the “Pick” list is renamed. It was “AMS Reminder List”, now it is “AMS Persistent Reminder Helper”, so its name says which app it belongs to. The app runs it under the new name, and the file offered in “1. Add the helper” is the renamed one.",
            "Good to know: the new helper is already in the Shortcuts app on your Mac and comes over to your iPhone by itself. The old “AMS Reminder List” is not shown in the list any more and you can delete it in the Shortcuts app. Names you already loaded stay.",
            "Good to know: the first time, your iPhone may ask again whether the helper may open Persistent. Answer Allow.",
        ]),
        Release(version: "0.5.1", date: "20 Nov 2026", items: [
            "Changed: the name under the icon is now “Persistent” (was “AMS Reminder”). Type “persistent” in the iPhone search and the app shows up.",
            "Good to know: the iPhone search only matches the start of a word, so searching for “AMS” or “reminder” no longer finds the app.",
        ]),
        Release(version: "0.5", date: "19 Nov 2026", items: [
            "New: speak a new reminder. Press and hold the round orange plus and say it, for example “Call Robin tomorrow at 3”. Let go and the New reminder page opens, filled in with your words and the time. A short tap on the plus still opens an empty page. A small caption “Hold to speak” sits beside the plus.",
            "New: it understands at 3, at 3 pm, at 15:30, half past 4, in 20 minutes, in 2 hours, tomorrow, tonight or this evening (19:00), tomorrow morning (08:00) and the names of the weekdays. If nothing was heard it says “I didn’t catch that”.",
            "New: pause over the weekend. The pause choices (on a reminder, in Settings › Pause all nudges, and in the Pause swipe on the list) now have “Weekend”: no nudges on Saturday and Sunday, from Saturday 00:00 (or from now, if it is already the weekend) until Monday 08:00. The row says “Paused for the weekend”.",
            "New: louder when ignored. A switch “Nudge more often when I don’t react”, on at first. From the 4th nudge, the nudges come twice as often (never closer than 1 minute) and with a stronger sound.",
            "New: your own sound for each reminder: iPhone (the usual one), Chime, Bell, Marimba, Pop, Rise or Knock. Tap one to hear it.",
            "New: quiet hours in Settings. No nudges between, for example, 22:00 and 07:00. What is still waiting nudges you when the quiet hours end.",
            "New: “Stop nudging at” on a reminder. After that time on its day there are no more nudges. The reminder stays on the list, and the row says “Stopped nudging at 18:00”.",
            "New: choose the “later” buttons on a nudge, in Settings. Pick 3 of 5 min, 10 min, 15 min, 30 min, 1 hour, 2 hours and This evening. At first: 10 min, 1 hour, This evening.",
            "New: repeat on chosen days (buttons M T W T F S S, with the chips “Weekdays” and “Weekend”), every few hours (1 to 12) or every few days (1 to 30). The Repeat choices are now chips: Never, Daily, Weekly, Monthly, On days, Hours, Days.",
            "New: the switch “Count from when I tick it off”. The next time is counted from the moment you did it, for example water the plants 3 days after you last did it. The row says “3 days after done”.",
            "New: skip this time. Swipe a repeating reminder to the right and press the grey “Skip” beside “Done”. It moves to its next time. Done shows “Skipped”, which counts neither as done nor as late.",
            "New: a quick move on the list. Swipe left, press “Later”, and choose In 15 minutes, In 1 hour, Tonight 19:00 or Tomorrow 08:00.",
            "New: when I get home. “Start at a place” on a reminder: a name (Home), “Use where I am now”, a small map, 100, 200 or 500 metres, and “When I arrive” or “When I leave”. It starts nudging when you get there, even while the app is closed. For this your iPhone must allow location “Always”. Such reminders stand in their own group “At a place”, and the row says “When you arrive at Home”.",
            "New: a note on a reminder, a few extra words. It shows under the title on the list and in the nudge.",
            "New: call or open a link. Pick a contact or type a number, or type a web address. Press and hold the row to do it, or press the first button on the nudge: “Call Anna” or “Open link”.",
            "New: undo after ticking. A bar “Ticked off: …” with “Undo” shows for 5 seconds.",
            "New: kept in iCloud. A copy of your list is kept in your iCloud, so it comes back on a new iPhone by itself. In Settings › Keep it safe: “Keep a copy in iCloud”, when it was last saved, and “Bring back from iCloud…”. Your current list is kept as a safety copy first.",
            "New: “Save a copy…” makes a file in Files, and “Bring back a copy…” reads one. Your current list is kept as a safety copy first.",
            "Changed: “Pause all nudges” in Settings has Weekend too. Your old reminders open as before; nothing is lost.",
            "Changed: swiping a row to the left now shows Delete, Pause (purple) and Later (blue); swiping to the right shows Done and, on repeating reminders, Skip (grey).",
            "Changed: the pause choices (on a reminder and in Settings › Pause all nudges) are now chips — On, Tomorrow, Weekend, Pick a day (and Off in Settings). The filled purple one is the one chosen.",
            "Changed: “How it works” has new parts (Speaking a new reminder, Starting at a place, Calling or opening a link) and changed parts (the Reminders screen, One row, Making and changing a reminder, How the nudging works, Answering a nudge, Ticking off and repeating, Done, Settings, and your data). “Signs in this app” gains the blue map mark, the swipe buttons, filled chips, the teal cloud, “Paused for the weekend”, “Stopped nudging”, “Skipped”, “Hold to speak” and the Undo bar.",
        ]),
        Release(version: "0.4", date: "19 Nov 2026", items: [
            "New: you can pause the nudges of one reminder. On the reminder’s page (tap the time or the pencil) there is a new part “Pause nudges” with a choice row: On, Tomorrow, Pick a day. Tomorrow means no nudges for this reminder until tomorrow at 08:00. Pick a day opens a calendar, and the nudges come back on that day at 08:00. A small line under the row says when they come back. Save keeps it, Cancel drops it.",
            "New: a quicker way. Swipe a reminder to the left and press the purple “Pause” button. Choose “Until tomorrow 08:00”, or “Pick a day…” (it opens the reminder’s page). When the reminder is already paused, the button offers “Nudge again now”.",
            "New: a paused reminder stays in the list. Its small grey line says “Paused until tomorrow 08:00” (or, for example, “Paused until Mon 23 Nov, 08:00”), with a small purple pause mark, two short upright lines, in place of the bell or the repeat mark. Ticking it off works as always.",
            "Changed: in Settings › Nudges, the on/off switch of 0.3.4 is now a choice row: On, Tomorrow, Pick a day, Off. Tomorrow and Pick a day pause all reminders at once, and the nudges come back by themselves at 08:00 on that day. Off means no nudges until you switch them On again. A small line under it says when they come back. If you had switched Nudges off in 0.3.4, it now reads Off.",
            "Changed: while all nudges are paused, the Reminders screen shows “Nudges are paused until …” (or “Nudges are off.”) with a “Turn on” button.",
            "Good to know: nothing is lost. Pausing never moves a reminder or ticks it off. When the pause ends, the nudges simply start again.",
            "Changed: “How it works” now tells about pausing in the parts One row, Making and changing a reminder, How the nudging works and Settings. “Signs in this app” has the purple pause mark, and says that purple means nudges and pausing them.",
        ]),
        Release(version: "0.3.4", date: "19 Nov 2026", items: [
            "Changed: when you tick off a reminder, its title is no longer struck through. The circle turns into a green tick, and then the reminder leaves the list.",
            "Removed: the small round purple play button on a row. It showed that a reminder has a shortcut. Press and hold still runs the shortcut, and the edit screen still shows which shortcut the reminder has.",
            "Removed: the day and date line at the top of the Reminders screen.",
            "Changed: the big title of the Reminders screen now says “Persistent Reminders”, in orange, the colour of the Reminders bell at the bottom. The tab at the bottom still says “Reminders”.",
            "Changed: the Settings title is now purple, the colour of the Settings mark at the bottom right.",
            "Changed: the wide “New reminder” bar is now a round orange button with a white plus, at the bottom left. The round green Done button stays at the bottom right.",
            "Changed: in Settings, “Nudges allowed”, which only said Yes and could not be changed, is now a switch “Nudges”. Off: the app pauses all nudges. None are planned, and your reminders stay in the list. On: they come back.",
            "New: if your iPhone itself does not let the app nudge you, the Nudges row shows a “Turn on” button that opens the iPhone’s settings for the app.",
            "New: when nudges are paused, the Reminders screen shows the line “Nudges are paused.” with a “Turn on” button.",
            "Changed: “How it works” now has a part “Signs in this app” (every mark and colour and what it means), and says how to load new shortcuts: Settings › Shortcuts › Your shortcuts › “Load again”.",
            "Fixed: the guide said the same sentence about the groups twice on the Reminders screen.",
        ]),
        Release(version: "0.3.3", date: "19 Nov 2026", items: [
            "Changed: ticking off is much easier. Before, only the small circle ticked a reminder off, and a tap anywhere else opened it. Now a tap on the circle, the title or the small grey line (most of the row) ticks it off.",
            "Changed: to change a reminder, tap the time on the right, or the small pencil under it.",
            "Fixed: the coloured frame now runs all the way round the row. Before, the corners of the list card cut off the frame's corners.",
            "Changed: the small purple play mark of a reminder with a shortcut is now a round purple play button, like the one in the Shortcuts app.",
        ]),
        Release(version: "0.3.2", date: "19 Nov 2026", items: [
            "Changed: a coloured reminder now stands in a frame of its colour, with a faint tint of that colour inside, so you see the colour at a glance. Before, only a thin bar, the circle and the repeat mark were coloured, which was too subtle. The bar, the circle and the repeat mark stay.",
        ]),
        Release(version: "0.3.1", date: "19 Nov 2026", items: [
            "Fixed: the app could close by itself when you pressed a button on a nudge (Done, In 10 minutes, In 1 hour, This evening, Run). The button still did its job, but the app crashed while answering. This was there since 0.1 and is now fixed.",
            "Fixed: “Add the helper” showed “Import Failed – the shortcut URL provided was invalid”, because Apple no longer lets an app add a shortcut by link. Now it opens the iPhone's share list: choose Shortcuts there, then “Add Shortcut”.",
            "Changed: the helper “AMS Reminder List” is already in your Shortcuts on the Mac and comes over to your iPhone by itself, so you can go straight to “Load my shortcuts”.",
            "Removed: the separate “Share the helper file” line, since “Add the helper” now does just that.",
        ]),
        Release(version: "0.3", date: "19 Nov 2026", items: [
            "Changed: the strip “2 done · 1 to go today” at the top of the Reminders screen is gone. Instead a small round button sits at the bottom right, beside the orange “New reminder” button: the green ring of today with the number done inside it. Tap it to open Done, as you did with the strip. The date of today still stands under the big title.",
            "New: repeating reminders can wear a colour. When Repeat is Daily, Weekly or Monthly, a row of colour dots appears under Repeat: “no colour” (a crossed circle) and Red, Orange, Yellow, Green, Teal, Blue, Purple and Pink. The one you choose gets a ring.",
            "New: a coloured reminder shows a thin colour bar at the left of its row, its tick circle in that colour and its small repeat mark in that colour. A one-off reminder never shows a colour. If you switch a coloured reminder to Never, the colour is kept but not shown, and it comes back when the reminder repeats again.",
            "New: a switch “Tick off when it runs” on the edit screen, under the Shortcut field. It is on at first, also for reminders that already had a shortcut.",
            "New: while it is on, running the shortcut ticks the reminder off at the same moment, whether you press and hold the row or press “Run” on a nudge. It goes to Done (“Bring back” undoes it), a repeating one moves on to its next time, and the nudges stop. You feel the short happy buzz of ticking off.",
            "Changed: before, a reminder kept nudging after its shortcut ran. Switch “Tick off when it runs” off and it works that way again. The small line under it still says “Press and hold the nudge or the row to run it.”",
            "New: a purple “Pick” button next to the Shortcut field opens “Your shortcuts”: a list of all your shortcuts with a search field at the top. Tap one and it goes into the field. You can still type a name instead.",
            "New: a small helper shortcut called “AMS Reminder List” reads your shortcut names for the app. The list page has two steps for the first time: “1. Add the helper” opens the Shortcuts app (press “Add Shortcut”), and “2. Load my shortcuts” runs it and brings your list back.",
            "New: the first time, iPhone may ask whether “AMS Reminder List” may open AMS Reminder. Answer Allow or Always Allow. If adding the helper does not open the Shortcuts app, “Share the helper file” offers it to the Shortcuts app instead.",
            "New: your list is kept on the iPhone. After you make new shortcuts, press “Load again” at the bottom of the list page. The helper itself does not show up in the list.",
            "New: Settings has a new part “Shortcuts” (purple heading) with the row “Your shortcuts”, which says how many are loaded (for example “37 loaded”, or “None yet”) and opens the same list. Under it: “Load them once with the helper, then pick them on each reminder.”",
            "Changed: the switch and the colour are saved with the reminder. Lists saved by older versions open without any trouble, and the switch reads as on. The file format number stays 1.",
            "Changed: How it works now has the new part “Shortcuts”, and the parts One row, Making and changing a reminder, Answering a nudge, Running a shortcut and Settings tell about the round Done button, the colours, the new switch, the Pick button and the shortcut list.",
        ]),
        Release(version: "0.2", date: "19 Nov 2026", items: [
            "New: every reminder can hold the name of one Apple Shortcut. It is optional. You can start the shortcut from the nudge or from the row, for example a shortcut that calls Robin Example.",
            "New: on the page New reminder / Change reminder there is a new heading SHORTCUT under “Nudge me every”, with a text field “Name of a shortcut (optional)”.",
            "New: under the field a small line with a play mark says “Press and hold the nudge or the row to run it.”",
            "New: once you have typed a name, a small “Try it” button next to the field runs the shortcut right away, so you can check the name.",
            "New: the name must be exactly the same as in the Shortcuts app, with the same capitals and spaces, for example “Call Robin Example”. If it is not, the Shortcuts app says it cannot find it.",
            "New: press and hold a nudge message and the first button is now “Run: ” and the name of the shortcut. It comes before Done, In 10 minutes, In 1 hour and This evening (or Tomorrow morning).",
            "New: pressing “Run” opens AMS Reminder for a moment. It hands over to the Shortcuts app, which runs the shortcut, for example it starts the phone call.",
            "New: the reminder stays on the list and keeps nudging you until you tick it off. Tick it off after the call.",
            "New: on the Reminders screen, a row with a shortcut shows a small purple play mark just before its time.",
            "New: press and hold a row for half a second. You feel a short buzz, and the shortcut runs.",
            "Unchanged: a tap on a row still opens the reminder to change it, and the swipes still tick it off or delete it. A row without a shortcut does nothing when you press and hold it.",
            "New: the name of the shortcut is kept with the reminder in your saved list. Lists saved by version 0.1 open without any trouble. The file format number stays 1.",
            "Changed: How it works now has the new part “Running a shortcut”, and the parts One row, Making and changing a reminder and Answering a nudge tell about the play mark, the Shortcut field and the Run button.",
        ]),
        Release(version: "0.1", date: "19 November 2026", items: [
            "New: the first version of AMS Reminder. Reminders that keep nudging you until you tick them off. For the iPhone, held upright.",
            "New: two tabs at the bottom with large hand-drawn icons: Reminders (an orange bell) and Settings (a gear).",
            "New: the Reminders screen with a big title, today’s date and a small green ring such as “2 done · 4 to go today”. Tap the ring to open Done.",
            "New: groups “Waiting for you” (orange), Today (blue), Tomorrow and Later.",
            "New: each row has a round circle to tick it off with a short happy buzz, the title, a small grey line (“Nudging every 5 min · 3rd nudge”, “Every day”, “Every Thursday” or “Nudge every 10 min”) and the time.",
            "New: tap a row to change it, swipe left to delete it, swipe right to tick it off.",
            "New: the big orange button “New reminder”, and a page with Cancel and Save.",
            "New: quick times In 10 min, In 1 hour, This evening (19:00, after 19:00 it becomes Tomorrow evening) and Tomorrow 8:00. Or choose the day (Today, Tomorrow, or a day from a calendar), the hour (06:00 to 21:00) and the minutes (:00, :15, :30, :45).",
            "New: Repeat: Never, Daily, Weekly or Monthly. A repeating reminder moves on to its next time when you tick it off.",
            "New: Nudge me every 1, 5, 10, 15, 30 or 60 minutes. The first nudge comes at the time itself.",
            "New: the nudge shows on the lock screen too, with the words “Since 08:00 · 3rd nudge”.",
            "New: press and hold a nudge for the buttons Done, In 10 minutes, In 1 hour and This evening (late in the day: Tomorrow morning, 08:00). Done ticks it off without opening the app.",
            "New: up to about 60 nudges are planned ahead, the earliest first across all reminders. Opening the app tops them up. A reminder left for many hours may go quiet until you open the app.",
            "New: Done in Settings, with a green ring “Nice work! 4 of 5 done today”, today and earlier days, and “On time” or “After 3 nudges” on each line. Swipe left to bring one back if you ticked it by mistake. Lines older than 30 days are tidied away.",
            "New: Settings has Nudge me every (what new reminders start with, 5 minutes at first) and Nudges allowed?, with a button to the iPhone’s settings when nudges are off.",
            "New: How it works, What’s new and the version number in Settings.",
            "New: your reminders stay on this iPhone only. A safety copy of the list is kept every day, for the last 7 days.",
        ]),
    ]
}
