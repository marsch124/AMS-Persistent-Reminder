# AMS Persistent Reminder: specification (0.6.1)

Name under the icon: Persistent (0.5.1; so that typing "persistent" in iPhone search finds it, as search matches only the start of a word; "AMS" or "reminder" no longer find it). Bundle id: com.schabbauer.AMSPersistentReminder. iPhone only, portrait, iOS 17+. Positive, calm, Apple look; Apple's standard text sizes; compact rows.

## 1. Idea
A reminder keeps nudging every N minutes from its due time until it is ticked off. All rules live in `Core/Sources/ReminderCore/Reminders.swift` and are tested with `swift test --package-path Core`.

## 2. Data
- Reminder: id, title, due (next time it is for), repeats (never / daily / weekly / monthly / onDays / hours / days), nudgeMinutes (default 5), shortcut (optional text: the exact name of one Apple Shortcut; empty or missing = none; stored trimmed), tickWhenRun (true/false, default true; read as true when missing), colour (red, orange, yellow, green, teal, blue, purple, pink or none; default none; an unknown colour reads as none), pausedUntil (0.4; optional time; missing = not paused; a time in the past counts as not paused), created. Added in 0.5, all optional and read tolerantly: note (text), action {kind: call or link, value, label}, sound (iphone, chime, bell, marimba, pop, rise, knock; default iphone), louder (true/false, default true), stopAt (minutes after midnight; missing = none), every (hours or days count, for the Hours and Days repeats), weekdays (list, 1 = Sunday ... 7 = Saturday, for On days), afterDone (true/false, default false), place {name, latitude, longitude, radius (100/200/500 m), onArrive (true = arrive, false = leave)}, pausedFrom (time; start of a weekend pause).
- Done entry: id, the reminder as it was when ticked, doneAt, nudges, skipped (0.5; true = skipped, not done; missing = false).
- List: format number (1), reminders, done entries.
- All-nudges pause (0.4): kept in the app's settings on the iPhone (not in the reminders file): mode On / Off / Until (a time); 0.5 adds Weekend (Until with the weekend's end). Other 0.5 settings, also in the app's settings: louder switch (default on), quiet hours (on/off, start and end minutes after midnight, default 22:00-07:00 when switched on), the three later buttons (default 10 min, 1 hour, This evening; chosen from 5 min, 10 min, 15 min, 30 min, 1 hour, 2 hours, This evening), iCloud copy switch and the time it was last saved. The 0.3.4 switch stored as off reads as Off; on reads as On. It is not part of the safety copy.
- Tolerant reading: a missing or unreadable field gets a sensible value (new id, empty title, due now, Never, 5 minutes, no shortcut, tick when run on, now) instead of losing the reminder; a missing list reads as empty; a later version's extra fields are ignored.
- Stored as one data file on the iPhone. A safety copy is kept each day; the last 7 days are kept. 0.5 also keeps a copy in iCloud (section 7).

