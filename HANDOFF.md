# FactionFriend → WoW Forever port: handoff

Branch `forever-port`, pushed to github.com/SulpherStaer/faction-friend. The game loads this folder through the
symlink `_forever_/Interface/AddOns/GFW_FactionFriend`, so keep it on this branch. Test: `lua5.1 tests/nightclaw_test.lua`.

Confirmed in game by Sil: loads without errors; More Al'Aketh Ears gives 200 reputation for 5 ears.
Sil's scope: the addon as it used to work, nothing extra (no reputation total on the ears' own tooltip).

## Reputation bar marker (2026-12-23, marker and hover glow confirmed in game)

Sil missed the line-and-V marker the rested bar has. Upstream had one (`FFF_ReputationTick`, commit `2167660`) and dropped it
in the rewrite (`7106275`). `T.UpdatePotentialTick` restores it with the experience bar's own texture,
`UI-HUD-ExperienceBar-Frame-Pip`. Hovering anywhere on the bar lights it up, as upstream's did; Sil prefers
that to the experience bar, whose marker glows only under the mouse. It reads the bar's final `value`/`max`, while the grey shading reads the animated
`GetValue()`, so right after a turn-in the shading can end short of the marker until the next bag change.

## Audit findings (ponytail audit of `0400d54`, 2026-12-23): all seven fixed the same day

Search box errors, unknown-faction standing change, repeated first message, quest border test, leftover tint, dead code
(retail turnin files, debug helpers, unreachable guild queue) and forgotten word order. Each fix but the deletions has a
check in `tests/nightclaw_test.lua`. Sil confirmed the search box, the ears' mark and the quest borders in game;
the chat message changes wait for her next reputation gain. `master` keeps the deleted `DB/02` to `DB/11`, so merging
upstream changes to them will conflict.

Our own code follows the full Lua standard in the top `CLAUDE.md`; upstream names and complexity are for later (Sil).

Not checked: Classic turn-in values against Forever.
