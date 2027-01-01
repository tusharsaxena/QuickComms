# QuickComms: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in 32da0daa. The owner confirmed it on 2027-01-02.
- Set by:
  - 5c054fe605 SET D-4: let the player turn callout tooltips off
  - 86ae38e87c SET D-3: let the player pick the send sound and its channel
  - 44c81e2583 SET D-2: let the player set when a buff is worth a thank
  - 5c879c0a24 SET D-1: give the thank toast a duration, a scale, a sound and a way back
  - 099fd641a0 RV-QC: re-vendor LibKa0s v1.148.0 and add Tool window scale

The whole proposal is in the ready record: `git show 32da0daa^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Added settings for the auto-thank toast: how long it stays, its scale and a sound, plus a button that moves it back to where it started
- Added a minimum buff duration for auto-thank, and a setting for how long it waits before the same player and buff can show a toast again
- You can now pick the sound a sent callout plays and the volume slider it follows, and hear it when you click in test mode or Preview as
- Added a switch that hides the callout tooltips, and Tool window scale, which resizes the debug, copy, performance, icon and skin picker windows
- On WoW Forever, added Hyjal Summit and The Barrow Deeps to the raids in Preview as and in a group's When settings