## 3. Rules
- Waiting: a reminder is waiting when due <= now.
- Interval: nudgeMinutes, never less than 1 minute. Choices: 1, 5, 10, 15, 30, 60.
- Nudge counting: the first nudge comes at the due time. Nudges so far = floor((now - due) / interval) + 1 when due <= now, otherwise 0. The next nudge is due + (nudges so far) x interval; before the due time it is the due time.
- Tick: the entry goes to the top of Done with doneAt = now and nudges = nudges so far. A reminder with Never leaves the list. A repeating one moves its due to the next occurrence strictly after now, counted from its own due time: daily = +n days, weekly = +n weeks, monthly = +n months (a 31st stays on the last day of short months and returns to the 31st). Its nudge count then starts again.
- Done text: 1 nudge or fewer = "On time"; otherwise "After N nudges".
- Bring back: the reminder returns with the due time it had when ticked (a repeating one that still exists gets that earlier due back; otherwise it is added again) and the Done entry goes.
- Snooze (In 10 minutes, In 1 hour, This evening, Tomorrow morning): sets due to the new time; nudges count again from there.
- Shortcut: a reminder with a non-empty shortcut name can run it from the nudge or from its row.
- Tick when run: with tickWhenRun on (the default, also for reminders saved before 0.3), running the shortcut from the row or from the nudge's Run button ticks the reminder off at the same moment by the normal Tick rule (Done entry, a repeating one moves on, nudges stop; Bring back undoes it). With it off, running never ticks the reminder off, never moves its due time and never changes its nudge count; it keeps nudging until ticked off (as in 0.2). "Try it" on the edit screen never ticks.
- Shortcut list: the names of the user's shortcuts, kept in the app's settings on the iPhone, sorted A-Z, without the helper "AMS Persistent Reminder Helper" and the old name "AMS Reminder List". Empty until loaded.
- Colour: only shown when the reminder repeats. Switching a coloured reminder to Never keeps the colour in the data but does not show it; it shows again if the reminder repeats again.
- Pause (0.4): a reminder is paused while pausedUntil is set and later than now. All nudges are paused while the all-nudges mode is Off, or is Until a time later than now. Pause never changes due, repeats, the nudge count or Done; it only stops nudges from being planned.
- Pause times: "Tomorrow" = tomorrow 08:00. "Pick a day" = 08:00 on the chosen day (a day from tomorrow on). Nudges resume at that moment by themselves. "Nudge again now" clears pausedUntil. Planning (section 6) plans a paused reminder's nudges only from the pause's end: the first nudge is at the later of its due time and the pause's end, then every N minutes. A reminder that is waiting when its pause ends starts nudging at the pause's end (count from there). Ticking a paused reminder works as always.
- Weekend pause (0.5): sets pausedFrom to Saturday 00:00 (or now, if it is already Saturday or Sunday) and pausedUntil to the next Monday 08:00. No nudges are planned in between. Row: "Paused for the weekend".
- Louder (0.5, switch default on, per reminder `louder` and the Settings switch): from the 4th nudge the interval is halved (never under 1 minute) and the stronger sound is used.
- Sound (0.5): iPhone (default), Chime, Bell, Marimba, Pop, Rise, Knock; tapping one in the picker plays it. Used by every nudge of that reminder.
- Quiet hours (0.5): no nudges are planned between start and end (may cross midnight). A reminder still waiting gets its next nudge at the end of the quiet hours.
- Stop nudging at (0.5): `stopAt` minutes after midnight. Nudges after that time on the reminder's due day are not planned. It stays on the list; row: "Stopped nudging at 18:00".
- Later buttons (0.5): three of the seven choices; each moves due to now + that time (This evening = 19:00, or Tomorrow morning 08:00 late in the day).
- Repeat (0.5): Never, Daily, Weekly, Monthly, On days (weekdays set; chips Weekdays = Mon-Fri, Weekend = Sat+Sun; next = the next chosen day after now at the same time), Hours (every 1-12 hours), Days (every 1-30 days). afterDone: the next time is counted from doneAt (+ the interval) instead of from the old due time; row words such as "3 days after done".
- Skip (0.5): for a repeating reminder, moves due to its next time by the repeat rule without a nudge; adds a Done entry with skipped = true, shown as "Skipped"; it counts neither as done nor as late and does not count in the green ring.
- Quick move (0.5): swipe Later = In 15 minutes, In 1 hour, Tonight 19:00, Tomorrow 08:00; sets due like a snooze.
- Place (0.5): `place` {name, latitude, longitude, radius 100/200/500, onArrive}. The reminder starts nudging (its due becomes now) when the iPhone reports entering (onArrive) or leaving the circle, also while the app is closed (region monitoring, location "Always"). Such reminders are in the group "At a place"; row: "When you arrive at Home" / "When you leave Home".
- Note (0.5): free text shown under the title and in the nudge.
- Action (0.5): kind call (a contact's number or a typed number; opens `tel:`) or link (a web address; opens it); label = the contact's name or the address. Press and hold the row, or the nudge's first button ("Call Anna" / "Open link"). A reminder with a shortcut keeps "Run: ..." first.
- Undo after ticking (0.5): a bar "Ticked off: <title>" with "Undo" for 5 seconds; Undo = Bring back.
- Speak (0.5): see section 5, Reminders. Time words: at 3 / at 3 pm / at 15:30 / half past 4 (next such time; 24 h if no am/pm and already past: the next day), in N minutes, in N hours, tomorrow (same time, or 08:00 with no time), tonight / this evening = 19:00, tomorrow morning = 08:00, weekday names (the next such day). The time words are removed from the title. Nothing heard: "I didn't catch that".
- Forgetting: Done entries older than 30 days (counted from the start of today) are dropped.

## 4. Quick times
- In 10 min: now + 10 minutes. In 1 hour: now + 1 hour.
- This evening: today 19:00. After 19:00 the button reads "Tomorrow evening" and means tomorrow 19:00.
- Tomorrow 8:00: tomorrow at 08:00.
- On a nudge: "This evening" the same way; late in the day (after 19:00) it reads "Tomorrow morning" and means 08:00 the next day.
- By hand: day (Today / Tomorrow / Pick a day with a calendar), hour from a grid 06:00-21:00, minutes :00 :15 :30 :45.

## 5. Screens
### Tab bar
Two tabs with large hand-drawn icons: Reminders (orange bell) and Settings (purple gear; the tab label stays "Reminders").

### Reminders
- Big title "Persistent Reminders" in orange (the colour of the Reminders bell; 0.3.4). The tab label stays "Reminders". No date line under the title (removed in 0.3.4).
- When all nudges are paused (Settings › Nudges, 0.4) the top of the list shows "Nudges are paused until <day, 08:00>" or, for Off, "Nudges are off.", with a "Turn on" button that sets Nudges to On.
- No strip (the old "2 done · 4 to go today" line and its `today-pill` are removed). A round green button `done-button` at the bottom right: the green ring of today (done today of done today + still to go today) with the number done today inside it. Tap opens Done.
- Groups, each sorted by time, empty ones hidden: Waiting for you (orange; due <= now), Today (blue), Tomorrow, Later. Calm empty state when there is nothing.
- Row: round tick circle (tap = done, short happy buzz); title; small grey line: waiting = "Nudging every 5 min · 3rd nudge", repeating = "Every day" / "Every Thursday" / "Every month", otherwise "Nudge every 10 min"; time on the right. A paused reminder (0.4): the small grey line reads "Paused until tomorrow 08:00" or "Paused until Mon 23 Nov, 08:00" and a small purple pause mark (two short upright lines) takes the place of the bell / repeat mark; it stays in its group and can be ticked off. Since 0.3.4 a row shows no shortcut mark (the purple play button of 0.3.3 is gone); the edit screen still shows the shortcut. Ticking (0.3.4): the circle turns into a green tick, the title is not struck through, then the reminder leaves the list. A repeating reminder with a colour stands in a frame of its colour (2 pt line, corner 12, 2 pt inside the row) with a 10 % tint of it inside (0.3.2), shows a thin colour bar (`colour-bar-<title>`) at the left of the row, its tick circle in that colour and its small repeat mark in that colour. A reminder with Repeat Never never shows a colour.
- Tap a row = change it. Swipe left (0.4; 0.5 adds Later) = Delete, "Later" (blue; In 15 minutes / In 1 hour / Tonight 19:00 / Tomorrow 08:00) and a purple "Pause" button; Pause opens a menu: "Until tomorrow 08:00" (sets pausedUntil), "Weekend" (0.5), "Pick a day…" (opens the reminder's page with the calendar), or, when already paused, "Nudge again now" (clears pausedUntil). Swipe right = green "Done" (full swipe ticks off) and, for a repeating reminder, grey "Skip" (0.5). Pause choices (0.5) are chips: On · Tomorrow · Weekend · Pick a day (· Off in Settings), filled purple = chosen, wrapping to two rows when narrow. Press and hold (0.5 s) a row with a shortcut = short buzz (haptic), then the shortcut runs (see section 6a) and, if tickWhenRun is on, the reminder is ticked off. Rows without a shortcut: nothing happens on press and hold.
- Round full-colour orange button with a white plus (`ControlMark.add`) at the bottom LEFT: new reminder (0.3.4; it replaces the wide "New reminder" bar). 0.5: a short tap opens an empty New reminder page; press and hold records speech (apple speech recognition), and on release opens the page filled with the title and time (section 3, Speak). A small caption "Hold to speak" sits beside the plus.
- Group "At a place" (0.5) holds reminders with a place. A row shows its note under the title when it has one. After a tick, the bar "Ticked off: <title>" with "Undo" shows for 5 seconds. The round green `done-button` stays at the bottom right.

### New reminder / Change reminder
- Cancel and Save (Escape = Cancel where there is a keyboard). Save needs a title.
- A text field for what it is. WHEN: the four quick buttons, or day + hour grid + minutes. REPEAT (0.5, chips): Never / Daily / Weekly / Monthly / On days / Hours / Days; On days shows seven buttons M T W T F S S and the chips Weekdays and Weekend; Hours 1-12; Days 1-30; a switch "Count from when I tick it off" (afterDone); when Daily, Weekly or Monthly (and the others), a row of colour dots right under it: `colour-none` (a crossed circle) and `colour-<name>` for red, orange, yellow, green, teal, blue, purple, pink; the chosen one has a ring. NUDGE ME EVERY: 1 / 5 / 10 / 15 / 30 / 60 minutes (starts with the Settings choice). SHORTCUT (heading, under NUDGE ME EVERY): a text field "Name of a shortcut (optional)" (no auto-capitals, no auto-correct); under it a small line with a play mark: "Press and hold the nudge or the row to run it."; when a name is typed (not only spaces) a small "Try it" button next to the field runs the shortcut at once (section 6a). Next to the field a purple "Pick" button (`pick-shortcut`) opens "Your shortcuts" (section 6b); the chosen name goes into the field. Under the field a switch "Tick off when it runs" (`tick-when-run`, on by default) sets tickWhenRun; the small line under it reads "Press and hold the nudge or the row to run it." When the switch is on, running the shortcut also gives the short happy buzz of ticking off.
- PAUSE NUDGES (0.4, purple heading, under SHORTCUT): a choice row On / Tomorrow / Weekend / Pick a day (0.5 adds Weekend). On = not paused. Tomorrow = pausedUntil tomorrow 08:00. Pick a day opens a calendar; pausedUntil = 08:00 on that day. A small line under the row says when nudges come back (or that they are on). Save keeps it; Cancel drops it.
- 0.5 adds, on the same page: NOTE (a text field); SOUND (the seven sounds, tap to hear); STOP NUDGING AT (a time); START AT A PLACE (name, "Use where I am now", a small map, 100 / 200 / 500 m, "When I arrive" / "When I leave"); CALL OR LINK (pick a contact, type a number, or type a web address).
- Changing an existing reminder also shows a Delete button.

### Done (from Settings, or by tapping the round button)
- Green ring "Nice work! 4 of 5 done today" (done today of done today + still to go today). A skipped entry (0.5) reads "Skipped" and is not counted.
- Today and earlier days, newest first; each line the title, the time and "On time" / "After 3 nudges".
- Swipe left = Bring back. Entries older than 30 days are tidied away.

### Settings
- Done; Shortcuts part (purple heading; row `settings-shortcuts` "Your shortcuts" showing "37 loaded" or "None yet", opens the list page of section 6b; footer: "Load them once with the helper, then pick them on each reminder."; a "Load again" action); Nudge me every (starting choice for new reminders, 5 min at first); Nudges (0.3.4 switch; 0.4: a choice row, in 0.5 called "Pause all nudges": On / Tomorrow / Weekend / Pick a day / Off, On by default, stored in the app's settings on the iPhone). Tomorrow and Pick a day pause every reminder at once and resume by themselves at 08:00 on that day; Off pauses until the user sets On. A line under the row says when nudges come back. While paused, none are planned, reminders stay in the list, and the Reminders screen shows the pause line with a "Turn on" button. On = nudges are planned again. If the iPhone does not allow notifications for the app, the row shows a "Turn on" button that opens the iPhone's settings for the app (it replaces the read-only "Nudges allowed? Yes" row); Nudge more often when I don't react (0.5 switch, on); Quiet hours (0.5: switch, from, to); Later buttons (0.5: choose 3 of 7); Keep it safe (0.5: "Keep a copy in iCloud" switch, the time of the last save, "Bring back from iCloud…", "Save a copy…", "Bring back a copy…"; each bring-back first keeps the current list as a safety copy); How it works; What's new (every version, newest first); the version number at the bottom. The Settings heading is purple (the colour of the Settings tab mark).

## 6. The nudge
- A message at the due time, also on the lock screen, then every N minutes: "Since 08:00 · 3rd nudge".
- Press and hold for buttons: [Run: <shortcut name> (only when the reminder has a shortcut; always first)], [Call <name> / Open link (0.5, when the reminder has one)], Done, and (0.5) the three later buttons chosen in Settings (default In 10 minutes, In 1 hour, This evening; late in the day This evening reads Tomorrow morning, 08:00). The note is shown in the message. Sound = the reminder's sound; louder from the 4th nudge. Done ticks it off without opening the app (including moving on a repeating one).
- Planning: the iPhone holds about 64 planned messages, so the app plans up to 60 nudges ahead, earliest first across all reminders. It tops them up every time it opens or the list changes. A reminder left for many hours may go quiet until the app is opened.
- Permission: if the iPhone does not allow nudges, the Nudges row in Settings offers a "Turn on" button to the iPhone's settings. Pause (0.4): while all nudges are paused, none are planned; for a paused reminder, nudges are planned only from the pause's end. When the pause ends the nudges start again by themselves at 08:00 of the chosen day (the app plans them ahead, so no opening is needed).

### 6a. Running a shortcut
- The name must match the shortcut's name in the Shortcuts app exactly (same capitals and spaces), e.g. "Call Robin Example". If it does not, the Shortcuts app says it cannot find it.
- Handover: the app opens the link `shortcuts://run-shortcut?name=<percent-encoded name>`. The Shortcuts app runs it; no result is waited for.
- From the nudge: the Run action has the option "open the app" (foreground), so pressing it opens the app for a moment, which then makes the handover. With tickWhenRun on, the reminder is ticked off at the same moment (the handover still happens); with it off it stays on the list and keeps nudging until ticked off.
- Notification categories: `nudge` (Done, In 10 minutes, In 1 hour, This evening) and `nudge-late` (the same with Tomorrow morning) for reminders without a shortcut. A reminder with a shortcut gets its own pair, `nudge-sc-<uuid>` and `nudge-late-sc-<uuid>` (uuid = the reminder id), whose first action is "Run: <name>" (opens the app); the other four actions are as before. The categories are registered together before nudges are planned and are rebuilt whenever the list changes; each planned nudge carries the category of its reminder.
- From the row: a long press of 0.5 s on a row with a shortcut gives a short haptic buzz and makes the same handover and, with tickWhenRun on, ticks the reminder off with the happy buzz. A tap still opens the reminder; swipes are unchanged.
- From the edit screen: "Try it" makes the same handover and never ticks.

### 6b. Your shortcuts (the list page)
- Opened by the Pick button on the edit screen (`pick-shortcut`) or the Settings row (`settings-shortcuts`). A list (`shortcut-picker`) of the stored names with a search field at the top; each row `shortcut-option-<name>`; tapping one puts the name into the Shortcut field and closes the page. A name can still be typed by hand.
- An iPhone app cannot read the user's shortcuts, so a helper shortcut "AMS Persistent Reminder Helper" does it. First time (empty list) the page says so and shows two steps: "1. Add the helper" (`add-helper`) and "2. Load my shortcuts" (`load-shortcuts`). Later "Load again" (bottom of the page, and in Settings › Shortcuts › Your shortcuts) runs the helper again and comes back with the new list.
- Add the helper (`add-helper`): a share sheet with the bundled, signed file `AMS Persistent Reminder Helper.shortcut`; the user chooses Shortcuts, then "Add Shortcut". (0.3 opened `shortcuts://import-shortcut?url=…`; iOS 27 answers "The shortcut URL provided was invalid", so 0.3.1 dropped it, and the separate `share-helper` line with it.) The helper also syncs from the Mac's Shortcuts through iCloud.
- Nudge buttons are answered with the completion-handler delegate methods on the main thread (0.3.1). The async forms crashed: iOS finished them on a background thread and UIKit aborted (TestFlight crash reports, 0.1 and 0.3).
- Load: the app runs the helper by `shortcuts://run-shortcut?name=AMS%20Persistent%20Reminder%20Helper`. The Shortcuts app flashes up, collects the names and opens the link back `amsreminder://shortcuts?names=<one name per line, encoded>`. The app stores them sorted A-Z, without "AMS Persistent Reminder Helper" and "AMS Reminder List", and shows the list. The first time, iOS may ask whether "AMS Persistent Reminder Helper" may open AMS Reminder (Allow / Always Allow).
- The helper file `App/Resources/AMS Persistent Reminder Helper.shortcut` is built and signed by `python3 Tools/make-helper-shortcut.py`.

## 7. Keeping data
- One data file on this iPhone; one safety copy per day, the last 7 days kept; never put in a public repository.
- iCloud (0.5): a copy of the list is kept in the iCloud key-value store (switch "Keep a copy in iCloud", on by default) so it returns on a new iPhone; the time of the last save is shown. "Bring back from iCloud…" restores it after keeping the current list as a safety copy. "Save a copy…" writes a file in Files; "Bring back a copy…" reads one (safety copy first).
- Permissions (0.5): microphone and speech recognition (speak a reminder); location when-in-use and Always (start at a place); contacts (a picker only, no list is read); notifications as before.
- The shortcut name is stored with the reminder as the field `shortcut`. Lists saved by 0.1 (no such field) open fine. The colour is stored as `colour`; a missing or unknown value reads as none. The switch is stored as `tickWhenRun`; a missing field reads as true. The file format number stays 1; 0.5 adds the optional fields of section 2 (note, action, sound, louder, stopAt, every, weekdays, afterDone, place, pausedFrom; skipped on a Done entry), and a list written by 0.4 or earlier opens unchanged.
- The shortcut list is kept in the app's settings on the iPhone (not in the reminders file) and is not part of the safety copy.

## 8. Versions
0.1 (19 November 2026): the first version.
0.2, build 3 (19 Nov 2026): a reminder can hold the name of an Apple Shortcut; Shortcut field and "Try it" on the edit screen; "Run: <name>" first button on the nudge; purple play mark and press-and-hold on the row; field `shortcut` in the saved file (format still 1).
0.3, build 4 (19 Nov 2026): switch "Tick off when it runs" (`tickWhenRun`, default on, also for old reminders) ticks the reminder off when its shortcut runs from the row or the nudge; "Pick" button and "Your shortcuts" list page filled by the helper shortcut "AMS Reminder List" (link back `amsreminder://shortcuts`); Settings "Shortcuts" part; file format still 1.
0.3 also: the "done · to go" strip is replaced by a round `done-button` (green ring with the number done) at the bottom right; repeating reminders can wear one of eight colours (`colour`, bar, tick circle and repeat mark), format still 1.
0.3.1 (19 Nov 2026): fixed the crash when a nudge button is pressed (delegate answers on the main thread); "Add the helper" now uses the share sheet (the import link is refused by iOS 27).
0.3.2 (19 Nov 2026): a coloured repeating reminder gets a coloured frame and a faint tint (his ask: the bar alone was too subtle).
0.3.3 (19 Nov 2026), his ask: the row has two tap areas. Tick area (`tick-<title>`): circle, title and small line, most of the row; tap = tick off with the buzz and green tick. Edit area (`edit-<title>`): the time with a small pencil mark (`ControlMark.edit`) under it, and the shortcut button; tap = change it. Press and hold either area 0.5 s = run the shortcut. The shortcut mark is a 22 pt filled purple circle with a white play mark. The coloured frame uses a continuous corner of 19 pt, 3 pt inside the row, line 2.5 pt, so the list card's own corner never cuts it.
0.3.4 (19 Nov 2026), his asks: ticking shows a green tick without strike-through, then the reminder leaves; the round purple play button on the row is removed (press and hold still runs the shortcut); the date line is removed; the Reminders heading reads "Persistent Reminders" in orange; the Settings heading is purple; the wide "New reminder" bar becomes a round orange plus button at the bottom left; Settings "Nudges allowed" becomes the switch "Nudges" (off = all nudges paused) with a "Turn on" button when the iPhone refuses, and the Reminders screen shows "Nudges are paused." with "Turn on". Guide: new part "Signs in this app", and a line on loading new shortcuts.
0.4 (19 Nov 2026), his ask ("a pause button so I could pause the reminder for a day or until a specific date defined in the calendar"; he picked both kinds): pause one reminder (field `pausedUntil`; "Pause nudges" part on the edit screen; purple Pause swipe button; paused line and purple pause mark on the row) and pause all nudges (Settings › Nudges becomes On / Tomorrow / Pick a day / Off; the 0.3.4 off switch reads as Off; "Nudges are paused until …" with "Turn on" on the Reminders screen). Resumes at 08:00 of the chosen day; nothing is moved or ticked. File format still 1. Guide: pausing described in four parts; "Signs in this app" gains the purple pause mark.
0.5, build 10 (19 Nov 2026): speak a new reminder (hold the plus); weekend pause; louder when ignored; own sound; quiet hours; stop nudging at a time; choose the later buttons; repeat on chosen days / every few hours / every few days (chips); count from when ticked; skip this time; quick move (Later); start at a place; note; call or open a link; undo after ticking; iCloud copy and save/restore a copy. File format still 1 with new optional fields. Guide: new parts Speaking a new reminder, Starting at a place, Calling or opening a link; changed parts and Signs updated.
0.5.1 (20 Nov 2026): the name under the icon is "Persistent" (was "AMS Reminder"), so searching "persistent" finds the app; the iPhone search matches only the start of a word.
0.5.2 (20 Nov 2026), his ask (the name should say which app it belongs to): the helper shortcut is renamed from "AMS Reminder List" to "AMS Persistent Reminder Helper"; file `App/Resources/AMS Persistent Reminder Helper.shortcut`; run link `shortcuts://run-shortcut?name=AMS%20Persistent%20Reminder%20Helper`; the stored list leaves out both the new and the old name. The old helper is never shown and can be deleted in Shortcuts; the new one is already in his Mac's Shortcuts and syncs to the iPhone. Stored names stay. Guide and What's new updated.
0.6, build 13 (15 Dec 2026): How it works becomes a picture guide (section 9); the course line opens the Persistent Reminder Tour. Nothing else changed.
0.6.1, build 14 (26 Dec 2026): reminder code only. `NoticeQueue`: categories, planning and clearing run on one serial background queue; only nudges no longer wanted are removed, the rest are replaced in place (before: all removed on the main thread, then added). A nudge button's answer is given after that work is done (`Nudger.whenPlanned`). `Store.listUnread`: while the list's file is there but cannot be opened (before the first unlock) nothing is planned, removed or saved. A failed add shows "The nudges could not be planned: <why>" at the top of Reminders (`nudge-problem`). At launch the nudge buttons are registered from the list, not emptied. A nudge button or a place reached while the list cannot be opened is kept in `held-answers.json` (no words, only which reminder, what and when; readable before the first unlock) and applied by `Store.catchUp` after the unlock, the next time the app wakes or opens, and before any new answer or place. A kept Done or Later counts only when the reminder's time had come, Done once per reminder at most, so applying the file twice changes nothing. A kept Done takes that reminder's planned nudges away at once; a kept Later only those before the new time, and when none is planned at or after it, one is set at the new time first. The answer to a nudge button waits at most 8 seconds. Each change also asks the system to stay awake until it is done, and keeps the planned ids on the device (`noticeQueue.planned`), so old ones can be removed even when the system does not say what waits.

## 9. How it works (0.6)
- Screen `guide` (Settings › How it works). First row `guide-course`: "Course: learn it with a practice screen", opens https://claude.ai/artifact/4SiuBoiG4XH4BLZ1qJMf3s (the "Persistent Reminder Tour", 5 chapters, 35 steps; source `Docs/intro/index.html`).
- Parts (`Guide.guide`, App/Sources/Guide.swift): a heading in its part's colour (orange Reminders, blue a reminder's page, purple nudges and Settings, green Done), at most one picture, then 2–6 lines of one sentence each. The first `marked` lines start with a numbered circle (`GuideNumber`: black with white digits by day, white with black by night) matching the circle drawn in the picture; other lines start with a small dot in the part's colour.
- 16 parts, 11 with a picture: The Reminders screen (5 circles), Swiping a row (3), A new reminder (5), Repeat and colour (4), How it nudges (4), Pause, shortcut, note and link (5), Your shortcuts (2), Starting at a place (5), Done (none), Settings (2), Keep it safe (3) — 38 circles. Lines only: What this app is, Answering a nudge, Speaking a new reminder, A gentle limit, Signs in this app (21 signs).
- A picture is a button `guide-picture-<name>` with the capsule "Tap to see it bigger". It opens `GuideViewer` as a sheet: the picture as wide as the screen (pinch up to 3×, double-tap 2×), the part's lines under it, and Done (`guide-viewer-done`, also Escape on a keyboard).
- Pictures: `App/Resources/Guide.xcassets/guide-<name>.imageset`, day JPEG + night JPEG as the dark appearance (the system picks by the phone's look; no code), 2 px a point, JPEG 80, 11 pictures ≈ 1.3 MB.
- Making them: on ONE own cloned simulator (addressed by id), `simctl ui <id> appearance light`, then run `GuideUITests/testGuidePictures` with `TEST_RUNNER_GUIDE_SHOTS=<day folder>`; again with `dark` into a night folder. Grant location Always (`simctl privacy <id> grant location-always <bundle>`) and set a location after the app is installed, or the place picture shows no map. The test starts with `-uiTesting -sample -guide`: invented reminders (the Today ones within the next hour, so pictures can be taken late in the day) and invented shortcut names. Each shot = `<name>.png` (whole screen) + `<name>.json` (frames of named elements in points, taken once the page stands still). Then `python3 Tools/guide-pictures.py <day> <night>` cuts each part (top/bottom in `Tools/guide-crops.json`, which may add points for circles that have no element) and draws the circles.
- Screen test: `GuideUITests/testGuideOpens` finds `guide`, `guide-course`, opens `guide-picture-reminders` and closes it with `guide-viewer-done`.

### 9a. The guide's full words until 0.5.2 (every detail, kept here)
### What this app is
- Persistent Reminders is for the things you must not forget. A normal reminder tells you once and is gone. This one keeps nudging you, again and again, until you tick it off.
- It is made for the iPhone, held upright. Your list lives on your iPhone, and a copy is kept safe in your iCloud.
- To find the app, type “persistent” in the iPhone search. The name under the icon is “Persistent”.

### The Reminders screen
- The big orange title says Persistent Reminders. The tab at the bottom still says Reminders.
- Your reminders stand in groups. “Waiting for you” (orange) holds the ones whose time has come: they are nudging you now. Then come Today (blue), Tomorrow and Later.
- At the bottom left, the round orange button with a white plus makes a new reminder. At the bottom right, the round green button shows the green ring of today with the number you have done inside it. Tap it to open the list of what you ticked off.
- Next to the plus a small caption says “Hold to speak”. A short tap on the plus opens an empty page. Press and hold it and say your reminder instead (see “Speaking a new reminder”).
- Reminders that start at a place (“When you arrive at Home”) stand in their own group “At a place”.
- When you tick a reminder off, a bar “Ticked off: …” with an “Undo” button shows for 5 seconds at the bottom. Press Undo and the reminder comes back as it was.
- If you paused all nudges in Settings, a line “Nudges are paused until …” (or “Nudges are off.”) with a “Turn on” button stands at the top of the list.

### One row
- Tap anywhere on the circle, the title or the small grey line, which is most of the row, and the reminder is done. You feel a short, happy buzz, and the circle turns into a green tick. The title is not struck through. Then the reminder leaves the list.
- In the middle are the title and a small grey line. A waiting reminder says, for example, “Nudging every 5 min · 3rd nudge”. Other ones say how they repeat (“Every day”, “Every Thursday”) or “Nudge every 10 min”. A reminder with a note shows the note in small letters under the title. A repeating one counted from when you tick it says, for example, “3 days after done”. One paused over the weekend says “Paused for the weekend”. One that has stopped nudging for today says “Stopped nudging at 18:00”. A paused reminder says “Paused until tomorrow 08:00” (or, for example, “Paused until Mon 23 Nov, 08:00”), with a small purple pause mark, two short upright lines, in place of the bell or the repeat mark. Ticking it off works as always.
- On the right is the time, with a small pencil under it. Tap the time or the pencil to change the reminder.
- A repeating reminder with a colour stands in a frame of that colour, with a faint tint of it inside. A thin bar in that colour sits at the left of the row, and its tick circle and its small repeat mark have the colour too. A one-off reminder never shows a colour.
- Swipe a row to the left and you find: Delete; “Later”, a quick move to In 15 minutes, In 1 hour, Tonight 19:00 or Tomorrow 08:00; and the purple “Pause” button, which offers “Until tomorrow 08:00”, “Weekend” and “Pick a day…” (that opens the reminder’s page). A paused reminder offers “Nudge again now” there instead. Swipe a row to the right to tick it off (green “Done”); a repeating one also shows a grey “Skip” there.
- Press and hold a row that has a shortcut for half a second. You feel a short buzz, and its shortcut runs. If “Tick off when it runs” is on for that reminder, it is ticked off at the same moment. A row that has a call or a link does that when you press and hold it (see “Calling or opening a link”). A row with neither does nothing when you press and hold it.

### Making and changing a reminder
- Press the round orange plus. Type what it is. Then choose when.
- Quick buttons: In 10 min, In 1 hour, This evening (19:00) and Tomorrow 8:00. If it is already past 19:00, “This evening” becomes “Tomorrow evening”.
- Or choose it yourself: the day (Today, Tomorrow, or Pick a day with a calendar), the hour from a grid (06:00 to 21:00), and the minutes (:00, :15, :30, :45).
- Repeat is a row of chips: Never, Daily, Weekly, Monthly, On days, Hours, Days. “On days” shows seven buttons, M T W T F S S: tap the days you want. The chips “Weekdays” and “Weekend” pick them all at once. “Hours” repeats every few hours (1 to 12). “Days” repeats every few days (1 to 30). Under the chips there is a switch “Count from when I tick it off”: the next time is counted from the moment you did it, not from the old time. Water the plants 3 days after you last did it, and the row says “3 days after done”.
- When it repeats, a row of colour dots appears under Repeat: “no colour” (a crossed circle) and Red, Orange, Yellow, Green, Teal, Blue, Purple and Pink. Tap one and it gets a ring. Nudge me every: 1, 5, 10, 15, 30 or 60 minutes.
- Note: a few extra words. They show under the title on the list and in the nudge.
- Sound: each reminder can have its own sound for nudges: iPhone (the usual one), Chime, Bell, Marimba, Pop, Rise or Knock. Tap one to hear it.
- Stop nudging at: choose a time, for example 18:00. After that time on its day there are no more nudges. The reminder stays on the list, and its row says “Stopped nudging at 18:00”.
- Start at a place, Call or open a link: see their own parts below.
- Shortcut: under “Nudge me every” you can type the name of one Apple Shortcut, or press the purple “Pick” button next to the field and choose it from a list. It is optional. Once you have typed a name, a small “Try it” button appears next to the field and runs the shortcut right away.
- Under the field is the switch “Tick off when it runs”. It is on at first. Under it a small line says “Press and hold the nudge or the row to run it.”
- Pause nudges: a choice row On, Tomorrow, Weekend, Pick a day. Tomorrow means no nudges for this reminder until tomorrow at 08:00. Weekend means no nudges on Saturday and Sunday: from Saturday 00:00 (or from now, if it is already the weekend) until Monday 08:00. Pick a day opens a calendar, and the nudges come back on that day at 08:00. A small line under it says when the nudges come back. Cancel drops the choice, Save keeps it.
- Cancel leaves without saving. Save keeps it. When you change an existing reminder, a Delete button is there too.

### How the nudging works
- At the time you chose, your iPhone shows a message, also on the lock screen. The first nudge comes at that exact time. After that it nudges again every few minutes, as often as you chose, until you tick it off. The message says, for example, “Since 08:00 · 3rd nudge”.
- On the row, the nudge count grows by itself while you look at it.
- Louder when ignored: with the switch “Nudge more often when I don’t react” on (it is on at first), the nudges get more insistent. From the 4th nudge they come twice as often, but never closer than 1 minute, and with a stronger sound. Switch it off in Settings if you like them even.
- Quiet hours: in Settings you can choose hours with no nudges, for example 22:00 to 07:00. Whatever is still waiting nudges you when the quiet hours end.
- You can pause one reminder (see “Making and changing a reminder”) or all of them (see Settings). While it is paused it does not nudge you. Nothing is lost: a pause never moves a reminder or ticks it off, and when the pause ends the nudges simply start again, at 08:00 on the day you chose (for the weekend: Monday 08:00).

### Answering a nudge
- Press and hold the message. Buttons appear: Done and three “later” buttons. At first they are In 10 minutes, In 1 hour and This evening; you can choose which three in Settings. If the reminder has a shortcut, the first button is “Run: ” and the name of the shortcut, before all the others. If it has a call or a link, the first button is “Call Anna” or “Open link”. Late in the day, “This evening” turns into “Tomorrow morning, 08:00”. The note of the reminder shows in the message too.
- Done ticks it off at once. You do not even have to open the app. “Run” also ticks it off when “Tick off when it runs” is on for that reminder. The other buttons move the reminder to a later time, and the nudges start again from there.

### Running a shortcut
- Every reminder can hold the name of one Apple Shortcut. Example: you have a shortcut that calls Robin Example. Make a reminder “Call Robin”, and in the Shortcut field type its name: Call Robin Example.
- The name must be the same as in the Shortcuts app, with the same capitals and the same spaces. If it is not, the Shortcuts app says it cannot find it. Press “Try it” once to check.
- When the reminder nudges you, press and hold the message and press “Run: Call Robin Example”. Persistent opens for a moment and hands over to the Shortcuts app, which runs the shortcut. Here it starts the phone call.
- Or open the app and press and hold the row on the Reminders screen. You feel a short buzz, and the shortcut runs.
- “Tick off when it runs” is a switch on the edit screen, under the Shortcut field. It is on at first, also for reminders that already had a shortcut. While it is on, running the shortcut ticks the reminder off at the same moment, with the short happy buzz. It goes to Done (where “Bring back” undoes it), a repeating one moves on to its next time, and the nudges stop.
- Switch it off if you want the reminder to stay. Then the shortcut runs and the reminder keeps nudging you until you tick it off yourself, for example after the call.

### Shortcuts
- You can type the name of a shortcut, or pick it from a list. Next to the Shortcut field is a purple “Pick” button. It opens “Your shortcuts”: the names of all your shortcuts, with a search field at the top. Tap one and it goes into the field.
- An iPhone app cannot look at your shortcuts by itself. So a small helper shortcut called “AMS Persistent Reminder Helper” does it for the app. You set it up once.
- The first time, the list page says so and shows two steps. Step 1, “Add the helper”: the iPhone's share list opens. Choose Shortcuts in it, then press “Add Shortcut”. If “AMS Persistent Reminder Helper” is already in your Shortcuts app (it comes over by itself from your Mac), skip this step. Step 2, “Load my shortcuts”: it runs the helper. The Shortcuts app flashes up for a moment and comes back with your list.
- The first time it runs, your iPhone may ask whether “AMS Persistent Reminder Helper” may open Persistent. Answer Allow, or Always Allow.
- Your list is kept on the iPhone. After you make new shortcuts, press “Load again” at the bottom of the list page, or in Settings › Shortcuts › Your shortcuts. It runs the helper shortcut, the Shortcuts app flashes up for a moment, and it comes back with the new list. The helper itself does not show up in the list.

### Speaking a new reminder
- Press and hold the round orange plus and say it, for example “Call Robin tomorrow at 3”. Let go, and the New reminder page opens, filled in with your words and the time. Check it and press Save.
- It understands: at 3, at 3 pm, at 15:30, half past 4, in 20 minutes, in 2 hours, tomorrow, tonight or this evening (19:00), tomorrow morning (08:00), and the names of the weekdays.
- If nothing was heard, it says “I didn’t catch that”. The first time, your iPhone asks to use the microphone and speech recognition. A short tap on the plus still opens an empty page.

### Starting at a place
- “Start at a place” on a reminder: give the place a name (Home), press “Use where I am now”, and check it on the small map. Choose how close you must be: 100, 200 or 500 metres. Then choose “When I arrive” or “When I leave”.
- The reminder starts nudging when you get there, even while the app is closed. For that your iPhone must allow location “Always” for the app; it asks you.
- Such reminders stand in their own group “At a place”, and the row says, for example, “When you arrive at Home”.

### Calling or opening a link
- On a reminder you can choose “Call” and pick a contact or type a number, or “Link” and type a web address.
- Press and hold the row to do it. On a nudge, the first button says “Call Anna” or “Open link”. Your iPhone asks once to look at your contacts if you pick one.

### Ticking off and repeating
- A reminder with Repeat set to Never leaves the list when you tick it (and it shows no colour; if you switch a coloured reminder to Never, the colour is kept and comes back when it repeats again). A repeating one moves on to its next day, week or month, and starts nudging again then.
- A monthly reminder on the 31st goes to the last day of a short month, and then comes back to the 31st.
- A reminder set to “On days” goes to the next day you chose. “Hours” and “Days” move on by that many hours or days. With “Count from when I tick it off” the next time is counted from the moment you ticked it.
- Skip this time: swipe a repeating reminder to the right and press the grey “Skip” beside “Done”. It moves to its next time without being done. In Done it shows “Skipped”, and it counts neither as done nor as late.

### A gentle limit
- Your iPhone lets an app plan only about 60 nudges ahead. The app plans the earliest ones first, across all your reminders, and opens each time you use it to top them up.
- So if a reminder has been left for many hours, it may go quiet until you open the app again. Opening the app wakes it up. Ticking things off keeps this simple.

### Done
- Settings › Done lists what you ticked off. At the top a green ring says, for example, “Nice work! 4 of 5 done today”.
- Below you find today and earlier days. Each line says “On time” or, for example, “After 3 nudges”, or “Skipped” if you skipped it.
- Ticked something by mistake? Swipe it to the left and press “Bring back”. It returns with the time it had.
- Lines older than 30 days are tidied away by themselves.

### Settings, and your data
- Nudge me every: the choice that a new reminder starts with. At first it is 5 minutes. Each reminder can still have its own.
- “Pause all nudges” is a choice row: On, Tomorrow, Weekend, Pick a day, Off. Tomorrow and Pick a day pause the nudges of every reminder at once, and they come back by themselves at 08:00 on that day. Weekend pauses them on Saturday and Sunday, until Monday 08:00. Off means no nudges until you switch them On again. A small line under the row says when they come back. Your reminders stay in the list all the time. If your iPhone itself does not let the app nudge you, the row shows a “Turn on” button that opens the iPhone’s settings for the app. While all nudges are paused, the Reminders screen says so too, with a “Turn on” button.
- The Settings title is purple, like the Settings mark at the bottom right.
- “Nudge more often when I don’t react”: a switch, on at first. From the 4th nudge they come twice as often, with a stronger sound.
- Quiet hours: choose a start and an end, for example 22:00 and 07:00. No nudges in between; what is still waiting nudges when they end.
- Choose the “later” buttons: pick 3 of 5 min, 10 min, 15 min, 30 min, 1 hour, 2 hours and This evening. At first: 10 min, 1 hour, This evening. They are the buttons on a nudge.
- Shortcuts (purple heading): “Your shortcuts” says how many are loaded, for example “37 loaded”, or “None yet”. It opens the list page, where you can load them or load them again.
- How it works is this guide. What’s new lists every version. The version number stands at the bottom.
- Your reminders live on this iPhone. Once a day the app keeps a safety copy of your list, and keeps the last 7 days.
- Keep it safe (Settings): “Keep a copy in iCloud” keeps a copy of your list in your iCloud, so it comes back on a new iPhone by itself. It says when it was last saved. “Bring back from iCloud…” puts that copy back; your current list is kept as a safety copy first.
- “Save a copy…” makes a file in Files. “Bring back a copy…” reads such a file; again, your current list is kept as a safety copy first.

### Signs in this app
- Round orange button with a white plus: make a new reminder.
- Round green button with a green ring and a number: how many you have done today. Tap it to open Done.
- Empty circle at the left of a row: not done yet. Tap it and it turns into a green tick.
- Green tick: done. In a row it shows for a moment before the reminder leaves; in Done it marks what you ticked off.
- Orange: the time has come and the reminder is nudging you. The circle, the small bell and the grey line turn orange, and the group “Waiting for you” is orange. The title Persistent Reminders and the bell at the bottom are orange too.
- Small circling arrows beside the grey line: the reminder repeats.
- Small purple pause mark (two short upright lines) beside the grey line: this reminder is paused and does not nudge you until the time the line names. Purple is also the colour of the Pause button and of “Pause nudges”.
- A colour (frame, thin bar at the left, circle and repeat mark): the colour you gave a repeating reminder. A crossed circle in the colour row means no colour.
- Ring around a colour dot: the colour you chose.
- Small pencil under the time: tap the time or the pencil to change the reminder.
- Purple play mark: a shortcut. It stands beside the shortcut hint on the edit screen, in front of each name in “Your shortcuts” and at the Shortcuts row in Settings. Purple is also the colour of the Settings heading and the Settings mark at the bottom right. Purple also means nudges and pausing them: the pause mark, the Pause button and the Nudges row.
- Small blue map mark beside the grey line and at the group “At a place”: the reminder starts when you arrive at or leave a place.
- Purple pause mark with the words “Paused for the weekend”: no nudges on Saturday and Sunday. “Stopped nudging at 18:00” (grey): its stop time has passed for today; the reminder stays on the list.
- “Skipped” in Done: you skipped that time of a repeating reminder. It counts neither as done nor as late.
- Caption “Hold to speak” beside the plus: press and hold the plus to say a reminder. The bar “Ticked off: …” with “Undo”: press Undo within 5 seconds to bring it back.
- Swipe a row to the left: purple “Pause” and blue “Later” (move it to a later time). Swipe it to the right: green “Done” and, on a repeating one, grey “Skip” (skip this time).
- A filled chip (blue on the reminder page, purple in Settings): the one you chose. In “Later buttons on a nudge” the three filled chips are the buttons your nudges show.
- Teal cloud: “Keep it safe” in Settings — the iCloud copy and the copy files.
- Blue: the Today group.

