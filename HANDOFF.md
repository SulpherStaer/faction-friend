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

## Known gaps

Forever turn-ins the addon never had, all listed by RankedBoost or method.gg. Each needs its item ID confirmed first:
Severed Legashi Horn and Blackmaw Pouch (Timbermaw Hold), Deadwood Tribal Beads (Barkskin Burrow), Mote of Unstable
Magic (Kirin Tor, Earthen Ring), Carved Centaur Totem (Gelkis, Magram), Heavy Junkbox and Syndicate Emblem (Ravenholdt),
Commendation Signets and Runecloth (the capital cities), Shardtooth and Chillwind Meat (Wintersaber Trainers).
