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

## Open findings (ponytail audit, 2026-12-23, on commit `0400d54`)

None fixed yet. 1, 2, 3, 5 and 7 were reproduced outside the game with stand-ins; 4 and 6 come from reading.

Must fix:

1. **Search box errors** (`ReputationPane.lua:230-238`, `:275`). Typing `nig(` or `nightclaw%` errors because the text is
   used as a Lua pattern; Down/Tab before any results does arithmetic on a nil `selectedIndex`. Fix: plain
   `strfind(name, text, 1, true)`, and return early from `OnKeyDown` without a `selectedIndex`.
2. **Standing change with an unknown faction errors** (`MessageFilter.lua:347-400`). `factionID` stays nil and goes into
   `GetFactionDataByID`. Fix: `return false` when there is no `factionID`.

Should fix:

3. **First message from a new faction shows once per chat window, in every window** (`MessageFilter.lua:172-198`). Each
   window queues a copy and each copy is sent to all windows. Fix: send each copy to its own `messageInfo.frame`.
4. **The quest border fix has no test** (`FactionFriend.lua:658-673`). Add a check to `tests/nightclaw_test.lua`, and drop
   its `factions[529] = nil` line, which does nothing.
5. **The blue tint stays on a reused slot** (`FactionFriend.lua:675-703`) when a quest-starting item replaces a turn-in
   item: the `questID` early return skips the reset. Bank too. Fix: reset the colour before returning.
6. **Code that never runs on Forever**: `DB/02` to `DB/11` (3,618 lines, not in the toc), the `FFF_*` debug helpers in
   `PotentialGains.lua`, the guild message queue in `MessageFilter.lua`. Deleting them may cause upstream merge conflicts.

Nice to have:

7. **Word order is forgotten after the first message** (`MessageFilter.lua:34`), so some non-English clients can mix up
   names and amounts. `T.FormatMatchInfo[...] = pattern, reorders` stores only the first value.

Lua standard: syntax, naming and comments pass; luacheck gives 49 warnings, all upstream code; 10 upstream functions
exceed complexity 10 (exempt). There is no `.luacheckrc`, so the hook only checks syntax here.

Not checked: Classic turn-in values against Forever.
