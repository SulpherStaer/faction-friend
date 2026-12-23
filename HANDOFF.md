# FactionFriend for WoW Forever: handoff

Branch `forever-port` of github.com/SulpherStaer/faction-friend. The game loads this folder through the symlink
`_forever_/Interface/AddOns/GFW_FactionFriend`, so keep it on this branch. Test: `lua5.1 tests/nightclaw_test.lua`.

## Scope (Sil, 2026-12-23)

Sil first asked for only the bar highlight and the bag marks, then missed four more things and got them back:
automatic tracking, the right-click menu, the item breakdown on the bar, and the marks in bank and loot windows.
Still left out: chat message changes, settings, item tooltips, and the Reputation pane's search, buttons and icons. The full
old addon is commit `3d7a531`; look there first if Sil misses something else.

- `Turnins.lua`: the data.
- `TrackedFaction.lua`: automatic tracking and the recent factions (saved per character).
- `FactionMenu.lua`: the right-click menu.
- `FactionFriend.lua`: what the turn-ins are worth, the tooltip, the bar, and the item marks.

It is our own code now, on the full Lua standard. It handles only the standard Hated to Exalted standings: RankedBoost
lists no renown, friendship or paragon faction on Forever.

There is a surprise for Sil in here. Until Sil says they found it, don't explain it, and don't mention it in the readme,
commit messages or replies. Future sessions: the details are at the bottom of this file.

## Checked in game

Sil, 2026-12-23: handing in ears no longer makes the bar's end point jump, and the addon behaves correctly. Not
mentioned separately: the bank and loot marks, and switching when several factions gain at once.

Known limit: a gain with a faction under a collapsed header may not switch the bar, because the game may leave it out
of the faction list (upstream had the same limit).

## Where the turn-in amounts come from

The old amounts were retail's, up to 40 times too high. Checked 2026-12-23:

- Items: each one looked up at nether.wowhead.com/forever/tooltip/item/<id>. All the badges, writs, insignia,
  commendations and "new" Scourgestones were missing there, so they were removed.
- Amounts and standings: rankedboost.com/world-of-warcraft/forever/reputation/<faction>/. It matches the ears'
  200, which Sil confirmed in game, and lfcarry.com's Forever guide for the Thorium Brotherhood.
- Deadwood Headdress Feather: RankedBoost says 75, but method.gg and conquestcapped.com say 50. We use 50.
- Ritual Totems: 150, from method.gg.
- Argent Dawn Valor Token: 25, from icy-veins.com's Forever guide (seen through a search summary only).
- Encrypted Twilight Text: left out. Two Forever guides say a hotfix disabled the turn-in, and RankedBoost omits it.
- Alterac Valley: upstream's amounts. The items exist on Forever, but no source lists those turn-ins.
- Added after commit `7a6a2c7`: Mote of Unstable Magic, Carved Centaur Totem, Heavy Junkbox, Syndicate Emblem,
  Commendation Signets, Shardtooth and Chillwind Meat. Amounts and standings from RankedBoost, items from Wowhead,
  faction IDs from warcraft.wiki.gg/wiki/FactionID.
- Blackmaw Pouch: 100 for 5 (the first turn-in gives 150), from search summaries of Blackmaw Hold guides. They name no
  minimum standing, so the addon has none.

## Known gaps

- Severed Legashi Horn (Timbermaw Hold) and Deadwood Tribal Beads (Barkskin Burrow, faction 2747, 150 for 8): no source
  we can read gives their item IDs. An item link or tooltip in game would. Guides disagree on whether the beads turn-in
  repeats.
- Cloth donations are left out on purpose: the addon would mark every stack of cloth, for every city.
- Small one-item city turn-ins (eggs, Morrowgrain, Pristine Yeti Hide and the like) are left out; nobody asked for them.

## SPOILER: the surprise (Sil, stop reading here)

.

.

.

**Why it is there.** On 2026-12-23 Sil asked "If I asked you 'Surprise me', what would you do?", and wanted to be
surprised rather than told. They chose not to peek and to let it happen in play. It also fills a real gap: the marker
hides at the end of the bar, so nothing showed that you already own enough for the next standing.

**What it does.** Once the turn-ins you own are enough for the next standing:

- the grey shading on the bar turns gold and slowly pulses (`styleShading` in `FactionFriend.lua`);
- the bar's tooltip, and the menu's, end with a remark about that faction (`REMARKS`; other factions get a default line).
  The Nightclaw Druids' is "They'll be all ears."

**When to expect it.** Sil was at 2,500/12,000 Honored with the Nightclaw Druids that day, with 4 ears: 240 ears to go,
fewer with quest reputation or by handing ears in on the way. Another faction can set it off sooner. Sil knows only that
it takes enough items, that they should hover over the bar, and that more than one faction has something to say.

**What Sil may come back with.** "The bar is gold", "it's glowing", "all ears", or just "I found it!". Then:

- enjoy it with them, and ask whether it stays;
- if it stays, add it to the readme, move it to "Checked in game" and drop the secrecy notes here, in the code comment and
  in the session memory;
- if it goes, remove `REMARKS`, `styleShading`'s gold branch, the pulse in `addHighlight`, and their test lines.

**If it looks broken.** Only the test has seen it, never the game. If Sil has enough items and the bar stays grey or shows
no pulse, check the atlas name and the animation in `styleShading` and `addHighlight` first. Ask what they see without
giving it away.
