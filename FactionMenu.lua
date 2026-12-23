-- The reputation bar's right-click menu: pick a faction to track.
local _, addon = ...

local MAX_FLAT_MENU_ROWS = 20

local function trackFaction(factionID)
    C_Reputation.SetWatchedFactionByID(factionID)
    return MenuResponse.CloseAll
end

local function decorateFactionRow(row, faction, isIndented)
    if isIndented then
        local indent = row:AttachTexture()
        indent:SetSize(16, 16)
        indent:SetPoint("LEFT")
        row.leftTexture1:SetPoint("LEFT", indent, "RIGHT")
    end

    local standing = row:AttachFontString()
    local text, color = addon.getStandingLabel(faction.reaction)
    standing:SetPoint("RIGHT")
    standing:SetTextToFit(text)
    standing:SetTextColor(color:GetRGBA())

    if addon.getPotential(faction) > 0 then
        local icon = row:AttachTexture()
        icon:SetSize(16, 16)
        icon:SetPoint("LEFT", row.fontString, "RIGHT")
        icon:SetTexture("Interface\\GossipFrame\\DailyQuestIcon")
    end
end

local function addFactionRow(parent, faction, isIndented)
    local radio = parent:CreateRadio(faction.name, addon.isTracked, trackFaction, faction.factionID)
    radio:AddInitializer(function(row)
        decorateFactionRow(row, faction, isIndented)
    end)
    radio:SetTooltip(function(tooltip)
        addon.addFactionToTooltip(tooltip, faction)
    end)
end

-- The factions shown in the Reputation pane: nothing under collapsed headers, nothing inactive.
local function getVisibleFactions()
    local factions, rowCount = {}, 0
    for index = 1, C_Reputation.GetNumFactions() do
        local faction = C_Reputation.GetFactionDataByIndex(index)
        if not faction or faction.name == FACTION_INACTIVE then
            break
        end
        factions[#factions + 1] = faction
        if not faction.isCollapsed then
            rowCount = rowCount + 1
        end
    end
    return factions, rowCount
end

-- A spaced-out title between two lines, to stand out from the subheaders below it.
local function addFlatHeader(root, name)
    local title = root:CreateTitle(strtrim((name:upper():gsub(".", "%0 "))))
    title:AddInitializer(function(row)
        local left = row:AttachTexture()
        left:SetPoint("LEFT")
        left:SetSize(13, 13)
        left:SetTexture("Interface\\Common\\UI-TooltipDivider-Transparent")

        row.fontString:SetTextColor(GRAY_FONT_COLOR:GetRGBA())
        row.fontString:SetPoint("LEFT", left, "RIGHT", 2, 0)

        local right = row:AttachTexture()
        right:SetPoint("LEFT", row.fontString, "RIGHT", 2, 0)
        right:SetPoint("RIGHT")
        right:SetHeight(13)
        right:SetTexture("Interface\\Common\\UI-TooltipDivider-Transparent")
    end)
end

-- Each of these adds one entry. layout.parent is the menu that takes the rows, layout.previous the last entry's kind.
local function addTopHeader(root, layout, faction)
    if faction.isCollapsed then
        return
    end
    if layout.isFlat then
        if layout.previous then
            root:CreateSpacer()
        end
        addFlatHeader(root, faction.name)
    else
        layout.parent = root:CreateButton(faction.name)
    end
    layout.previous = "header"
end

local function addSubheader(layout, faction)
    if faction.isCollapsed and not faction.isHeaderWithRep then
        return
    end
    if not faction.isCollapsed and layout.previous ~= "header" then
        layout.parent:CreateSpacer()
    end
    if faction.isHeaderWithRep then
        addFactionRow(layout.parent, faction, false)
    else
        layout.parent:CreateTitle(faction.name)
    end
    layout.previous = "subheader"
end

local function addFaction(layout, faction)
    if layout.previous == "child" and not faction.isChild then
        layout.parent:CreateSpacer()
    end
    addFactionRow(layout.parent, faction, faction.isChild)
    layout.previous = faction.isChild and "child" or "faction"
end

local function addFactionList(root)
    local factions, rowCount = getVisibleFactions()
    local layout = { parent = root, isFlat = rowCount <= MAX_FLAT_MENU_ROWS }
    for _, faction in ipairs(factions) do
        if not faction.isHeader then
            addFaction(layout, faction)
        elseif faction.isChild then
            addSubheader(layout, faction)
        else
            addTopHeader(root, layout, faction)
        end
    end
    root:QueueDivider()
end

local function addRecentFactions(root)
    if #GFW_FactionFriend_Recents == 0 then
        return
    end
    root:CreateTitle("Recent factions")
    for _, factionID in ipairs(GFW_FactionFriend_Recents) do
        local faction = C_Reputation.GetFactionDataByID(factionID)
        if faction then
            addFactionRow(root, faction, false)
        end
    end
    root:QueueDivider()
end

local function addReputationPaneButton(root)
    local button = root:CreateButton("Show Reputation Pane", function()
        ToggleCharacter("ReputationFrame")
    end)
    -- addons may not open that window in combat
    button:SetEnabled(function()
        return not InCombatLockdown()
    end)
    button:SetTooltip(function(tooltip)
        if InCombatLockdown() then
            GameTooltip_SetTitle(tooltip, "Unavailable while in combat")
        end
    end)
end

function addon.showFactionMenu(owner)
    MenuUtil.CreateContextMenu(owner, function(_, root)
        addFactionList(root)
        addRecentFactions(root)
        addReputationPaneButton(root)
    end)
end
