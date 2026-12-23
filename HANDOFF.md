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

Sil once asked to be surprised. The answer: when the turn-ins are enough for the next standing, the bar turns to
shining gold (`addGold`, `showGold`), and the tooltip ends with a remark about the faction (`REMARKS`). Sil found it and keeps it.
They have read only the Nightclaw Druids' remark, so let them find the others in play.

## Checked in game

Sil, 2026-12-23: handing in ears no longer makes the bar's end point jump, and the addon behaves correctly. Not
mentioned separately: the bank and loot marks, and switching when several factions gain at once. Later that day Sil saw
the gold pulse and the Nightclaw Druids' remark, but found the gold too brown. It is now its own layer in front of the
bar's dark background, and brightens instead of fading: "MUUCH more gold".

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
