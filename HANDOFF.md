# FactionFriend for WoW Forever: handoff

Branch `forever-port` of github.com/SulpherStaer/faction-friend. The game loads this folder through the symlink
`_forever_/Interface/AddOns/GFW_FactionFriend`, so keep it on this branch. Test: `lua5.1 tests/nightclaw_test.lua`.

## Scope (Sil, 2026-12-23)

Sil first asked for only the bar highlight and the bag marks, then missed four more things and got them back:
automatic tracking, the right-click menu, the item breakdown on the bar, and the marks in bank and loot windows.
Later Sil missed the item tooltips too; they are back, with the giver and place added (upstream showed only faction and
standing), and so are the "more times" chat note, and the Reputation pane's icon, breakdown and clean-up button. Sil
doesn't miss the settings and translations. Also left out: faction links in chat, automatic clean-up, and the pane's
search and expand/collapse buttons. The full old addon is commit `3d7a531`; look there first if Sil misses something else.

- `Turnins.lua`: the data.
- `TrackedFaction.lua`: automatic tracking, the recent factions (saved per character) and the "more times" chat note.
  The client updates the standing before it prints the message, so the note counts from the new standing.
  The home cities and the Steamwheedle towns (`GROUP_FACTIONS`) neither switch the bar nor get the note (Sil,
  2026-12-28): most quests raise all four of a group at once, by amounts that never repeat. Sil saw it work in
  game the same day (14.6.0). They still enter the recent factions. IDs confirmed on Forever: Booty Bay's 21 (Sil
  printed it), and the Alliance cities and other three towns (in Sil's saved recents). The Horde's and the three
  group IDs are the standard ones, unchecked. Powderfuse (2827, Forever's own Steamwheedle town) joined in 14.6.1; its
  ID is from the installed QuestCompletist's `Forever/qcQuest.lua` and Sil's saved recents.
- `FactionMenu.lua`: the right-click menu.
- `ReputationPane.lua`: the standing colours, icon, tooltip and clean-up button in the Reputation pane.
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

Sil, 2026-12-23, version 14.3.0: the item tooltips and the Reputation pane's icon, breakdown and clean-up button look
good. The chat note was right: at 5,100/21,000 Revered it said 80 more turn-ins.

Sil, 2026-12-25, version 14.4.0: the standing colours are correct, in the pane and on the main bar. They come from the
wiki page Sil found, which took them from the Armory. The main bar takes the colour out of one of the game's own fills and
tints it (`colorBar`). `FACTION_BAR_COLORS` is left alone because the game also colours creature names with it.

Sil was right that the addon once had these colours. Upstream's version 5.2.1 (commit `2167660`) had a setting for
them, with darker shades (`FFF_FACTION_BAR_COLORS`), and dropped it in the 2025 rewrite because replacing the game's
`FACTION_BAR_COLORS` caused taint errors. Ours never touches that table.

Sil, 2026-12-25, version 14.5.0: with enough turn-ins for the next standing, the filled part pulses to the colour of the
standing they reach (`turninNextColor`), in step with the gold. Sil saw it through a temporary command, not yet with a
real pile of items: they had just reached Exalted with the Nightclaw Druids. Sil chose to keep the wiki's colours, though Revered and Exalted are close together.

Sil, 2026-12-25, version 14.5.1: the main bar must look like the game's own. The generic `UI-StatusBar` had a dark right
end that grew with the bar, plain white with a gradient looked nothing like it, and the game's fill greyed and tinted was
dull. Sil compared the options in game and chose the game's fill with the same picture added on top at half strength
(`turninGlow`). The pulse now changes the bar's own colour (`updatePulse`) instead of laying a second texture over it.

Sil, 2026-12-25, version 14.5.2: the gold has the bar's own texture too, as if the rest of the bar had filled up with gold
(`createBarLayer`). Seen with the pulse through a temporary command: "YES! PERFECT".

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

- Givers and places: RankedBoost, checked against the Spoken Quests addon's `Data/Compendium.lua` (quest enders). Ekkal
  comes from Blackmaw Hold guides only, and the dungeon Lokhtos stands in from Classic.
- The Compendium files both Ravenholdt turn-ins as rogue quests. The bar still counts them for everyone.

## Known gaps

- Severed Legashi Horn (Timbermaw Hold) and Deadwood Tribal Beads (Barkskin Burrow, faction 2747, 150 for 8): no source
  we can read gives their item IDs. An item link or tooltip in game would. Guides disagree on whether the beads turn-in
  repeats.
- Cloth donations are left out on purpose: the addon would mark every stack of cloth, for every city.
- Small one-item city turn-ins (eggs, Morrowgrain, Pristine Yeti Hide and the like) are left out; nobody asked for them.
