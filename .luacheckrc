std = "lua51"

max_cyclomatic_complexity = 10

-- Saved per character by the game.
globals = { "GFW_FactionFriend_Recents" }

-- The WoW Forever (Interface 16001) API the addon reads. Each name was confirmed in
-- Blizzard's UI source (Gethe/wow-ui-source, branch forever); confirm a new name the
-- same way before adding it here. The FACTION_* texts are not in that source; the client
-- supplies them, and upstream's addon already used them.
read_globals = {
    "BLUE_FONT_COLOR",
    "BankPanelItemButtonMixin",
    "C_Container",
    "C_Item",
    "C_Reputation",
    "C_Timer",
    "ChatFrameUtil",
    "ContainerFrameItemButtonMixin",
    "CreateColor",
    "CreateColorFromHexString",
    "CreateFrame",
    "EXHAUSTION_TICK_OFFSET_Y",
    "Enum",
    "FACTION_INACTIVE",
    "FACTION_STANDING_DECREASED",
    "FACTION_STANDING_INCREASED",
    "GRAY_FONT_COLOR",
    "GameTooltip",
    "GameTooltip_AddBlankLineToTooltip",
    "GameTooltip_AddColoredDoubleLine",
    "GameTooltip_AddColoredLine",
    "GameTooltip_AddNormalLine",
    "GameTooltip_SetDefaultAnchor",
    "GameTooltip_SetTitle",
    "GetItemInfoFromHyperlink",
    "GetLootSlotInfo",
    "GetLootSlotLink",
    "GetText",
    "GetTime",
    "HIGHLIGHT_FONT_COLOR",
    "InCombatLockdown",
    "LootFrameElementMixin",
    "MAX_REPUTATION_REACTION",
    "MenuResponse",
    "MenuUtil",
    "ReputationEntryMixin",
    "ReputationFrame",
    "ReputationSubHeaderMixin",
    "StatusTrackingBarInfo",
    "StatusTrackingBarManager",
    "TEXTURE_ITEM_QUEST_BANG",
    "ToggleCharacter",
    "TooltipDataProcessor",
    "UnitFactionGroup",
    "UnitSex",
    "hooksecurefunc",
    "strtrim",
}

-- The test stands in for the client, so it defines those same names.
files["tests/"] = { globals = read_globals }
