# On the Clock

[![CI](https://github.com/s-curve-bv/omarchy-on-the-clock/actions/workflows/ci.yml/badge.svg)](https://github.com/s-curve-bv/omarchy-on-the-clock/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/github/license/s-curve-bv/omarchy-on-the-clock)](LICENSE)

Track billable hours and income from the Omarchy bar. Built for freelancers
with a few customers, a handful of projects and a couple of hourly rates.

![On the Clock](preview.png)

## Features

- **Timer in the bar.** ▶ starts the project you worked on last; ■ stops it
  and books the time, rounded to the nearest 15 minutes, on the day it
  started.
- **What did you do?** After stopping, the panel asks. Calendar meetings
  from that time are offered with one click; anything you type is saved as
  a note.
- **Idle check.** Away while the timer runs? You choose to keep or discard
  that time.
- **Week grid.** Projects × days in 15-minute steps, by mouse or keyboard,
  with notes (one line per thing done) under the grid.
- **Calls.** With the On Air plugin, a camera or microphone call is booked
  as a meeting: timed by itself during a linked meeting, otherwise after
  you pick the project.
- **Calendar meetings.** A meeting going on can start the timer with one
  click. Ended meetings of the last two work days wait in Week to be booked
  or skipped, because a meeting doesn't always happen: occurrences of
  recurring meetings you linked to a project, and one-off meetings with a
  project picker. Older ones can be booked from the Calendar tab.
- **Income and targets.** A yearly income target spread over the months by
  work days and holiday weeks (or a fixed monthly one), a marker for
  where you should be today, and a plain forecast: where your pace ends up
  and what it takes per work day to make it.
- **Customers, projects and rates.** Per project an hourly rate, billable or
  internal, and an optional budget in hours or money. Finished work can be
  archived without losing its history.
- **Keyboard first.** w/o/c/a for the tabs, arrows or hjkl in the grid, + and
  − for hours, Enter to pick the bar's project, n for a note, space for the timer.
- **Your data in one JSON file**, with optional git history pushed to a
  private repository of your choice.
- **Demo mode** to try everything on fictional data without touching yours.

## Install

    omarchy plugin add https://github.com/s-curve-bv/omarchy-on-the-clock.git --enable

It needs Omarchy 4.5 or later.

The bar shows the project you worked on last with a ▶ button; click it to
start the timer, and ■ to stop it and book the time. While it runs, the bar
shows the elapsed time. Click the project name to open the panel.

To open the panel from the keyboard, add a binding to
`~/.config/hypr/bindings.lua`, for example:

    o.bind("SUPER + ALT + T", "On the Clock", "omarchy-shell shell toggle s-curve.on-the-clock '{}'")

## What's in the panel

A running timer sits in a strip above the tabs, with what stopping now would
book and on which day. When you stop it, the panel asks what you did: the
calendar meetings during that time are offered with one click, and anything
else you type becomes a line in that day's notes.

- **Week**: projects × days. At the top, the calendar meeting going on now,
  with ▶ to start the timer for it, and the ended meetings of the last two
  work days to be booked or skipped. ▶ on a row starts that project's
  timer; the timer books on the day it started, rounded to the nearest 0:15,
  so it is only offered in the current week. Under the grid are the notes
  of the selected cell, one line per thing done.
- **Overview**: month and year income against target, with a marker for
  where you should be today and plain-language forecasts: where your pace
  ends up and what it takes per work day to reach the target. Below it a
  monthly chart and hours, income and budget use per customer and project.
  With a year target, each month's target is what is still to earn of it
  at the start of that month, spread over the rest of the year by work
  days, and holiday weeks set per month in Admin are left out: with two
  weeks off in December, December's target is lower and the year forecast
  doesn't count on a full December. A month after a good one asks less,
  after a slow one more. The chart shows each month's target over its bar,
  and a dashed line for an average month (the year target / 12). Without a year target, a fixed monthly
  target applies. Only the part of today's work hours that has passed
  counts toward the pace, and less than a work day into a month there is no
  forecast yet, just what it takes per work day.
- **Calendar**: *Meetings* lists the last 31 days, to book or skip what
  Week no longer asks about. *Recurring* links recurring meetings to a
  project, or ignores the ones that aren't work, like a lunch block: those
  are left out everywhere, calls included. Filter by all, linked, not
  linked or ignored. Declined and cancelled meetings are skipped, and so
  are meetings shown as free in your calendar, unless their series is
  linked.
- **Admin**: income targets and holiday weeks, hourly rates, customers with their projects
  (rate, billable or internal, optional budget in hours or money), settings
  and backup. Finished projects and former customers can be archived: they
  disappear from the lists but keep counting in the months they were used.
  Customers and projects stay in the order you give them, everywhere: new
  ones go at the end, and you move them with ↑ ↓ on a hovered row or by
  dragging it.

| Week with a running timer and notes | After stopping the timer | Admin |
|---|---|---|
| ![Week](screenshots/week.png) | ![Stop prompt](screenshots/stop-prompt.png) | ![Admin](screenshots/admin-edit.png) |

### Keyboard

| Key | Does |
|---|---|
| w o c a | Week, Overview, Calendar, Admin |
| ↑ ↓ or k j | Week: select a project |
| ← → or h l | Week: select a day, continuing into the previous or next week |
| + − | Week: add or remove 0:15 in the selected cell, with shift 1:00 |
| Enter | Week: make the selected project the one the bar starts |
| n | Week: add a note line to the selected cell; Enter adds, Esc returns |
| space | Week: start or stop the selected project's timer |
| Esc | close the panel |

Clicking a cell selects it, for example to read its notes; it doesn't change
the hours.

### Idle check

While a timer runs, no keyboard or mouse input for 10 minutes (configurable)
triggers a notification and a prompt to keep or discard that idle time.
Time in a calendar meeting or a call (with On Air) doesn't count as away:
only what's left is asked about, and a stretch spent listening in a
meeting asks nothing.

Income is hours × the project's current rate, so changing a rate also changes
past months.

## Calendar

The Calendar tab reads the events cache of the
[Datebook](https://github.com/jonspinks/omarchy-calendar) plugin
(`~/.cache/blacksheep.calendar/events.json`); it never talks to Google or
Microsoft itself. Without Datebook the rest of the plugin works as normal.
The cache path can be changed in Admin.

Which meetings Week asks about, and how, are settings in Admin:

| Setting | Default | Does |
|---|---|---|
| Work days | Mon–Fri | Days that count for the forecast, for Week's questions and for calls |
| Work hours | 9:00 to 18:00 | Calls only count when they start within these hours |
| Week asks about | 2 work days | How far back Week asks, today included |
| Calendar tab shows | 31 days | How far back the Meetings list in Calendar goes |
| One-off meetings | on | Also ask about meetings that don't repeat. Recurring meetings are only asked about once linked |
| Guess the project | on | A one-off books on the project whose name is in its title; otherwise on the bar's project. You can change it per meeting |
| Skip timed meetings | on | Don't ask about a meeting when the timer ran for at least half of it, so it is never booked twice |
| Calls from On Air | on | Book camera and microphone calls as meetings (see Calls) |
| Time linked calls | on | During a linked meeting, a call starts and stops the timer by itself |
| Meeting timer from | meeting start | ▶ on a meeting going on counts from its start, or from when you click |

### Calls

With the On Air plugin (`stevenvegt.on-air`),
calls become meetings too, ad-hoc ones included. On Air reports when apps
use the camera, microphone or screen share through an Omarchy hook; install
On the Clock's hook once:

    omarchy hook install on-air ~/.config/omarchy/plugins/s-curve.on-the-clock/hooks/on-the-clock.sh

Overlapping camera and microphone sessions count as one call; screen sharing
alone isn't one. Then:

- **During a linked meeting** (or up to 5 minutes before it), with no timer
  running, the call starts the timer on that meeting's project from the
  moment it began, and stops it at the moment it ended. A notification says
  what was booked, with the meeting as a note.
- **Otherwise**, when the call ends the panel asks: "You were in a meeting
  for 0:47. Which project?", preset to the project named in the meeting's
  title or the bar's project, with a note such as `Meeting: CCT meeting
  (13:02–13:49)`. Enter books it, Esc skips it.
- **During overlapping meetings** the call is never booked on a guess: no
  timer starts, and when it ends the panel asks which meeting it was, the
  one it overlapped most preset. Picking a meeting sets its project and
  note; "None of these" keeps the project you choose. If another meeting
  turns up during a call the timer runs for, the timer is dropped and the
  call asked about the same way.
- **A running timer is left alone**: it books the call's time already.

Only calls that start on a work day, within work hours (Admin → Settings,
9:00 to 18:00 by default), count: a call in the evening or the weekend is
left alone. Calls under 8 minutes book nothing. Without On Air or its hook nothing
changes; both are switches in Admin.

## Data

Everything lives in one JSON file, `~/.local/share/on-the-clock/hours.json`.
The plugin picks up changes made to it outside the panel, and won't overwrite
it if it stops being valid JSON.

### Backup

Turn on **Git history** under Admin → Backup and the data folder becomes a git
repository: a few minutes after you change something, the plugin commits
`hours.json`. Add a remote (a **private** repository, since this is your
income) and every commit is pushed as well. Pushing uses your normal git
credentials, so an SSH key or `gh auth setup-git` needs to be in place.
If the folder already has an `origin`, the plugin uses it and fills in the
remote field after the first push.

### Demo mode

Click the "Data:" line at the bottom of Admin → Settings five times (or run
`omarchy-shell ontheclock demo on`) to try everything on fictional customers
and a year of hours, including archived ones, notes and a timer that has
been running for 52 minutes during a meeting. A banner shows while it is on.
Demo data lives in `~/.cache/on-the-clock-demo`, is never saved over your own
file and is never backed up; a shell restart always starts on your own data.

## Commands

For keybindings or scripts:

    omarchy-shell ontheclock toggle          # stop, or start the last project
    omarchy-shell ontheclock start <name>    # matches part of "Customer · Project"
    omarchy-shell ontheclock stop
    omarchy-shell ontheclock status
    omarchy-shell ontheclock backup          # commit and push now
    omarchy-shell ontheclock demo [on|off]   # switch to demo data and back
    omarchy-shell shell toggle s-curve.on-the-clock '{}'   # open/close the panel

The bar can show this month's income or hours instead of the project; set
`barShows` to `income`, `hours` or `icon` in the widget's settings.

## Development

Four layers of tests:

    node --test tests/test_model.js   # calculations, notes, demo data (Model.js, Demo.js)
    bash tests/test_backup.sh         # backup.sh commits real data, refuses demo data
    tests/lint.sh                     # qmllint on all QML against Omarchy's real modules
    tests/qml.sh                      # the real Service and Week view, headless

The QML tests run the plugin's own Service.qml, WeekView.qml and AdminView.qml with
Omarchy's UI modules, and small stand-ins for Quickshell
(`tests/qml/fakes`) with an in-memory file system. They check, among other
things, that demo mode never writes the real file or starts a backup, that a
damaged file is never overwritten, and the keyboard and notes in Week. CI
runs all four on every push, in an Arch container against the shell of the
current Omarchy release (pinned in `.github/workflows/ci.yml`).

Before a release, also run the end-to-end test against your running shell:

    tests/e2e.sh

It drives the real panel in demo mode with IPC and key presses (needs
`wtype`), checks the result with `omarchy-shell ontheclock state`, and
verifies at the end that your own data and its backup did not change.

To retake the screenshots after a UI change:

    demo/screenshots.sh [output-folder]

It switches the plugin to demo mode, restarts the shell a few times to open
each tab, and crops the panel out of each capture. Your own data is never
touched. Without a folder it writes `screenshots/` and `preview.png`.

## License

MIT
