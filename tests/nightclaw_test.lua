-- Run from the addon folder: lua5.1 tests/nightclaw_test.lua
-- Loads the addon in toc order against stand-ins for the Forever client, then plays it as a player would see it.
local EAR, NIGHTCLAW = 258771, 2758
local owned = {}
local factions = {
    { factionID = 1, name = "Zephras Isle", isHeader = true },
    { factionID = NIGHTCLAW, name = "Nightclaw Druids", reaction = 5, currentStanding = 5100 },
    { factionID = 576, name = "Timbermaw Hold", reaction = 4, currentStanding = 100, isInactive = true },
    { factionID = 529, name = "Argent Dawn", reaction = 4, currentStanding = 200 },
}
local watched = factions[2]
local chat = { increased = "Reputation with %s increased by %d.", decreased = "Reputation with %s decreased by %d." }

-- A frame that remembers what was last set on it; methods nobody checks do nothing.
local newFrame
function newFrame(_, _, parent)
    local frame = { parent = parent, scripts = {} }
    function frame:SetShown(isShown)
        self.shown = isShown
    end
    function frame:Show()
        self.shown = true
    end
    function frame:Hide()
        self.shown = false
    end
    function frame:SetPoint(_, _, _, offset)
        self.offset = offset
    end
    function frame:SetValue(value)
        self.value = value
    end
    function frame:SetMinMaxValues(_, maximum)
        self.maximum = maximum
    end
    function frame:SetText(text)
        self.text = text
    end
    function frame:SetTexture(texture)
        self.texture = texture
    end
    function frame:SetDesaturated(isDesaturated)
        self.tinted = isDesaturated
    end
    function frame:SetScript(name, handler)
        self.scripts[name] = handler
    end
    function frame:HookScript(name, handler)
        self.scripts[name] = handler
    end
    function frame:SetStatusBarColor(red, green, blue)
        self.color = ("%.2f %.2f %.2f"):format(red, green, blue)
    end
    function frame:GetParent()
        return self.parent
    end
    function frame.CreateTexture()
        return newFrame()
    end
    return setmetatable(frame, {
        __index = function(_, key)
            if type(key) == "string" and key:find("^%u") then
                return function() end
            end
        end,
    })
end

