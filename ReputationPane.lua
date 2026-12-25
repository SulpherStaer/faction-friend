-- The Reputation pane: standing colours, a mark on factions you have turn-ins for, and the clean-up button.
local _, addon = ...

------------------------------------------------------
-- A colour for each standing
------------------------------------------------------

local function colorBar(bar, faction)
    local _, color = addon.getStandingLabel(faction.reaction)
    bar:UpdateBarColor(color)
end

-- a subheader's Initialize calls this one too
hooksecurefunc(ReputationEntryMixin, "Initialize", function(entry, faction)
    colorBar(entry.Content.ReputationBar, faction)
end)
hooksecurefunc(ReputationFrame.ReputationDetailFrame, "RefreshStandingBar", function(sidePane, faction)
    colorBar(sidePane.StandingBar, faction)
end)

------------------------------------------------------
-- Factions you have turn-ins for
------------------------------------------------------

local function updateIcon(entry, faction)
    local icon = entry.turninIcon
    if not icon then
        icon = entry.Content:CreateTexture(nil, "OVERLAY")
        icon:SetSize(16, 16)
        icon:SetTexture("Interface/GossipFrame/DailyQuestIcon")
        icon:SetPoint("RIGHT", entry.Content.ReputationBar, "LEFT")
        entry.turninIcon = icon
    end
    icon:SetShown(addon.getPotential(faction) > 0)
end

local function showEntryTooltip(entry)
    if addon.getPotential(entry.elementData) > 0 then
        GameTooltip:SetOwner(entry, "ANCHOR_RIGHT")
        addon.addFactionToTooltip(GameTooltip, entry.elementData)
        GameTooltip:Show()
    end
end

local function hideTooltip()
    GameTooltip:Hide()
end

-- a subheader's Initialize calls this one, but it has its own copy of OnEnter and OnLeave
hooksecurefunc(ReputationEntryMixin, "Initialize", updateIcon)
for _, mixin in ipairs({ ReputationEntryMixin, ReputationSubHeaderMixin }) do
    hooksecurefunc(mixin, "OnEnter", showEntryTooltip)
    hooksecurefunc(mixin, "OnLeave", hideTooltip)
end

------------------------------------------------------
-- Clean-up button
------------------------------------------------------

-- shortcut: leaves out factions under a collapsed header; expand the headers first if that ever matters
local function findExalted()
    local exalted = {}
    for index = 1, C_Reputation.GetNumFactions() do
        local faction = C_Reputation.GetFactionDataByIndex(index)
        local isDone = faction and faction.canSetInactive and faction.reaction == MAX_REPUTATION_REACTION
        if isDone and C_Reputation.IsFactionActive(index) then
            exalted[#exalted + 1] = { index = index, name = faction.name }
        end
    end
    return exalted
end

local function showCleanUpTooltip(button)
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip_SetTitle(GameTooltip, "Clean up Exalted factions", HIGHLIGHT_FONT_COLOR)
    local exalted = findExalted()
    if #exalted == 0 then
        GameTooltip_AddNormalLine(GameTooltip, "Nothing to clean up. Factions under a collapsed header are left out.")
    else
        GameTooltip_AddNormalLine(GameTooltip, "Click to move to Inactive:")
        for _, entry in ipairs(exalted) do
            GameTooltip_AddColoredLine(GameTooltip, entry.name, HIGHLIGHT_FONT_COLOR)
        end
    end
    GameTooltip:Show()
end

local function cleanUp(button)
    local selected = C_Reputation.GetFactionDataByIndex(C_Reputation.GetSelectedFaction())
    local exalted = findExalted()
    -- last one first: moving a faction shifts those after it
    for position = #exalted, 1, -1 do
        C_Reputation.SetFactionActive(exalted[position].index, false)
    end
    -- the game remembers the selected row, not the faction; its own checkbox does the same
    ReputationFrame:ReselectFactionByID(selected and selected.factionID)
    ReputationFrame:Update()
    showCleanUpTooltip(button)
end

local cleanUpButton = CreateFrame("Button", nil, ReputationFrame)
cleanUpButton:SetSize(28, 26)
cleanUpButton:SetPoint("RIGHT", ReputationFrame.filterDropdown, "RIGHT") -- Forever hides that dropdown
cleanUpButton:SetNormalAtlas("bags-button-autosort-up")
cleanUpButton:SetPushedAtlas("bags-button-autosort-down")
cleanUpButton:SetHighlightTexture("Interface/Buttons/ButtonHilight-Square", "ADD")
cleanUpButton:SetScript("OnEnter", showCleanUpTooltip)
cleanUpButton:SetScript("OnLeave", hideTooltip)
cleanUpButton:SetScript("OnClick", cleanUp)
