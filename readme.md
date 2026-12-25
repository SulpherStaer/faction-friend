# Fizzwidget FactionFriend, for WoW Forever

By Gazmik Fizzwidget (http://github.com/fizzwidget/factionfriend). This version keeps these parts of the original:

- **Reputation bar.** Darker shading and a marker show where the bar would be if you handed in every turn-in item you
  own, including those in the bank. Hover over the bar to see which items, and the standing you would reach. Once you
  have enough for the next standing, the empty part pulses gold, the filled part pulses to the colour of the standing
  you would reach, and the tooltip has something to say about it.
- **Item marks.** Items you can hand in for reputation get a blue exclamation mark in bags, bank and loot windows.
- **Item tooltips.** They say which factions want the item, your standing with them, who to bring it to and where, and
  how much one turn-in gives.
- **Chat.** Reputation messages end with how many more such gains reach the next standing: "(105 more times to Exalted.)"
- **Reputation pane.** An icon marks the factions you have turn-ins for; hover over one for the same breakdown as on the
  bar. The button at the top right moves Exalted factions to Inactive. It leaves out those under a collapsed header.
- **Standing colours.** Each standing has its own colour on the reputation bar, in the Reputation pane, and in the addon's
  tooltips and menu. The game shows everything from Friendly to Exalted in the same green.
- **Automatic tracking.** The bar switches to the faction you gain reputation with; if several gain at once, to the
  one that gained most. Factions you moved to Inactive never switch the bar.
- **Right-click menu.** Right-click the bar to pick a faction from the recent ones or the Reputation pane's list. An
  icon marks factions you have turn-ins for. Collapse headers in the pane to shorten the menu.

It covers repeatable item turn-ins for the Nightclaw Druids, Timbermaw Hold, Argent Dawn, Thorium Brotherhood,
Cenarion Circle, Brood of Nozdormu, Zandalar Tribe, Gelkis and Magram centaur, Ravenholdt, Kirin Tor, Earthen Ring,
Wintersaber Trainers, the Alterac Valley factions, and the capital cities (Commendation Signets, not cloth). To add one,
edit `Turnins.lua`.

The amount is an estimate: the addon can't tell whether you have unlocked a turn-in yet.

## Version history

### v. 14.5.2

- The gold has the same texture as the rest of the bar

### v. 14.5.1

- The coloured bar has the game's own texture again

### v. 14.5.0

- With enough turn-ins for the next standing, the filled part of the bar now pulses to that standing's colour

### v. 14.4.0

- Each standing has its own colour on the reputation bar, in the Reputation pane, the tooltips and the menu

### v. 14.3.0

- Item tooltips show the faction and your standing again, and now also who takes the item, where, and for how much
- Back again: the "more times" note in reputation messages, and in the Reputation pane the turn-in icon, its breakdown
  and the clean-up button

### v. 14.2.1

- The gold is now really gold instead of brownish yellow

### v. 14.2.0

- The shading pulses gold once your turn-ins are enough for the next standing, and the tooltip adds a remark

### v. 14.1.0

- Added turn-ins for the Kirin Tor, Earthen Ring, Gelkis, Magram, Ravenholdt, Wintersaber Trainers and capital cities,
  and Blackmaw Pouches for Timbermaw Hold

### v. 14.0.0 - WoW Forever

- Rewritten much smaller. Gone: changes to chat messages, the settings page, item tooltips, and the additions to the
  Reputation pane (search, buttons, icons, tooltips)
- Turn-in amounts are now Forever's instead of retail's (5 Deadwood Headdress Feathers give 50, not 2,000)
- Argent Dawn counts the original Scourgestones instead of retail's
- Removed items that Forever doesn't have, and Encrypted Twilight Texts, whose turn-in Forever disabled
- Fixed the shading ending short of the marker right after a turn-in

### v. 13.0.0 and earlier

See the git history.
