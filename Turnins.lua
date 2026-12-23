-- Repeatable turn-ins that exist on WoW Forever, by the faction they raise.
--   reputation       what one turn-in gives
--   items            item ID = how many one turn-in takes
--   minimumReaction, maximumReaction   standings it works at (4 Neutral, 5 Friendly, 6 Honored, 7 Revered)
-- An item may appear only once per faction, because each entry counts the whole stack.
-- Sources for the amounts are in HANDOFF.md.
local _, addon = ...

addon.turnins = {
    Neutral = {
        -- Nightclaw Druids
        [2758] = {
            -- quest 93459: its text asks for 10 ears, but its objective is 5
            { reputation = 200, items = { [258771] = 5 } }, -- Al'Aketh Cultist's Ear
        },
        -- Timbermaw Hold
        [576] = {
            { reputation = 50, items = { [21377] = 5 } }, -- Deadwood Headdress Feather
            { reputation = 50, items = { [21383] = 5 } }, -- Winterfall Spirit Beads
            { reputation = 100, items = { [273050] = 5 } }, -- Blackmaw Pouch
            { reputation = 150, minimumReaction = 4, items = { [20741] = 1 } }, -- Deadwood Ritual Totem
            { reputation = 150, minimumReaction = 4, items = { [20742] = 1 } }, -- Winterfall Ritual Totem
        },
        -- Argent Dawn; a scourgestone turn-in gives 25, plus a Valor Token worth another 25
        [529] = {
            { reputation = 25, items = { [12844] = 1 } }, -- Argent Dawn Valor Token
            { reputation = 50, items = { [12840] = 20 } }, -- Minion's Scourgestone
            { reputation = 50, items = { [12841] = 10 } }, -- Invader's Scourgestone
            { reputation = 50, items = { [12843] = 1 } }, -- Corruptor's Scourgestone
        },
        -- Thorium Brotherhood
        [59] = {
            { reputation = 25, minimumReaction = 5, maximumReaction = 5, items = { [18945] = 4 } }, -- Dark Iron Residue
            { reputation = 50, items = { [11370] = 10 } }, -- Dark Iron Ore
            { reputation = 150, items = { [17012] = 2 } }, -- Core Leather
            { reputation = 200, items = { [17010] = 1 } }, -- Fiery Core
            { reputation = 200, items = { [17011] = 1 } }, -- Lava Core
            { reputation = 200, items = { [11382] = 1 } }, -- Blood of the Mountain
        },
        -- Cenarion Circle
        [609] = {
            { reputation = 50, items = { [20513] = 3 } }, -- Abyssal Crest
            { reputation = 100, minimumReaction = 6, items = { [20514] = 3 } }, -- Abyssal Signet
            { reputation = 150, minimumReaction = 7, items = { [20515] = 3 } }, -- Abyssal Scepter
            { reputation = 100, items = { [21229] = 1 } }, -- Qiraji Lord's Insignia
            -- one each of the Cenarion Logistics, Tactical and Combat Badges
            { reputation = 200, items = { [20800] = 1, [20801] = 1, [20802] = 1 } },
        },
        -- Brood of Nozdormu
        [910] = {
            { reputation = 500, items = { [21229] = 1 } }, -- Qiraji Lord's Insignia
            { reputation = 1000, items = { [21230] = 1 } }, -- Ancient Qiraji Artifact
            { reputation = 500, maximumReaction = 3, items = { [20384] = 200 } }, -- Silithid Carapace Fragment
        },
        -- Zandalar Tribe
        [270] = {
            { reputation = 50, minimumReaction = 7, items = { [19858] = 1 } }, -- Zandalar Honor Token
        },
        -- Gelkis Clan Centaur; each turn-in costs reputation with the Magram
        [92] = {
            { reputation = 750, minimumReaction = 5, items = { [254432] = 5 } }, -- Carved Centaur Totem
        },
        -- Magram Clan Centaur; each turn-in costs reputation with the Gelkis
        [93] = {
            { reputation = 750, minimumReaction = 5, items = { [254432] = 5 } }, -- Carved Centaur Totem
        },
        -- Ravenholdt
        [349] = {
            { reputation = 50, minimumReaction = 4, items = { [16885] = 5 } }, -- Heavy Junkbox
            { reputation = 100, minimumReaction = 4, maximumReaction = 4, items = { [17124] = 1 } }, -- Syndicate Emblem
        },
    },
    -- Commendation Signets: single ones also give 5 each; we count only full tens, which give 75.
    -- The Alterac Valley amounts are upstream's; no Forever source lists these turn-ins.
    Alliance = {
        -- Kirin Tor
        [2740] = {
            { reputation = 150, maximumReaction = 5, items = { [274964] = 5 } }, -- Mote of Unstable Magic
        },
        -- Wintersaber Trainers
        [589] = {
            -- Shardtooth Meat and Chillwind Meat
            { reputation = 50, minimumReaction = 4, items = { [12622] = 5, [12623] = 5 } },
        },
        -- Stormwind
        [72] = {
            { reputation = 75, items = { [21436] = 10 } }, -- Alliance Commendation Signet
        },
        -- Darnassus
        [69] = {
            { reputation = 75, items = { [21436] = 10 } }, -- Alliance Commendation Signet
        },
        -- Gnomeregan Exiles
        [54] = {
            { reputation = 75, items = { [21436] = 10 } }, -- Alliance Commendation Signet
        },
        -- Ironforge
        [47] = {
            { reputation = 75, items = { [21436] = 10 } }, -- Alliance Commendation Signet
            { reputation = 10, items = { [17643] = 1 } }, -- Frostwolf Hide
            { reputation = 10, items = { [17423] = 1 } }, -- Storm Crystal
            { reputation = 10, items = { [17422] = 20 } }, -- Armor Scraps
            { reputation = 10, items = { [17502] = 1 } }, -- Frostwolf Soldier's Medal
            { reputation = 10, items = { [17503] = 1 } }, -- Frostwolf Lieutenant's Medal
            { reputation = 10, items = { [17504] = 1 } }, -- Frostwolf Commander's Medal
        },
        -- Stormpike Guard
        [730] = {
            { reputation = 1, items = { [17643] = 1 } }, -- Frostwolf Hide
            { reputation = 1, items = { [17423] = 1 } }, -- Storm Crystal
            { reputation = 1, items = { [17422] = 20 } }, -- Armor Scraps
            { reputation = 1, items = { [17502] = 1 } }, -- Frostwolf Soldier's Medal
            { reputation = 2, items = { [17503] = 1 } }, -- Frostwolf Lieutenant's Medal
            { reputation = 3, items = { [17504] = 1 } }, -- Frostwolf Commander's Medal
        },
    },
    Horde = {
        -- Earthen Ring
        [2787] = {
            { reputation = 150, maximumReaction = 5, items = { [274964] = 5 } }, -- Mote of Unstable Magic
        },
        -- Darkspear Trolls
        [530] = {
            { reputation = 75, items = { [21438] = 10 } }, -- Horde Commendation Signet
        },
        -- Thunder Bluff
        [81] = {
            { reputation = 75, items = { [21438] = 10 } }, -- Horde Commendation Signet
        },
        -- Undercity
        [68] = {
            { reputation = 75, items = { [21438] = 10 } }, -- Horde Commendation Signet
        },
        -- Orgrimmar
        [76] = {
            { reputation = 75, items = { [21438] = 10 } }, -- Horde Commendation Signet
            { reputation = 10, items = { [17642] = 1 } }, -- Alterac Ram Hide
            { reputation = 10, items = { [17306] = 1 } }, -- Stormpike Soldier's Blood
            { reputation = 10, items = { [17422] = 20 } }, -- Armor Scraps
            { reputation = 10, items = { [17326] = 1 } }, -- Stormpike Soldier's Flesh
            { reputation = 10, items = { [17327] = 1 } }, -- Stormpike Lieutenant's Flesh
            { reputation = 10, items = { [17328] = 1 } }, -- Stormpike Commander's Flesh
        },
        -- Frostwolf Clan
        [729] = {
            { reputation = 1, items = { [17642] = 1 } }, -- Alterac Ram Hide
            { reputation = 1, items = { [17306] = 1 } }, -- Stormpike Soldier's Blood
            { reputation = 1, items = { [17422] = 20 } }, -- Armor Scraps
            { reputation = 1, items = { [17326] = 1 } }, -- Stormpike Soldier's Flesh
            { reputation = 2, items = { [17327] = 1 } }, -- Stormpike Lieutenant's Flesh
            { reputation = 3, items = { [17328] = 1 } }, -- Stormpike Commander's Flesh
        },
    },
}
