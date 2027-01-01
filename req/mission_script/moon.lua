local preferred = Eclipse.preferred
local so_access = Eclipse.access_filter
local scripted_enemy = Eclipse.scripted_enemy
local disabled = {
	values = {
		enabled = false,
	},
}
local exclude_cop_agents_shields_dozers = {
	so_access_filter = so_access.acrobatic,
}
local entrance_spawn = {
	values = {
		interval = 15,
	},
}
local roof_spawn = {
	values = {
		interval = 30,
		interval_balance_mul = { 1.5, 1.25, 1, 1 },
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local cloaker_spawn = {
	values = {
		interval = 90,
	},
	groups = preferred.only_cloakers_single,
}
local mall_guard_1 = {
	enemy = scripted_enemy.green_security_1,
}
local mall_guard_2 = {
	enemy = scripted_enemy.green_security_2,
}
local tech_store_alarm_sfx = {
	on_executed = {
		{ id = 100695, delay = 0 },
	},
}
local toy_store_alarm_sfx = {
	on_executed = {
		{ id = 106192, delay = 0 },
	},
}
local shoe_store_alarm_sfx = {
	on_executed = {
		{ id = 106190, delay = 0 },
	},
}
local jewelry_store_alarm_sfx = {
	on_executed = {
		{ id = 400041, delay = 0 },
	},
}
local wine_store_alarm_sfx = {
	on_executed = {
		{ id = 400042, delay = 0 },
	},
}
return {
	-- add alarm sfx
	[100109] = {
		on_executed = {
			{ id = 400040, delay = 2 },
		},
	},
	-- restore unused fire alarm sfxs and add missing ones to jewelry and wine stores
	-- Tech store
	-- triggered metal detector
	[104582] = tech_store_alarm_sfx,
	-- destroyed window glass
	[102017] = tech_store_alarm_sfx,
	[101769] = tech_store_alarm_sfx,
	-- breached the shutter that blocks the access to the safe
	[101803] = tech_store_alarm_sfx,
	-- breached the back room
	[103693] = tech_store_alarm_sfx,
	-- stolen ipad/smarthphone
	[400043] = tech_store_alarm_sfx,
	-- Toy store
	-- triggered metal detector
	[104573] = toy_store_alarm_sfx,
	[104576] = toy_store_alarm_sfx,
	-- destroyed window glass
	[103514] = tech_store_alarm_sfx,
	[103516] = tech_store_alarm_sfx,
	-- Shoe store
	[104559] = shoe_store_alarm_sfx,
	[104567] = shoe_store_alarm_sfx,
	-- destroyed window glass
	[103500] = shoe_store_alarm_sfx,
	[103501] = shoe_store_alarm_sfx,
	[103503] = shoe_store_alarm_sfx,
	-- Jewelry store
	-- breached the store
	[105876] = jewelry_store_alarm_sfx,
	-- Wine store
	-- triggered metal detector
	[100566] = wine_store_alarm_sfx,
	-- destroyed window glass
	[103518] = wine_store_alarm_sfx,
	[103521] = wine_store_alarm_sfx,
	[103529] = wine_store_alarm_sfx,
	[103531] = wine_store_alarm_sfx,
	[103533] = wine_store_alarm_sfx,
	[103523] = wine_store_alarm_sfx,
	[103525] = wine_store_alarm_sfx,
	[103527] = wine_store_alarm_sfx,
	-- Add new reinforce
	[100768] = { -- Santa has been untied
		reinforce = {
			{
				name = "escalator01",
				force = 2,
				position = Vector3(225, -2850, 0),
			},
			{
				name = "escalator02",
				force = 2,
				position = Vector3(-2750, 175, 0),
			},
		},
	},
	-- Rework preferreds, separate street spawns from roof spawns
	[100129] = { -- preferred
		on_executed = {
			{ id = 100127, remove = true }, -- default preferreds
			{ id = 103742, remove = true }, -- remove vanilla cloaker hiding spots
			{ id = 400001, delay = 0 }, -- custom street preferreds
		},
	},
	[100123] = { -- end_assault
		on_executed = {
			{ id = 400002, delay = 10, delay_rand = 20 }, -- custom roof preferreds
		},
	},
	-- begin the cloaker hunt at the start of the first assault
	[100842] = {
		values = {
			trigger_times = 1,
		},
		on_executed = {
			{ id = 400039, delay = 0 },
		},
	},
	-- e_nl_up_1m_down_5m_swing
	[103784] = exclude_cop_agents_shields_dozers,
	[103785] = exclude_cop_agents_shields_dozers,
	[103786] = exclude_cop_agents_shields_dozers,
	[103790] = exclude_cop_agents_shields_dozers,
	[103791] = exclude_cop_agents_shields_dozers,
	[103792] = exclude_cop_agents_shields_dozers,
	-- replace ene_security_1 with proper mall guards
	[106676] = mall_guard_1,
	[103646] = mall_guard_2,
	-- Spawn group intervals
	-- This heist is quite compact, so having 0s (5s) spawn groups is a bit overkill, especially when you reach the roof, things get pretty messy up there.
	[100131] = entrance_spawn,
	[100130] = entrance_spawn,
	[100133] = entrance_spawn,
	[100128] = entrance_spawn,
	[100007] = roof_spawn,
	[100019] = roof_spawn,
	[100132] = roof_spawn,
	[101470] = roof_spawn,
	[400028] = cloaker_spawn,
	[400029] = cloaker_spawn,
	[400030] = cloaker_spawn,
	[400031] = cloaker_spawn,
	[400032] = cloaker_spawn,
	[400033] = cloaker_spawn,
	[400034] = cloaker_spawn,
	[400035] = cloaker_spawn,
	[400036] = cloaker_spawn,
}
