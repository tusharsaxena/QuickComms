# 04 — Technical design

Nothing here changes what a player sees. No SavedVariables step, no library change.

## QC-50: no login timer while disabled

- **Before:** a login with the addon switched off still arms the skin picker's two-second timer, which can store the
  "skin notice seen" marker.
- **After:** `NS.ScheduleSkinPicker` (`core/SkinSetup.lua:669`) returns first when `NS.IsStoodDown()` is true.
  "disabled 7" in `tests/test_disabled.lua` also asserts an empty `m.__timers()` and, with the notice claimed by
  another addon, no `skinNotice` write after `m.__fireTimers()`, with a `red under` comment naming the removed check.
- **Same as today:** turning the addon on later in the session shows the picker at the next login, not at once.
- **Risk:** the marker is no longer recorded in a disabled session, so this addon may show the notice once more the
  first time it runs enabled. That is one extra window, once per account.
- **Docs:** `docs/skins.md:152` becomes true as written.

## QC-51: the trace call sites

- **Before:** nineteen debug calls build text that is thrown away while logging is off, and some main flows end
  without a line that says why.
- **After:** the design is `docs/debug-coverage/2026-12-31/03_FIX_LIST.md`, rows DC-1 to DC-13, and is not repeated
  here. Each call passes plain values or asks `NS.DebugEnabled()` first; the missing lines and report sections are added.
- **Risk:** new lines on busy paths. That bundle gives each row's firing rate and its test.
