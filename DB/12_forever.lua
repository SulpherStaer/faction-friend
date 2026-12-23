------------------------------------------------------
-- LOCALIZATION: nothing locale-specific here (any localized names are all in comments)
------------------------------------------------------

local addonName, _ = ...
local DB = _G[addonName.."_DB"]

local F = DB.ID.Neutral
F.NIGHTCLAW_DRUIDS = 2758

local Q = DB.TurninsByQuest

Q[F.NIGHTCLAW_DRUIDS] = {
	-- quest 93459; its text asks for 10 ears, but its objective is 5
	MoreAlakethEars = {
		value = 200,
		items = {
			[258771] = 5,	-- Al'Aketh Cultist's Ear
		},
	},
}
