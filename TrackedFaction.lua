-- Tracks the faction you gain reputation with, and remembers recent factions for the menu.
local _, addon = ...

local MAX_RECENTS = 8
local MAX_FACTIONS = 600 -- far above the real number; only stops a runaway loop

-- saved per character, oldest first; the game replaces this table once it has loaded the saved one
GFW_FactionFriend_Recents = {}

local function addToRecents(factionID)
    local recents = GFW_FactionFriend_Recents
    for index, recentID in ipairs(recents) do
        if recentID == factionID then
            table.remove(recents, index)
            break
        end
    end
    recents[#recents + 1] = factionID
    if #recents > MAX_RECENTS then
        table.remove(recents, 1)
    end
end

hooksecurefunc(C_Reputation, "SetWatchedFactionByID", function(factionID)
    if factionID ~= 0 then
        addToRecents(factionID)
    end
end)
hooksecurefunc(C_Reputation, "SetWatchedFactionByIndex", function(index)
    -- the Reputation pane passes 0 to stop tracking
    local faction = index > 0 and C_Reputation.GetFactionDataByIndex(index)
    if faction then
        addToRecents(faction.factionID)
    end
end)

function addon.isTracked(factionID)
    local faction = C_Reputation.GetWatchedFactionData()
    return faction ~= nil and faction.factionID == factionID
end

local function findFaction(name)
    for index = 1, MAX_FACTIONS do
        local faction = C_Reputation.GetFactionDataByIndex(index)
        if not faction then
            return nil
        end
        -- a header without reputation can share its name with a real faction
        if faction.name == name and (faction.isHeaderWithRep or not faction.isHeader) then
            return faction, index
        end
    end
end

-- shortcut: reads English word order only; needs work for a language whose message puts the amount first
local function toPattern(message)
    local pattern = message:gsub("[%(%)%.%+%-%*%?%[%]%^%$]", "%%%0"):gsub("%%s", "(.+)"):gsub("%%d", "([%%d,]+)")
    return pattern
end
local GAIN_PATTERN = toPattern(FACTION_STANDING_INCREASED)
local LOSS_PATTERN = toPattern(FACTION_STANDING_DECREASED)

-- the faction's name and what it gained: 0 for a loss, nothing for any other message
local function parseChange(message)
    local name, gain = message:match(GAIN_PATTERN)
    if name then
        return name, tonumber((gain:gsub(",", "")))
    end
    name = message:match(LOSS_PATTERN)
    if name then
        return name, 0
    end
end

-- Most quests for one of these raise its whole group at once, by amounts that never repeat,
-- so they neither switch the bar nor get the "more times" note. Forever has four cities a side.
local GROUP_FACTIONS = {
    [469] = true, -- Alliance
    [72] = true, -- Stormwind
    [47] = true, -- Ironforge
    [69] = true, -- Darnassus
    [54] = true, -- Gnomeregan Exiles
    [67] = true, -- Horde
    [76] = true, -- Orgrimmar
    [68] = true, -- Undercity
    [81] = true, -- Thunder Bluff
    [530] = true, -- Darkspear Trolls
    [169] = true, -- Steamwheedle Cartel
    [21] = true, -- Booty Bay
    [577] = true, -- Everlook
    [369] = true, -- Gadgetzan
    [470] = true, -- Ratchet
    [2827] = true, -- Powderfuse
}

local pendingChanges = {}

-- One kill or quest can raise several factions; track the active one that gained the most.
local function handlePendingChanges()
    local changes = pendingChanges
    pendingChanges = {}
    local bestAmount, bestFactionID = 0, nil
    for _, change in ipairs(changes) do
        local faction, index = findFaction(change.name)
        if faction then
            addToRecents(faction.factionID)
            local canSwitch = not GROUP_FACTIONS[faction.factionID] and C_Reputation.IsFactionActive(index)
            if canSwitch and change.gain > bestAmount then
                bestAmount, bestFactionID = change.gain, faction.factionID
            end
        end
    end
    if bestFactionID and not addon.isTracked(bestFactionID) then
        C_Reputation.SetWatchedFactionByID(bestFactionID)
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("CHAT_MSG_COMBAT_FACTION_CHANGE")
eventFrame:SetScript("OnEvent", function(_, _, message)
    local name, gain = parseChange(message)
    if not name then
        return
    end
    pendingChanges[#pendingChanges + 1] = { name = name, gain = gain }
    if #pendingChanges == 1 then
        -- also gives a newly met faction time to appear in the list
        C_Timer.After(0.5, handlePendingChanges)
    end
end)

-- Extends the game's own message, so the text keeps the Reputation colour and chat window.
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_COMBAT_FACTION_CHANGE", function(_, _, message, ...)
    local name, gain = parseChange(message)
    local faction = name and gain > 0 and findFaction(name)
    if not faction or faction.reaction == MAX_REPUTATION_REACTION or GROUP_FACTIONS[faction.factionID] then
        return false
    end
    local times = math.ceil((faction.nextReactionThreshold - faction.currentStanding) / gain)
    local unit = times == 1 and "time" or "times"
    local standing = addon.getStandingLabel(faction.reaction + 1)
    return false, ("%s (%d more %s to %s.)"):format(message, times, unit, standing), ...
end)
