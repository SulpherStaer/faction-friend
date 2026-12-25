-- What your turn-in items are worth to a faction: on the reputation bar, in its tooltip, and as marks on the items.
local _, addon = ...

local turninsByFaction = {}
local usesByItem = {} -- item ID = list of { factionID, turnin }

local function loadTurnins()
    for _, side in ipairs({ "Neutral", (UnitFactionGroup("player")) }) do
        for factionID, turnins in pairs(addon.turnins[side]) do
            turninsByFaction[factionID] = turnins
            for _, turnin in ipairs(turnins) do
                for itemID in pairs(turnin.items) do
                    usesByItem[itemID] = usesByItem[itemID] or {}
                    table.insert(usesByItem[itemID], { factionID = factionID, turnin = turnin })
                end
            end
        end
    end
end

------------------------------------------------------
-- What the turn-ins are worth
------------------------------------------------------

-- the lowest reputation of each standing, Hated to Exalted
local STANDING_FLOORS = { -42000, -6000, -3000, 0, 3000, 9000, 21000, 42000 }

local function countOwned(itemID)
    -- bags plus bank, reagent bank and warband bank; the skipped argument counts charges
    return C_Item.GetItemCount(itemID, true, false, true, true)
end

local function countTurnins(turnin, faction)
    local lowest, highest = turnin.minimumReaction or 1, turnin.maximumReaction or MAX_REPUTATION_REACTION
    if faction.reaction < lowest or faction.reaction > highest then
        return 0
    end
    -- no more than it takes to reach the standing where the turn-in stops working
    local ceiling = STANDING_FLOORS[math.min(highest + 1, MAX_REPUTATION_REACTION)]
    local turninCount = math.max(0, math.ceil((ceiling - faction.currentStanding) / turnin.reputation))
    for itemID, required in pairs(turnin.items) do
        turninCount = math.min(turninCount, math.floor(countOwned(itemID) / required))
    end
    return turninCount
end

