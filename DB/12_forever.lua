------------------------------------------------------
-- LOCALIZATION: nothing locale-specific here (any localized names are all in comments)
------------------------------------------------------

local addonName = ...
local database = _G[addonName.."_DB"]

database.ID.Neutral.NIGHTCLAW_DRUIDS = 2758

database.TurninsByQuest[database.ID.Neutral.NIGHTCLAW_DRUIDS] = {
	-- quest 93459; its text asks for 10 ears, but its objective is 5
	MoreAlakethEars = {
		value = 200,
		items = {
			[258771] = 5,	-- Al'Aketh Cultist's Ear
		},
	},
}