local frames = {}
CreateFrame = function(...)
    local frame = newFrame(...)
    frame.events = {}
    function frame:RegisterEvent(event)
        self.events[event] = true
    end
    frames[#frames + 1] = frame
    return frame
end
-- as strict as the client's: the function must exist
hooksecurefunc = function(target, name, hook)
    local original = assert(target[name], "no function to hook: " .. name)
    target[name] = function(...)
        original(...)
        hook(...)
    end
end
C_Item = {
    GetItemCount = function(itemID)
        return owned[itemID] or 0
    end,
    GetItemInfo = function(itemID)
        return "name", "[" .. itemID .. "]"
    end,
}
C_Reputation = {
    GetWatchedFactionData = function()
        return watched
    end,
    GetNumFactions = function()
        return #factions
    end,
    GetFactionDataByIndex = function(index)
        return factions[index]
    end,
    GetFactionDataByID = function(factionID)
        for _, faction in ipairs(factions) do
            if faction.factionID == factionID then
                return faction
            end
        end
    end,
    IsFactionActive = function(index)
        return not factions[index].isInactive
    end,
    SetWatchedFactionByIndex = function() end,
}
C_Reputation.SetWatchedFactionByID = function(factionID)
    watched = C_Reputation.GetFactionDataByID(factionID)
end
FACTION_STANDING_INCREASED, FACTION_STANDING_DECREASED = chat.increased, chat.decreased
FACTION_INACTIVE = "Inactive"
local runTimer
local redrawTimer
C_Timer = {
    After = function(_, callback)
        runTimer = callback
    end,
    NewTimer = function(_, callback)
        local timer = { callback = callback }
        function timer:Cancel()
            self.callback = nil
        end
        redrawTimer = timer
        return timer
    end,
}
-- lets the wait after a reputation or bag change pass
local function settle()
    if redrawTimer and redrawTimer.callback then
        redrawTimer.callback()
    end
    redrawTimer = nil
end
UnitFactionGroup = function()
    return "Alliance", "Alliance"
end
GameTooltip = newFrame()
GameTooltip_SetDefaultAnchor = function() end
local tooltipLines = {}
local function addTooltipLine(_, left, right)
    tooltipLines[#tooltipLines + 1] = type(right) == "string" and left .. " | " .. right or left
end
GameTooltip_SetTitle = function(tooltip, title)
    tooltipLines = {}
    addTooltipLine(tooltip, title)
end
GameTooltip_AddNormalLine, GameTooltip_AddColoredDoubleLine = addTooltipLine, addTooltipLine
GameTooltip_AddColoredLine = function(tooltip, text)
    addTooltipLine(tooltip, text)
end
GameTooltip_AddBlankLineToTooltip = function() end
Enum = { TooltipDataType = { Item = 0 } }
local showItemTooltip
TooltipDataProcessor = {
    AddTooltipPostCall = function(_, callback)
        showItemTooltip = callback
    end,
}
GetText = function(label)
    return label
end
UnitSex = function() end
CreateColorFromHexString = function(hex)
    local color = newFrame()
    color.hex = hex
    color.GetRGB = function()
        return tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255, tonumber(hex:sub(7, 8), 16) / 255
    end
    return color
end
GRAY_FONT_COLOR = newFrame()
GRAY_FONT_COLOR.WrapTextInColorCode = function(_, text)
    return text
end
strtrim = function(text)
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end
InCombatLockdown = function() end
MenuResponse = { CloseAll = "close" }
MAX_REPUTATION_REACTION, EXHAUSTION_TICK_OFFSET_Y = 8, 0
TEXTURE_ITEM_QUEST_BANG = "bang"
BLUE_FONT_COLOR = {
    GetRGBA = function()
        return 0, 0, 1, 1
    end,
}

local bar = newFrame()
bar.OverlayFrame = newFrame()
bar.StatusBar = newFrame()
bar.StatusBar.ApplyPendingTextures = function(self)
    self.color = "the game's own"
end
local now = 0
GetTime = function()
    return now
end
function bar.GetWidth()
    return 1000
end
function bar.Update() end
StatusTrackingBarInfo = { BarsEnum = { Reputation = 1 } }
StatusTrackingBarManager = { barContainers = { { bars = { bar } } } }

-- ContainerFrame.lua's UpdateQuestItem
ContainerFrameItemButtonMixin = {
    UpdateQuestItem = function(self, isQuestItem, questID)
        self.IconQuestTexture:SetTexture(questID and "bang" or "border")
        self.IconQuestTexture:SetShown((questID or isQuestItem) and true or false)
    end,
}

-- BankFrameTemplates.lua's Refresh and LootFrame.lua's Init, as far as the addon can tell
BankPanelItemButtonMixin = { Refresh = function() end }
-- ReputationFrame.lua
ReputationEntryMixin = { Initialize = function() end, OnEnter = function() end, OnLeave = function() end }
ReputationSubHeaderMixin = { OnEnter = function() end, OnLeave = function() end }
ReputationFrame = newFrame()
ReputationFrame.ReputationDetailFrame = newFrame()
ReputationFrame.ReputationDetailFrame.RefreshStandingBar = function() end
local extendMessage
ChatFrameUtil = {
    AddMessageEventFilter = function(_, callback)
        extendMessage = callback
    end,
}
LootFrameElementMixin = { Init = function() end }

local addon = {}
for line in io.lines("GFW_FactionFriend.toc") do
    local fileName = line:match("^([^#].*%.lua)%s*$")
    if fileName then
        assert(loadfile(fileName))("GFW_FactionFriend", addon)
    end
end
local function fire(event, ...)
    for index = 1, #frames do
        local frame = frames[index]
        if frame.events[event] then
            frame.scripts.OnEvent(frame, event, ...)
        end
    end
end

local function testBar()
    -- logging in before the game has filled the bar
    owned[EAR] = 12
    fire("PLAYER_LOGIN")
    assert(bar.StatusBar.color == "0.00 1.00 0.00", "not coloured at login")
    assert(bar.turninShading.shown == false and bar.turninMarker.shown == false)

    -- 12 ears are 2 turn-ins of 200; the shading and the marker end at the same place
    bar.value, bar.max, bar.factionID = 2100, 6000, NIGHTCLAW
    bar:Update()
    assert(bar.turninShading.shown and bar.turninShading.value == 2500 and bar.turninShading.maximum == 6000)
    assert(bar.turninMarker.shown and math.abs(bar.turninMarker.offset - 2500 / 6000 * 1000) < 0.001)
    bar.scripts.OnEnter(bar)
    assert(GameTooltip.shown)
    bar.scripts.OnLeave(bar)
    assert(not GameTooltip.shown)

    -- handing in 5 ears raises the reputation before the ears leave the bags; the end point must not move
    bar.value = 2300
    bar:Update()
    assert(bar.turninShading.value == 2500, "jumped to " .. bar.turninShading.value)
    owned[EAR] = 7
    fire("BAG_UPDATE_DELAYED")
    assert(bar.turninShading.value == 2500)
    settle()
    assert(bar.turninShading.value == 2500 and bar.turninShading.shown)

    -- the bag event alone updates the bar; 4 ears are not a turn-in
    owned[EAR] = 4
    fire("BAG_UPDATE_DELAYED")
    settle()
    assert(not bar.turninShading.shown and not bar.turninMarker.shown)

    -- past the end of the bar the shading fills it and the marker hides
    owned[EAR] = 100
    fire("BAG_UPDATE_DELAYED")
    settle()
    assert(bar.turninShading.shown and not bar.turninMarker.shown)
end
testBar()

local function testGold()
    -- the 100 ears turn the bar gold and make it shine, because that is enough for the next standing
    assert(bar.turninGold.shown and bar.turninShine.shown and bar.turninPulse.shown)
    assert(bar.turninShading.color == "0.00 0.50 0.00", "the shading is half as bright")
    -- the filled part pulses to the colour of the standing it reaches and back: 5,100 + 4,000 is Honored
    for seconds, color in pairs({ [0] = "0.00 1.00 0.00", [1.2] = "0.00 1.00 0.53", [2.4] = "0.00 1.00 0.00" }) do
        now = seconds
        bar.turninPulse.scripts.OnUpdate(bar.turninPulse)
        assert(bar.StatusBar.color == color, bar.StatusBar.color)
    end
end
testGold()

local function testBarColor()
    -- reaching Exalted: the game sets its own fill once the animation is done
    factions[2].reaction = 8
    bar.StatusBar:ApplyPendingTextures()
    assert(bar.StatusBar.color == "0.00 1.00 1.00", bar.StatusBar.color)
    factions[2].reaction = 5
    -- the animation can end after tracking stops
    watched = nil
    bar.StatusBar:ApplyPendingTextures()
    watched = factions[2]
end
testBarColor()

local function testSwitchingBar()
    -- caught halfway through the pulse
    bar.StatusBar.color = "in between"
    -- another faction shows at once
    owned = { [21377] = 5 }
    watched, bar.factionID, bar.value, bar.max = factions[3], 576, 100, 3000
    bar:Update()
    assert(bar.turninShading.value == 150)
    assert(not bar.turninGold.shown and not bar.turninShine.shown and not bar.turninPulse.shown)
    assert(bar.StatusBar.color ~= "in between", "the pulse left its colour behind")

    -- nothing to show with no faction tracked
    watched = nil
    bar:Update()
    settle()
    bar.scripts.OnEnter(bar)
    assert(not bar.turninShading.shown and not GameTooltip.shown)
end
testSwitchingBar()

local STANDINGS = { [4] = 0, [5] = 3000, [6] = 9000, [8] = 42000 }
local function expectPotential(factionID, reaction, items, expected)
    owned = items
    watched = { factionID = factionID, reaction = reaction, currentStanding = STANDINGS[reaction] }
    local potential = addon.getPotential(watched)
    assert(potential == expected, factionID .. ": expected " .. expected .. ", got " .. potential)
end
expectPotential(576, 4, { [21377] = 10, [21383] = 5 }, 150)
-- Dark Iron Residue counts at Friendly only
expectPotential(59, 4, { [18945] = 8 }, 0)
expectPotential(59, 5, { [18945] = 8 }, 50)
expectPotential(59, 6, { [18945] = 8 }, 0)
-- the three Cenarion badges only count as a set
expectPotential(609, 4, { [20800] = 3, [20801] = 2 }, 0)
expectPotential(609, 4, { [20800] = 3, [20801] = 2, [20802] = 1 }, 200)
-- totems count for either clan from Friendly on, motes until Honored, and signets only in full tens
expectPotential(92, 4, { [254432] = 10 }, 0)
expectPotential(92, 5, { [254432] = 10 }, 1500)
expectPotential(93, 5, { [254432] = 10 }, 1500)
expectPotential(2740, 5, { [274964] = 500 }, 6000)
expectPotential(2740, 6, { [274964] = 500 }, 0)
expectPotential(72, 5, { [21436] = 19 }, 75)
expectPotential(589, 4, { [12622] = 10, [12623] = 5 }, 50)
-- no more than it takes to reach the next limit: 6,000 to Honored, 39,000 to Exalted, nothing at Exalted
expectPotential(59, 5, { [18945] = 4000 }, 6000)
expectPotential(NIGHTCLAW, 5, { [EAR] = 5000 }, 39000)
expectPotential(NIGHTCLAW, 8, { [EAR] = 50 }, 0)
-- a faction without turn-ins, and the other side's
expectPotential(1, 4, { [EAR] = 50 }, 0)
expectPotential(729, 4, { [17642] = 5 }, 0)

local function testTurninData()
    -- an item listed twice for one faction would be counted twice
    for _, turninsByFaction in pairs(addon.turnins) do
        for factionID, turnins in pairs(turninsByFaction) do
            local seen = {}
            for _, turnin in ipairs(turnins) do
                for itemID in pairs(turnin.items) do
                    assert(not seen[itemID], "faction " .. factionID .. " lists item " .. itemID .. " twice")
                    seen[itemID] = true
                end
            end
        end
    end
end
testTurninData()

-- one bag button, reused for different items
local slotItem
C_Container = {
    GetContainerItemID = function()
        return slotItem
    end,
}
local button = {
    IconQuestTexture = newFrame(),
    GetSlotAndBagID = function()
        return 1, 0
    end,
}
local function expectMark(itemID, isQuestItem, questID, isShown, isTinted)
    slotItem = itemID
    ContainerFrameItemButtonMixin.UpdateQuestItem(button, isQuestItem, questID)
    local texture = button.IconQuestTexture
    assert(texture.shown == isShown and texture.tinted == isTinted, "wrong mark on item " .. tostring(itemID))
end
expectMark(EAR, false, nil, true, true)
expectMark(nil, false, nil, false, false) -- an empty slot
expectMark(EAR, true, nil, true, true)
expectMark(1, true, nil, true, false) -- a quest item keeps the game's border
expectMark(EAR, false, 99, true, false) -- a quest starter keeps the game's mark
expectMark(17642, false, nil, false, false) -- the Horde's turn-in item

local function testBankAndLoot()
    local bankButton = { IconQuestTexture = newFrame(), questItemInfo = {}, itemInfo = { itemID = EAR } }
    BankPanelItemButtonMixin.Refresh(bankButton)
    assert(bankButton.IconQuestTexture.tinted == true)
    bankButton.itemInfo = nil
    BankPanelItemButtonMixin.Refresh(bankButton)
    assert(bankButton.IconQuestTexture.tinted == false, "an empty bank slot kept the mark")

    local link = "[ear]"
    GetLootSlotInfo = function() end
    GetLootSlotLink = function()
        return link
    end
    GetItemInfoFromHyperlink = function(itemLink)
        return assert(itemLink) and EAR
    end
    local lootEntry = {
        IconQuestTexture = newFrame(),
        GetSlotIndex = function()
            return 1
        end,
    }
    LootFrameElementMixin.Init(lootEntry)
    assert(lootEntry.IconQuestTexture.tinted == true)
    link = nil -- money
    LootFrameElementMixin.Init(lootEntry)
    assert(lootEntry.IconQuestTexture.tinted == false)
end
testBankAndLoot()

local function testItemTooltip()
    local function expectTooltip(itemID, expected)
        tooltipLines = {}
        showItemTooltip(GameTooltip, { id = itemID })
        local text = table.concat(tooltipLines, "\n")
        assert(text == expected, text)
    end
    local title = "Gives reputation with:\n"
    expectTooltip(
        EAR,
        title .. "Nightclaw Druids | FACTION_STANDING_LABEL5\nBring 5 to Vayn Moongaze, Zephras Isle (+200)"
    )
    -- used, not handed in
    expectTooltip(12844, title .. "Argent Dawn | FACTION_STANDING_LABEL4\nRight-click to use it (+25)")
    -- the game may not know a faction; the giver still shows
    expectTooltip(19858, title .. "Bring 1 to Rin'wosho the Trader, Stranglethorn Vale (+50)")
    expectTooltip(1, "")
    expectTooltip(nil, "")
end
testItemTooltip()

local function testBreakdown()
    -- 12 ears, 7 of them in the bank
    C_Item.GetItemCount = function(_, includeBank)
        return includeBank and 12 or 5
    end
    addon.addFactionToTooltip(GameTooltip, factions[2])
    local expected = {
        "Nightclaw Druids",
        "Standing: | FACTION_STANDING_LABEL5 (2100/6000)",
        "400 reputation points available:",
        "400 points (2 turn-ins): | 10x [258771] (5 in bank)",
        "After turn-ins: | FACTION_STANDING_LABEL5 (2500/6000)",
    }
    local text = table.concat(tooltipLines, "\n")
    assert(text == table.concat(expected, "\n"), text)

    -- enough to reach the next standing, and a set of three items
    C_Item.GetItemCount = function()
        return 1
    end
    addon.addFactionToTooltip(GameTooltip, { factionID = 609, name = "Circle", reaction = 4, currentStanding = 2900 })
    assert(
        tooltipLines[#tooltipLines - 1] == "After turn-ins: | FACTION_STANDING_LABEL5 (200/6000)",
        tooltipLines[#tooltipLines - 1]
    )
    assert(tooltipLines[#tooltipLines] == "Someone is about to like you a lot more.", tooltipLines[#tooltipLines])
end
testBreakdown()

local function recents()
    return table.concat(GFW_FactionFriend_Recents, " ")
end

local function testTracking()
    GFW_FactionFriend_Recents = {}
    local function gain(...)
        for _, text in ipairs({ ... }) do
            fire("CHAT_MSG_COMBAT_FACTION_CHANGE", text)
        end
        if runTimer then
            runTimer()
        end
        runTimer = nil
    end

    watched = nil
    gain("Reputation with Nightclaw Druids increased by 1,200.")
    assert(watched == factions[2] and recents() == "2758")
    -- the largest gain wins, but an inactive faction never does
    gain(
        chat.increased:format("Nightclaw Druids", 5),
        chat.increased:format("Argent Dawn", 25),
        chat.increased:format("Timbermaw Hold", 50)
    )
    assert(watched == factions[4] and recents() == "2758 576 529")
    -- a loss doesn't switch; other messages, unknown factions and headers do nothing
    gain(chat.decreased:format("Nightclaw Druids", 500))
    assert(watched == factions[4] and recents() == "576 529 2758")
    gain("You feel popular.", chat.increased:format("Newfolk", 5), chat.increased:format("Zephras Isle", 5))
    assert(watched == factions[4] and recents() == "576 529 2758")

    -- picking a faction by hand counts as recent; the pane's "stop tracking" (0) doesn't
    C_Reputation.SetWatchedFactionByIndex(4)
    C_Reputation.SetWatchedFactionByIndex(0)
    assert(recents() == "576 2758 529")
    for factionID = 1001, 1010 do
        C_Reputation.SetWatchedFactionByID(factionID)
    end
    assert(recents() == "1003 1004 1005 1006 1007 1008 1009 1010")

    -- a city that gains with its group never switches the bar; a smaller gain elsewhere still does
    factions[5] = { factionID = 72, name = "Stormwind", reaction = 4, currentStanding = 0 }
    watched = factions[2]
    gain(chat.increased:format("Stormwind", 250))
    assert(watched == factions[2] and recents():find(" 72$"), recents())
    gain(chat.increased:format("Stormwind", 250), chat.increased:format("Argent Dawn", 25))
    assert(watched == factions[4])
    factions[5] = nil
end
testTracking()

local function testMessage()
    local function expectMessage(message, addition)
        local isHidden, extended, sender = extendMessage(nil, "event", message, "sender")
        assert(isHidden == false and extended == (addition and message .. addition), extended)
        assert(not addition or sender == "sender", "lost the message's other arguments")
    end
    factions[2].nextReactionThreshold = 9000 -- 3,900 to go
    expectMessage(chat.increased:format("Nightclaw Druids", 200), " (20 more times to FACTION_STANDING_LABEL6.)")
    expectMessage(chat.increased:format("Nightclaw Druids", 3900), " (1 more time to FACTION_STANDING_LABEL6.)")
    expectMessage(chat.decreased:format("Nightclaw Druids", 200))
    expectMessage(chat.increased:format("Newfolk", 200))
    expectMessage("You feel popular.")
    -- a city that gains with its group gets no note: quests raise it by amounts that never repeat
    factions[5] =
        { factionID = 72, name = "Stormwind", reaction = 4, currentStanding = 0, nextReactionThreshold = 3000 }
    expectMessage(chat.increased:format("Stormwind", 250))
    factions[5] = nil
    factions[2].reaction = 8
    expectMessage(chat.increased:format("Nightclaw Druids", 200))
    factions[2].reaction = 5
end
testMessage()

local function testReputationPane()
    C_Item.GetItemCount = function(itemID)
        return itemID == EAR and 5 or 0
    end
    local entry = newFrame()
    entry.Content = newFrame()
    local shownColor
    local paneBar = newFrame()
    paneBar.UpdateBarColor = function(_, color)
        shownColor = color.hex
    end
    entry.Content.ReputationBar = paneBar
    entry.elementData = factions[2]
    ReputationEntryMixin.Initialize(entry, factions[2])
    assert(entry.turninIcon.shown == true and shownColor == "ff00ff00")
    local sidePane = ReputationFrame.ReputationDetailFrame
    sidePane.StandingBar = paneBar
    sidePane:RefreshStandingBar({ reaction = 8 })
    assert(shownColor == "ff00ffff")
    ReputationEntryMixin.OnEnter(entry)
    assert(GameTooltip.shown and tooltipLines[1] == "Nightclaw Druids")
    ReputationEntryMixin.OnLeave(entry)
    assert(not GameTooltip.shown)
    -- rows are reused
    entry.elementData = factions[4]
    ReputationEntryMixin.Initialize(entry, factions[4])
    ReputationSubHeaderMixin.OnEnter(entry)
    assert(entry.turninIcon.shown == false and not GameTooltip.shown)

    local cleanUpButton
    for _, frame in ipairs(frames) do
        cleanUpButton = frame.parent == ReputationFrame and frame or cleanUpButton
    end
    -- the client moves an inactive faction to the end of the list
    C_Reputation.SetFactionActive = function(index)
        local faction = table.remove(factions, index)
        faction.isInactive = true
        factions[#factions + 1] = faction
    end
    local selected
    C_Reputation.GetSelectedFaction = function()
        return 4
    end
    ReputationFrame.ReselectFactionByID = function(_, factionID)
        selected = factionID
    end
    local before = factions
    factions = {
        { factionID = 1, name = "Hub", isHeader = true, reaction = 4 },
        { factionID = 2, name = "One", reaction = 8, canSetInactive = true },
        { factionID = 3, name = "Two", reaction = 8, canSetInactive = true },
        { factionID = 4, name = "Three", reaction = 7, canSetInactive = true },
        { factionID = 5, name = "Four", reaction = 8, canSetInactive = false },
        { factionID = 6, name = "Five", reaction = 8, canSetInactive = true, isInactive = true },
    }
    cleanUpButton.scripts.OnEnter(cleanUpButton)
    assert(table.concat(tooltipLines, "|") == "Clean up Exalted factions|Click to move to Inactive:|One|Two")
    cleanUpButton.scripts.OnClick(cleanUpButton)
    local names = {}
    for index, faction in ipairs(factions) do
        names[index] = faction.name
    end
    assert(table.concat(names, " ") == "Hub Three Four Five Two One" and selected == 4, table.concat(names, " "))
    assert(tooltipLines[2]:find("^Nothing to clean up"))
    factions = before
end
testReputationPane()

-- Records a menu as one line of text per entry, submenus included.
local function newMenu(entries, radios)
    local menu = newFrame()
    local function record(kind)
        return function(_, text, _, _, data)
            entries[#entries + 1] = kind .. (text and " " .. text or "")
            local entry = newMenu(entries, radios)
            function entry.AddInitializer(_, initializer)
                local row = setmetatable({}, {
                    __index = function()
                        return newFrame
                    end,
                })
                row.fontString, row.leftTexture1 = newFrame(), newFrame()
                initializer(row)
            end
            if kind == "radio" then
                radios[text] = data
            end
            return entry
        end
    end
    menu.CreateButton, menu.CreateRadio, menu.CreateTitle = record("button"), record("radio"), record("title")
    menu.CreateSpacer, menu.QueueDivider = record("spacer"), record("divider")
    return menu
end

local function openMenu()
    local entries, radios = {}, {}
    MenuUtil = {
        CreateContextMenu = function(owner, build)
            build(owner, newMenu(entries, radios))
        end,
    }
    addon.showFactionMenu(bar)
    return table.concat(entries, "\n"), radios
end

local function testMenu()
    GFW_FactionFriend_Recents = { 529, 9999 } -- the second is unknown to the game
    factions = {
        { factionID = 1, name = "Hub", isHeader = true },
        { factionID = 2, name = "One", reaction = 4, currentStanding = 0 },
        {
            factionID = 3,
            name = "Group",
            isHeader = true,
            isChild = true,
            isHeaderWithRep = true,
            reaction = 4,
            currentStanding = 0,
        },
        { factionID = 4, name = "Two", isChild = true, reaction = 4, currentStanding = 0 },
        { factionID = 529, name = "Argent Dawn", reaction = 4, currentStanding = 200 },
        { factionID = 5, name = "Closed", isHeader = true, isCollapsed = true },
        { factionID = 0, name = "Inactive", isHeader = true },
        { factionID = 6, name = "Hidden", reaction = 4, currentStanding = 0 },
    }
    local expected = {
        "title H U B",
        "radio One",
        "spacer",
        "radio Group",
        "radio Two",
        "spacer",
        "radio Argent Dawn",
        "divider",
        "title Recent factions",
        "radio Argent Dawn",
        "divider",
        "button Show Reputation Pane",
    }
    local text, radios = openMenu()
    assert(text == table.concat(expected, "\n"), text)
    assert(radios["Argent Dawn"] == 529)

    -- a long list puts each header in a submenu instead
    for index = 1, 20 do
        table.insert(factions, 2, { factionID = 100 + index, name = "Extra", reaction = 4, currentStanding = 0 })
    end
    text = openMenu()
    assert(text:find("^button Hub\nradio Extra\n"), text)
end
testMenu()
print("nightclaw_test: ok")