-- Returns the total reputation and, for the breakdown, each possible turn-in with its count.
function addon.getPotential(faction)
    local potential, possible = 0, {}
    for _, turnin in ipairs(turninsByFaction[faction.factionID] or {}) do
        local turninCount = countTurnins(turnin, faction)
        if turninCount > 0 then
            potential = potential + turninCount * turnin.reputation
            possible[#possible + 1] = { turnin = turnin, count = turninCount }
        end
    end
    return potential, possible
end

------------------------------------------------------
-- Faction tooltip, for the bar and the menu
------------------------------------------------------

-- The Armory's colours, from warcraft.wiki.gg/wiki/Reputation: the game itself shows Friendly to Exalted in one green.
local STANDING_COLORS = {
    CreateColorFromHexString("ffcc2222"), -- Hated
    CreateColorFromHexString("ffff0000"), -- Hostile
    CreateColorFromHexString("ffee6622"), -- Unfriendly
    CreateColorFromHexString("ffffff00"), -- Neutral
    CreateColorFromHexString("ff00ff00"), -- Friendly
    CreateColorFromHexString("ff00ff88"), -- Honored
    CreateColorFromHexString("ff00ffcc"), -- Revered
    CreateColorFromHexString("ff00ffff"), -- Exalted
}

function addon.getStandingLabel(reaction)
    return GetText("FACTION_STANDING_LABEL" .. reaction, UnitSex("player")), STANDING_COLORS[reaction]
end

local function getReaction(standing)
    local reaction = 1
    while STANDING_FLOORS[reaction + 1] and standing >= STANDING_FLOORS[reaction + 1] do
        reaction = reaction + 1
    end
    return reaction
end

local function addStandingLine(tooltip, title, standing)
    local reaction = getReaction(standing)
    local text, color = addon.getStandingLabel(reaction)
    if reaction < MAX_REPUTATION_REACTION then
        local floor = STANDING_FLOORS[reaction]
        text = ("%s (%d/%d)"):format(text, standing - floor, STANDING_FLOORS[reaction + 1] - floor)
    end
    GameTooltip_AddColoredDoubleLine(tooltip, title, text, HIGHLIGHT_FONT_COLOR, color)
end

local function describeItem(itemID, needed)
    local _, link = C_Item.GetItemInfo(itemID)
    -- without a link the client is still loading the item; the next hover has it
    local text = ("%dx %s"):format(needed, link or "item " .. itemID)
    local missing = needed - C_Item.GetItemCount(itemID)
    if missing > 0 then
        text = text .. GRAY_FONT_COLOR:WrapTextInColorCode((" (%d in bank)"):format(missing))
    end
    return text
end

local function addTurninLines(tooltip, turnin, turninCount)
    local title = ("%d points"):format(turninCount * turnin.reputation)
    if turninCount > 1 then
        title = title .. GRAY_FONT_COLOR:WrapTextInColorCode((" (%d turn-ins)"):format(turninCount))
    end
    title = title .. ":"
    for itemID, required in pairs(turnin.items) do
        local item = describeItem(itemID, turninCount * required)
        GameTooltip_AddColoredDoubleLine(tooltip, title, item, HIGHLIGHT_FONT_COLOR, HIGHLIGHT_FONT_COLOR)
        title = " "
    end
end

-- shown once the turn-ins are enough for the next standing
local REMARKS = {
    [2758] = "They'll be all ears.", -- Nightclaw Druids
    [576] = "They'll be tickled.", -- Timbermaw Hold
    [529] = "You've earned their respect, and a bath.", -- Argent Dawn
    [59] = "Rock solid.", -- Thorium Brotherhood
    [349] = "Nobody will ask where you got these.", -- Ravenholdt
    [92] = "The Magram will take this personally.", -- Gelkis Clan Centaur
    [93] = "The Gelkis will take this personally.", -- Magram Clan Centaur
}

function addon.addFactionToTooltip(tooltip, faction)
    GameTooltip_SetTitle(tooltip, faction.name, HIGHLIGHT_FONT_COLOR)
    addStandingLine(tooltip, "Standing:", faction.currentStanding)

    local potential, possible = addon.getPotential(faction)
    if potential == 0 then
        return
    end
    GameTooltip_AddBlankLineToTooltip(tooltip)
    GameTooltip_AddNormalLine(tooltip, ("%d reputation points available:"):format(potential))
    for _, entry in ipairs(possible) do
        addTurninLines(tooltip, entry.turnin, entry.count)
    end
    local standingAfter = faction.currentStanding + potential
    addStandingLine(tooltip, "After turn-ins:", standingAfter)
    if standingAfter >= STANDING_FLOORS[faction.reaction + 1] then -- never past Exalted: nothing counts there
        GameTooltip_AddNormalLine(tooltip, REMARKS[faction.factionID] or "Someone is about to like you a lot more.")
    end
end

------------------------------------------------------
-- Item tooltip
------------------------------------------------------

local function addUseLines(tooltip, itemID, use)
    local faction = C_Reputation.GetFactionDataByID(use.factionID)
    if faction then
        local standing, color = addon.getStandingLabel(faction.reaction)
        GameTooltip_AddColoredDoubleLine(tooltip, faction.name, standing, HIGHLIGHT_FONT_COLOR, color)
    end -- without data from the game, the giver still tells where to go
    local turnin = use.turnin
    local text = "Right-click to use it"
    if turnin.giver then
        text = ("Bring %d to %s"):format(turnin.items[itemID], turnin.giver)
    end
    GameTooltip_AddColoredLine(tooltip, ("%s (+%d)"):format(text, turnin.reputation), GRAY_FONT_COLOR)
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
    local uses = data.id and usesByItem[data.id]
    if not uses then
        return
    end
    GameTooltip_AddBlankLineToTooltip(tooltip)
    GameTooltip_AddNormalLine(tooltip, "Gives reputation with:")
    for _, use in ipairs(uses) do
        addUseLines(tooltip, data.id, use)
    end
end)

------------------------------------------------------
-- Reputation bar
------------------------------------------------------

-- One of the game's own fills, which should be the lightest once its colour is taken out; the tint gives it a new one.
local BAR_ATLAS = "UI-HUD-ExperienceBar-Fill-Reputation-Faction-Yellow"
local GLOW_STRENGTH = 0.5 -- Sil compared 0, 0.5 and 1 in game

local function setBarTexture(statusBar)
    statusBar:SetStatusBarTexture(BAR_ATLAS)
    statusBar:SetStatusBarDesaturated(true)
end

-- Tinting can only darken the fill, so the same picture in the same colour is added on top to brighten it.
local function setFillColor(barFrame, red, green, blue)
    barFrame.StatusBar:SetStatusBarColor(red, green, blue)
    barFrame.turninGlow:SetVertexColor(red, green, blue, GLOW_STRENGTH)
end

local function colorBar(barFrame)
    local faction = C_Reputation.GetWatchedFactionData()
    local color = faction and STANDING_COLORS[faction.reaction]
    if color then
        setBarTexture(barFrame.StatusBar)
        barFrame.turninGlow:SetAtlas(BAR_ATLAS)
        barFrame.turninGlow:SetAllPoints(barFrame.StatusBar:GetStatusBarTexture())
        setFillColor(barFrame, color:GetRGB())
        barFrame.turninColor = color
    end
