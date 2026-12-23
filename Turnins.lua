-- Repeatable turn-ins that exist on WoW Forever, by the faction they raise.
--   reputation       what one turn-in gives
--   items            item ID = how many one turn-in takes
--   giver            who takes them, and where; none if you use the item yourself
--   minimumReaction, maximumReaction   standings it works at (4 Neutral, 5 Friendly, 6 Honored, 7 Revered)
-- An item may appear only once per faction, because each entry counts the whole stack.
-- Sources for the amounts are in HANDOFF.md.
local _, addon = ...

addon.turnins = {
    Neutral = {
        -- Nightclaw Druids
        [2758] = {
            -- quest 93459: its text asks for 10 ears, but its objective is 5
            -- Al'Aketh Cultist's Ear
            { reputation = 200, items = { [258771] = 5 }, giver = "Vayn Moongaze, Zephras Isle" },
        },
        -- Timbermaw Hold
        [576] = {
            -- Deadwood Headdress Feather
            { reputation = 50, items = { [21377] = 5 }, giver = "Grazle or Nafien, Felwood" },
            -- Winterfall Spirit Beads
            { reputation = 50, items = { [21383] = 5 }, giver = "Salfa, Winterspring" },
            -- Blackmaw Pouch
            { reputation = 100, items = { [273050] = 5 }, giver = "Ekkal, Azshara" },
            -- Deadwood Ritual Totem
            { reputation = 150, minimumReaction = 4, items = { [20741] = 1 }, giver = "Kernda, Timbermaw Hold" },
            -- Winterfall Ritual Totem
            { reputation = 150, minimumReaction = 4, items = { [20742] = 1 }, giver = "Kernda, Timbermaw Hold" },
        },
        -- Argent Dawn; a scourgestone turn-in gives 25, plus a Valor Token worth another 25
        [529] = {
            { reputation = 25, items = { [12844] = 1 } }, -- Argent Dawn Valor Token
            -- Minion's Scourgestone
            {
                reputation = 50,
                items = { [12840] = 20 },
                giver = "an Argent Officer, Western Plaguelands, or Duke Nicholas Zverenhoff, Eastern Plaguelands",
            },
            -- Invader's Scourgestone
            {
                reputation = 50,
                items = { [12841] = 10 },
                giver = "an Argent Officer, Western Plaguelands, or Duke Nicholas Zverenhoff, Eastern Plaguelands",
            },
            -- Corruptor's Scourgestone
            {
                reputation = 50,
                items = { [12843] = 1 },
                giver = "an Argent Officer, Western Plaguelands, or Duke Nicholas Zverenhoff, Eastern Plaguelands",
            },
        },
        -- Thorium Brotherhood
        [59] = {
            -- Dark Iron Residue
            {
                reputation = 25,
                minimumReaction = 5,
                maximumReaction = 5,
                items = { [18945] = 4 },
                giver = "Master Smith Burninate, Searing Gorge",
            },
            -- Dark Iron Ore
            { reputation = 50, items = { [11370] = 10 }, giver = "Lokhtos Darkbargainer, Blackrock Depths" },
            -- Core Leather
            { reputation = 150, items = { [17012] = 2 }, giver = "Lokhtos Darkbargainer, Blackrock Depths" },
            -- Fiery Core
            { reputation = 200, items = { [17010] = 1 }, giver = "Lokhtos Darkbargainer, Blackrock Depths" },
            -- Lava Core
            { reputation = 200, items = { [17011] = 1 }, giver = "Lokhtos Darkbargainer, Blackrock Depths" },
            -- Blood of the Mountain
            { reputation = 200, items = { [11382] = 1 }, giver = "Lokhtos Darkbargainer, Blackrock Depths" },
        },
        -- Cenarion Circle
        [609] = {
            -- Abyssal Crest
            { reputation = 50, items = { [20513] = 3 }, giver = "Bor Wildmane, Silithus" },
            -- Abyssal Signet
            { reputation = 100, minimumReaction = 6, items = { [20514] = 3 }, giver = "Bor Wildmane, Silithus" },
            -- Abyssal Scepter
            { reputation = 150, minimumReaction = 7, items = { [20515] = 3 }, giver = "Bor Wildmane, Silithus" },
            -- Qiraji Lord's Insignia
            { reputation = 100, items = { [21229] = 1 }, giver = "Kandrostrasz, Temple of Ahn'Qiraj" },
            -- one each of the Cenarion Logistics, Tactical and Combat Badges
            {
                reputation = 200,
                items = { [20800] = 1, [20801] = 1, [20802] = 1 },
                giver = "Windcaller Kaldon, Silithus (one of each badge)",
            },
        },
        -- Brood of Nozdormu
        [910] = {
            -- Qiraji Lord's Insignia
            { reputation = 500, items = { [21229] = 1 }, giver = "Kandrostrasz, Temple of Ahn'Qiraj" },
            -- Ancient Qiraji Artifact
            { reputation = 1000, items = { [21230] = 1 }, giver = "Andorgos, Temple of Ahn'Qiraj" },
            -- Silithid Carapace Fragment
            {
                reputation = 500,
                maximumReaction = 3,
                items = { [20384] = 200 },
                giver = "Baristolth of the Shifting Sands, Silithus",
            },
        },
        -- Zandalar Tribe
        [270] = {
            -- Zandalar Honor Token
            {
                reputation = 50,
                minimumReaction = 7,
                items = { [19858] = 1 },
                giver = "Rin'wosho the Trader, Stranglethorn Vale",
            },
        },
        -- Gelkis Clan Centaur; each turn-in costs reputation with the Magram
        [92] = {
            -- Carved Centaur Totem
            { reputation = 750, minimumReaction = 5, items = { [254432] = 5 }, giver = "Molkar, Desolace" },
        },
        -- Magram Clan Centaur; each turn-in costs reputation with the Gelkis
        [93] = {
            -- Carved Centaur Totem
            { reputation = 750, minimumReaction = 5, items = { [254432] = 5 }, giver = "Gorhak, Desolace" },
        },
        -- Ravenholdt
        [349] = {
            -- Heavy Junkbox
            {
                reputation = 50,
                minimumReaction = 4,
                items = { [16885] = 5 },
                giver = "Fahrad, Alterac Mountains (rogues only)",
            },
            -- Syndicate Emblem
            {
                reputation = 100,
                minimumReaction = 4,
                maximumReaction = 4,
                items = { [17124] = 1 },
                giver = "a Ravenholdt Guard, Alterac Mountains (rogues only)",
            },
        },
    },
    -- Commendation Signets: single ones also give 5 each; we count only full tens, which give 75.
    -- The Alterac Valley amounts are upstream's; no Forever source lists these turn-ins.
    Alliance = {
        -- Kirin Tor
        [2740] = {
            -- Mote of Unstable Magic
            {
                reputation = 150,
                maximumReaction = 5,
                items = { [274964] = 5 },
                giver = "Archmage Celindra, Alterac Mountains",
            },
        },
        -- Wintersaber Trainers
        [589] = {
            -- Shardtooth Meat and Chillwind Meat
            {
                reputation = 50,
                minimumReaction = 4,
                items = { [12622] = 5, [12623] = 5 },
                giver = "Rivern Frostwind, Winterspring (5 of each meat)",
            },
        },
        -- Stormwind
        [72] = {
            -- Alliance Commendation Signet
            { reputation = 75, items = { [21436] = 10 }, giver = "the Stormwind Commendation Officer, Ironforge" },
        },
        -- Darnassus
        [69] = {
            -- Alliance Commendation Signet
            { reputation = 75, items = { [21436] = 10 }, giver = "the Darnassus Commendation Officer, Ironforge" },
        },
        -- Gnomeregan Exiles
        [54] = {
            -- Alliance Commendation Signet
            { reputation = 75, items = { [21436] = 10 }, giver = "the Gnomeregan Commendation Officer, Ironforge" },
        },
        -- Ironforge
        [47] = {
            -- Alliance Commendation Signet
            { reputation = 75, items = { [21436] = 10 }, giver = "the Ironforge Commendation Officer, Ironforge" },
            -- Frostwolf Hide
            { reputation = 10, items = { [17643] = 1 }, giver = "the Stormpike Ram Rider Commander, Alterac Valley" },
            -- Storm Crystal
            { reputation = 10, items = { [17423] = 1 }, giver = "Arch Druid Renferal, Alterac Valley" },
            -- Armor Scraps
            { reputation = 10, items = { [17422] = 20 }, giver = "Murgot Deepforge, Alterac Valley" },
            -- Frostwolf Soldier's Medal
            { reputation = 10, items = { [17502] = 1 }, giver = "Wing Commander Slidore, Alterac Valley" },
            -- Frostwolf Lieutenant's Medal
            { reputation = 10, items = { [17503] = 1 }, giver = "Wing Commander Vipore, Alterac Valley" },
            -- Frostwolf Commander's Medal
            { reputation = 10, items = { [17504] = 1 }, giver = "Wing Commander Ichman, Alterac Valley" },
        },
        -- Stormpike Guard
        [730] = {
            -- Frostwolf Hide
            { reputation = 1, items = { [17643] = 1 }, giver = "the Stormpike Ram Rider Commander, Alterac Valley" },
            -- Storm Crystal
            { reputation = 1, items = { [17423] = 1 }, giver = "Arch Druid Renferal, Alterac Valley" },
            -- Armor Scraps
            { reputation = 1, items = { [17422] = 20 }, giver = "Murgot Deepforge, Alterac Valley" },
            -- Frostwolf Soldier's Medal
            { reputation = 1, items = { [17502] = 1 }, giver = "Wing Commander Slidore, Alterac Valley" },
            -- Frostwolf Lieutenant's Medal
            { reputation = 2, items = { [17503] = 1 }, giver = "Wing Commander Vipore, Alterac Valley" },
            -- Frostwolf Commander's Medal
            { reputation = 3, items = { [17504] = 1 }, giver = "Wing Commander Ichman, Alterac Valley" },
        },
    },
    Horde = {
        -- Earthen Ring
        [2787] = {
            -- Mote of Unstable Magic
            { reputation = 150, maximumReaction = 5, items = { [274964] = 5 }, giver = "Nuara Tremorhoof, Mulgore" },
        },
        -- Darkspear Trolls
        [530] = {
            -- Horde Commendation Signet
            { reputation = 75, items = { [21438] = 10 }, giver = "the Darkspear Commendation Officer, Orgrimmar" },
        },
        -- Thunder Bluff
        [81] = {
            -- Horde Commendation Signet
            { reputation = 75, items = { [21438] = 10 }, giver = "the Thunder Bluff Commendation Officer, Orgrimmar" },
        },
        -- Undercity
        [68] = {
            -- Horde Commendation Signet
            { reputation = 75, items = { [21438] = 10 }, giver = "the Undercity Commendation Officer, Orgrimmar" },
        },
        -- Orgrimmar
        [76] = {
            -- Horde Commendation Signet
            { reputation = 75, items = { [21438] = 10 }, giver = "the Orgrimmar Commendation Officer, Orgrimmar" },
            -- Alterac Ram Hide
            { reputation = 10, items = { [17642] = 1 }, giver = "the Frostwolf Wolf Rider Commander, Alterac Valley" },
            -- Stormpike Soldier's Blood
            { reputation = 10, items = { [17306] = 1 }, giver = "Primalist Thurloga, Alterac Valley" },
            -- Armor Scraps
            { reputation = 10, items = { [17422] = 20 }, giver = "Smith Regzar, Alterac Valley" },
            -- Stormpike Soldier's Flesh
            { reputation = 10, items = { [17326] = 1 }, giver = "Wing Commander Guse, Alterac Valley" },
            -- Stormpike Lieutenant's Flesh
            { reputation = 10, items = { [17327] = 1 }, giver = "Wing Commander Jeztor, Alterac Valley" },
            -- Stormpike Commander's Flesh
            { reputation = 10, items = { [17328] = 1 }, giver = "Wing Commander Mulverick, Alterac Valley" },
        },
        -- Frostwolf Clan
        [729] = {
            -- Alterac Ram Hide
            { reputation = 1, items = { [17642] = 1 }, giver = "the Frostwolf Wolf Rider Commander, Alterac Valley" },
            -- Stormpike Soldier's Blood
            { reputation = 1, items = { [17306] = 1 }, giver = "Primalist Thurloga, Alterac Valley" },
            -- Armor Scraps
            { reputation = 1, items = { [17422] = 20 }, giver = "Smith Regzar, Alterac Valley" },
            -- Stormpike Soldier's Flesh
            { reputation = 1, items = { [17326] = 1 }, giver = "Wing Commander Guse, Alterac Valley" },
            -- Stormpike Lieutenant's Flesh
            { reputation = 2, items = { [17327] = 1 }, giver = "Wing Commander Jeztor, Alterac Valley" },
            -- Stormpike Commander's Flesh
            { reputation = 3, items = { [17328] = 1 }, giver = "Wing Commander Mulverick, Alterac Valley" },
        },
    },
}
