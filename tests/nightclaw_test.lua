-- Run from the addon folder: lua5.1 tests/nightclaw_test.lua
-- Loads the addon's Lua files in toc order against stand-ins for the Forever client,
-- where retail-only items and currencies don't exist.
local EAR, NIGHTCLAW, STORMWIND = 258771, 2758, 72
local earCount = 0
local lines = {}

-- Answers any method call or field with itself.
local anything = setmetatable({}, { __call = function(self) return self end })
getmetatable(anything).__index = function() return anything end

local function addLine(_, left, right)
    lines[#lines + 1] = type(right) == "string" and left .. " | " .. right or left
end

local factions = {
    [NIGHTCLAW] = { factionID = NIGHTCLAW, name = "Nightclaw Druids", reaction = 5, currentStanding = 5100,
        currentReactionThreshold = 3000, nextReactionThreshold = 9000 },
    [STORMWIND] = { factionID = STORMWIND, name = "Stormwind", reaction = 4, currentStanding = 100,
        currentReactionThreshold = 0, nextReactionThreshold = 3000 },
}

local stubs = {
    C_AddOns = { GetAddOnMetadata = function() return "test" end },
    C_Item = {
        GetItemCount = function(itemID) return itemID == EAR and earCount or 0 end,
        GetItemInfo = function(itemID) if itemID == EAR then return "Ear", "[Ear]" end end,
    },
    C_CurrencyInfo = { GetCurrencyInfo = function() end, GetCurrencyLink = function() end },
    C_GossipInfo = { GetFriendshipReputation = function() return { friendshipFactionID = 0 } end },
    C_Reputation = {
        GetFactionDataByID = function(factionID) return factions[factionID] end,
        IsMajorFaction = function() return false end,
        IsAccountWideReputation = function() return false end,
        IsFactionParagonForCurrentPlayer = function() return false end,
    },
    CreateFrame = function() return anything end,
    CreateFromMixins = function(mixin)
        local copy = {}
        for key, value in pairs(mixin) do copy[key] = value end
        return copy
    end,
    wipe = function(list) for key in pairs(list) do list[key] = nil end end,
    -- as strict as the client's: the function must exist
    hooksecurefunc = function(target, name, hook)
        if type(target) == "string" then target, name, hook = _G, target, name end
        local original = assert(target[name], "no function to hook: " .. name)
        target[name] = function(...) original(...) hook(...) end
    end,
    ReputationParagonFrame_SetupParagonTooltip = function() end,
    -- the methods of Forever's Camelot/ReputationFrame.lua that the addon hooks
    ReputationEntryMixin = { Initialize = function() end, OnEnter = function() end, OnLeave = function() end,
        ShowFriendshipReputationTooltip = function() end },
    ReputationSubHeaderMixin = { OnEnter = function() end, OnLeave = function() end },
    ContainerFrameItemButtonMixin = { UpdateQuestItem = function() end },
    BankPanelItemButtonMixin = { Refresh = function() end },
    LootFrameElementMixin = { Init = function() end },
    GameTooltip_Hide = function() end,
    GameTooltip_SetDefaultAnchor = function() end,
    GameTooltip_AddBlankLineToTooltip = function() end,
    GameTooltip_SetTitle = addLine,
    GameTooltip_AddNormalLine = addLine,
    GameTooltip_AddColoredLine = addLine,
    GameTooltip_AddColoredDoubleLine = addLine,
    GetText = function(label) return label end,
    GetLocale = function() return "enUS" end,
    UnitSex = function() return 2 end,
    UnitFactionGroup = function() return "Alliance" end,
    MAX_REPUTATION_REACTION = 8,
    FACTION_BAR_COLORS = {},
    GRAY_FONT_COLOR = { WrapTextInColorCode = function(_, text) return text end },
    GRAY_FONT_COLOR_CODE = "", FONT_COLOR_CODE_CLOSE = "",
    min = math.min, max = math.max, floor = math.floor, ceil = math.ceil, mod = math.fmod,
    tinsert = table.insert, tremove = table.remove, sort = table.sort,
    strmatch = string.match, format = string.format,
}
for _, name in ipairs({ "GameTooltip", "EventRegistry", "TooltipDataProcessor", "Enum", "StatusTrackingBarManager" }) do
    stubs[name] = anything
end
for name, value in pairs(stubs) do _G[name] = value end

local addon = {}
for line in io.lines("GFW_FactionFriend.toc") do
    local fileName = line:match("^([^#].*%.lua)%s*$")
    if fileName then assert(loadfile(fileName))("GFW_FactionFriend", addon) end
end
addon.Settings = {}

local function expectPotential(count, expected)
    earCount = count
    local potential = addon:FactionPotential(NIGHTCLAW, false)
    assert(potential == expected, count .. " ears: expected " .. expected .. ", got " .. potential)
end
expectPotential(0, 0)
expectPotential(4, 0)
expectPotential(5, 200)
expectPotential(12, 400)

-- the pane's hover tooltip: 12 ears at Friendly 2100/6000
lines = {}
ReputationEntryMixin.OnEnter({ factionID = NIGHTCLAW, elementData = factions[NIGHTCLAW] })
local text = table.concat(lines, "\n")
for _, expected in ipairs({ "400 reputation points available:", "400 points (2 turnins): | 10x [Ear]",
    "After turnins: | FACTION_STANDING_LABEL5 (2500/6000)" }) do
    assert(text:find(expected, 1, true), "missing '" .. expected .. "' in:\n" .. text)
end

-- the ear's own tooltip names the faction; an item for a faction the client lacks adds nothing
lines = {}
addon:TooltipAddItemInfo(anything, EAR)
assert(lines[2] and lines[2]:find("Nightclaw Druids", 1, true), "ear tooltip lacks the faction")
lines = {}
factions[529] = nil
addon:SetupReverseCache()
for itemID in pairs(GFW_FactionFriend_DB.TurninsByItem) do
    if itemID ~= EAR then addon:TooltipAddItemInfo(anything, itemID) end
end

-- the bar's marker: hidden without turnins, at the edges, and before the bar has values
local function markerPosition(value, max, potential)
    local shown, position
    local tick = {
        SetShown = function(_, isShown) shown = isShown end,
        SetPoint = function(_, _, _, _, x) position = x end,
    }
    local barFrame = { value = value, max = max, GetWidth = function() return 1000 end }
    addon.UpdatePotentialTick({ potentialTick = tick, GetParent = function() return barFrame end }, potential)
    return shown and position or nil
end
assert(markerPosition(2000, 8000, 400) == 300)
assert(markerPosition(2000, 8000, 0) == nil)
assert(markerPosition(2000, 8000, 6000) == nil)
assert(markerPosition(nil, nil, 400) == nil)

-- Stormwind's turnins use retail-only badges and currencies
assert(addon:FactionPotential(STORMWIND, true) == 0)
print("nightclaw_test: ok")