end

-- Once the turn-ins are enough for the next standing, the empty part turns to shining gold, and the
-- filled part pulses to the colour of the standing they reach.
local function showGold(barFrame, isEnough)
    barFrame.turninGold:SetShown(isEnough)
    barFrame.turninShine:SetShown(isEnough)
    barFrame.turninPulse:SetShown(isEnough)
    if not isEnough and barFrame.turninColor then
        setFillColor(barFrame, barFrame.turninColor:GetRGB()) -- the pulse may have stopped halfway
    end
end

local PULSE_SECONDS = 1.2 -- one way

local function updatePulse(pulse)
    local barFrame = pulse:GetParent()
    local progress = (1 - math.cos(GetTime() * math.pi / PULSE_SECONDS)) / 2
    barFrame.turninShine:SetAlpha(GLOW_STRENGTH + (1 - GLOW_STRENGTH) * progress)
    local red, green, blue = barFrame.turninColor:GetRGB()
    local nextRed, nextGreen, nextBlue = barFrame.turninNextColor:GetRGB()
    setFillColor(
        barFrame,
        red + (nextRed - red) * progress,
        green + (nextGreen - green) * progress,
        blue + (nextBlue - blue) * progress
    )
end

local function updateHighlight(barFrame)
    local faction = C_Reputation.GetWatchedFactionData()
    local potential = 0
    if faction and barFrame.max then -- unset until the game first fills the bar
        potential = addon.getPotential(faction)
    end

    barFrame.turninFactionID = barFrame.factionID

    local shading, marker = barFrame.turninShading, barFrame.turninMarker
    shading:SetShown(potential > 0)
    marker:Hide()
    if potential == 0 then
        showGold(barFrame, false)
        return
    end

    -- the bar's own GetValue() is still animating after a gain; value and max are where it will end
    local total = barFrame.value + potential
    barFrame.turninNextColor = STANDING_COLORS[getReaction(faction.currentStanding + potential)]
    showGold(barFrame, total >= barFrame.max)
    local red, green, blue = STANDING_COLORS[faction.reaction]:GetRGB()
    setBarTexture(shading)
    shading:SetStatusBarColor(red / 2, green / 2, blue / 2)
    shading:SetMinMaxValues(0, barFrame.max)
    shading:SetValue(total)

    -- the experience bar hides its rested marker near the edges too
    local ratio = total / barFrame.max
    if ratio >= 0.01 and ratio <= 0.99 then
        marker:SetPoint("CENTER", barFrame, "LEFT", ratio * barFrame:GetWidth(), EXHAUSTION_TICK_OFFSET_Y)
        marker:Show()
    end
end

local function forEachReputationBar(action)
    for _, container in ipairs(StatusTrackingBarManager.barContainers) do
        action(container.bars[StatusTrackingBarInfo.BarsEnum.Reputation])
    end
end

local redrawTimer

-- A turn-in raises the reputation a moment before its items leave the bags, and in between they
-- would count twice. The end point is the same before and after, so leave it until both are in.
local function queueRedraw()
    if redrawTimer then
        redrawTimer:Cancel()
    end
    redrawTimer = C_Timer.NewTimer(0.5, function()
        forEachReputationBar(updateHighlight)
    end)
end

local function onBarUpdate(barFrame)
    if barFrame.factionID ~= barFrame.turninFactionID then
        updateHighlight(barFrame) -- the old highlight belongs to another faction
    else
        queueRedraw()
    end
end

local function showBarTooltip(barFrame)
    barFrame.turninMarker:LockHighlight()
    local faction = C_Reputation.GetWatchedFactionData()
    if faction and faction.factionID ~= 0 then
        GameTooltip_SetDefaultAnchor(GameTooltip, barFrame)
        addon.addFactionToTooltip(GameTooltip, faction)
        GameTooltip:Show()
    end
end

local function hideBarTooltip(barFrame)
    barFrame.turninMarker:UnlockHighlight()
    GameTooltip:Hide()
end

-- A full bar in the fill's texture, drawn between the bar's dark background and its fill, so only the empty part shows.
local function createBarLayer(barFrame, subLevel)
    local layer = barFrame.StatusBar:CreateTexture(nil, "BACKGROUND", nil, subLevel)
    layer:SetAtlas(BAR_ATLAS)
    layer:SetDesaturated(true)
    layer:SetAllPoints()
    layer:Hide()
    return layer
end

