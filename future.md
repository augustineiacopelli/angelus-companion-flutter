# future.md

Every "it would be nice if..." lands here first. Nothing moves from this file
into the build without passing one question:

> Does this help someone keep the hours of prayer today, with the Angelus at
> the center?

If the answer is no, it waits. (The question was widened on 7 December 2026
from "does this help someone pray the Angelus today?" when the Morning
Offering and the Examen were folded into v1. See the expanded-scope doc.)

## Version 1.1 (after Easter 2027)

- Rosary, with the day's mysteries chosen by weekday and liturgical season,
  on the same Devotion engine as the Angelus.
- Divine Mercy Chaplet, with an optional three o'clock bell.
- Saints of the Day as a small daily card on the home screen.
- Bell customization beyond the three recordings (per-hour bell choice).
- Expanded notification options: snooze-free "ring again in ten minutes",
  quiet days.
- Home-screen widget showing the next hour of prayer.

## Version 1.2

- Prayer Intentions carried into each devotion.
- Novena Companion with nine-day tracking.
- Gentle prayer streaks and statistics (only if they can be done without
  turning prayer into a score).
- Localization, starting with Spanish and Latin texts of the Angelus and
  Regina Caeli.

## Parked, with the reason

- Examination of conscience with saved answers (Confiteor, AppADay #066).
  Highly sensitive data; it would raise the privacy bar for the whole app.
  The v1 Examen deliberately stores nothing.
- Daily Mass readings (Slow Word, Sermon Note Catcher). The US lectionary
  text is copyrighted and licensed.
- Anything that needs a backend or an API key (Bulletin Brief, Advent
  Calendar). The app has no server and the privacy page promises that.
- Planning and tracking tools (Rule of Life, Service Hours, Giving Tree).
  They are for organizing rather than praying and would blur what the app is.
- Keep screen awake during prayer (needs `wakelock_plus`). The toggle exists
  and persists but does nothing yet.
- Bell sound on iOS notifications. Needs the .caf/.wav files added to the
  Runner target in Xcode on a Mac.
- A Latin option for the prayer texts.
- Morning Offering with the Holy Father's monthly intention fetched live
  (needs the network; could ship as a yearly bundled list instead).