local function addGold(barFrame)
    local gold = createBarLayer(barFrame, 2)
    gold:SetVertexColor(1, 0.82, 0.1)
    barFrame.turninGold = gold

    -- brightens the gold like the fill's glow, and more during the pulse; fading the gold itself would turn it brown
    local shine = createBarLayer(barFrame, 3)
    shine:SetVertexColor(1, 0.9, 0.4)
    shine:SetBlendMode("ADD")
    barFrame.turninShine = shine

    local pulse = CreateFrame("Frame", nil, barFrame)
    pulse:Hide()
    pulse:SetScript("OnUpdate", updatePulse) -- runs only while shown
    barFrame.turninPulse = pulse
end

local function addHighlight(barFrame)
    local shading = CreateFrame("StatusBar", nil, barFrame)
    shading:SetAllPoints()
    shading:SetFrameLevel(0) -- under the bar's own fill
    shading:EnableMouse(false)
    barFrame.turninShading = shading
    addGold(barFrame)

    -- the top layer: setting the fill's texture seems to raise the fill out of its own low layer
    local glow = barFrame.StatusBar:CreateTexture(nil, "OVERLAY")
    glow:SetDesaturated(true)
    glow:SetBlendMode("ADD")
    barFrame.turninGlow = glow

    -- the experience bar's rested marker; on the overlay so it draws above the border
    local marker = CreateFrame("Button", nil, barFrame.OverlayFrame)
    marker:SetNormalAtlas("UI-HUD-ExperienceBar-Frame-Pip")
    marker:SetHighlightAtlas("UI-HUD-ExperienceBar-Frame-Pip-Mouseover", "ADD")
    marker:SetSize(10, 14)
    marker:EnableMouse(false) -- hovering anywhere on the bar lights it up instead
    barFrame.turninMarker = marker

    -- catches the right-click; hovering still reaches the bar underneath
    local menuButton = CreateFrame("Button", nil, barFrame)
    menuButton:SetAllPoints()
    menuButton:RegisterForClicks("RightButtonUp")
    menuButton:EnableMouseMotion(false)
    menuButton:SetScript("OnClick", addon.showFactionMenu)

    barFrame:HookScript("OnEnter", showBarTooltip)
    barFrame:HookScript("OnLeave", hideBarTooltip)
    hooksecurefunc(barFrame, "Update", onBarUpdate)
    -- where the game sets its own fill, after the bar's animation has reached a new standing
    hooksecurefunc(barFrame.StatusBar, "ApplyPendingTextures", function()
        colorBar(barFrame)
    end)
    colorBar(barFrame)
    updateHighlight(barFrame)
end

------------------------------------------------------
-- Marks on items in bags, bank and loot
------------------------------------------------------

local function markTurninItem(texture, itemID, questID)
    -- items that start a quest keep the game's own mark
    local isMarked = not questID and itemID ~= nil and usesByItem[itemID] ~= nil

    -- the game has just shown or hidden this texture itself, but buttons are reused, so always reset the tint
    texture:SetDesaturated(isMarked)
    if isMarked then
        texture:SetTexture(TEXTURE_ITEM_QUEST_BANG)
        texture:SetVertexColor(BLUE_FONT_COLOR:GetRGBA())
        texture:Show()
    else
        texture:SetVertexColor(1, 1, 1, 1)
    end
end

-- These hooks go in while loading, not at login: a button copies its methods when it is created.
hooksecurefunc(ContainerFrameItemButtonMixin, "UpdateQuestItem", function(itemButton, _, questID)
    local slotID, bagID = itemButton:GetSlotAndBagID()
    markTurninItem(itemButton.IconQuestTexture, C_Container.GetContainerItemID(bagID, slotID), questID)
end)

hooksecurefunc(BankPanelItemButtonMixin, "Refresh", function(itemButton)
    local itemID = itemButton.itemInfo and itemButton.itemInfo.itemID
    markTurninItem(itemButton.IconQuestTexture, itemID, itemButton.questItemInfo.questID)
end)

hooksecurefunc(LootFrameElementMixin, "Init", function(lootEntry)
    local slotIndex = lootEntry:GetSlotIndex()
    local questID = select(8, GetLootSlotInfo(slotIndex))
    local link = GetLootSlotLink(slotIndex) -- nil for money
    markTurninItem(lootEntry.IconQuestTexture, link and GetItemInfoFromHyperlink(link), questID)
end)

------------------------------------------------------
-- Events
------------------------------------------------------

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        loadTurnins()
        forEachReputationBar(addHighlight)
        self:RegisterEvent("BAG_UPDATE_DELAYED")
    else
        queueRedraw()
    end
end)
