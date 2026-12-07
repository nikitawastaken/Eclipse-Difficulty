local preferred = Eclipse.preferred
local so_access = Eclipse.access_filter
local enabled = {
	values = {
		enabled = true,
	},
}
local filter_disable = {
	values = Eclipse.utils.set_diff_groups("disable"),
}
local filter_easy_above = {
	values = Eclipse.utils.set_diff_groups("easy_above"),
}
local exclude_cop_agents_shields_dozers = {
	so_access_filter = so_access.acrobatic,
}
local fbi_agents = {
	Idstring("units/payday2/characters/ene_fbi_office_1/ene_fbi_office_1"),
	Idstring("units/payday2/characters/ene_fbi_office_2/ene_fbi_office_2"),
	Idstring("units/payday2/characters/ene_fbi_office_3/ene_fbi_office_3"),
	Idstring("units/payday2/characters/ene_fbi_office_4/ene_fbi_office_4"),
	Idstring("units/payday2/characters/ene_fbi_female_1/ene_fbi_female_1"),
	Idstring("units/payday2/characters/ene_fbi_female_2/ene_fbi_female_2"),
	Idstring("units/payday2/characters/ene_fbi_female_3/ene_fbi_female_3"),
	Idstring("units/payday2/characters/ene_fbi_female_4/ene_fbi_female_4"),
}
local shield_so = {
	pre_func = function(element)
		if Network:is_client() then
			return
		end
		element:add_event_callback("spawn", function(unit)
			local pos = unit:movement():m_pos()
			unit:brain():set_objective({
				type = "sniper",
				pos = pos,
				nav_seg = managers.navigation:get_nav_seg_from_pos(pos),
				no_retreat = true,
			})
		end)
	end,
}
local fbi_agent = {
	enemy = fbi_agents,
}
local catwalk_spawn = {
	values = {
		interval = 15,
	},
	groups = preferred.no_bulldozers,
}
local street_spawn = {
	values = {
		interval = 25,
	},
}
local wall_spawn = {
	values = {
		interval = 35,
	},
	groups = preferred.no_shields_bulldozers,
}
local roof_spawn = deep_clone(catwalk_spawn)
roof_spawn.groups = preferred.no_shields_bulldozers

local scripted_swat_van_spawn = {
	groups = preferred.no_cops_agents_hrt_cloakers_snipers,
}

return {
	-- Combine some navigation areas
	[100125] = {
		ai_area = {
			{ 55, 144 },
			{ 42, 75 },
			{ 51, 76 },
			{ 52, 134 },
			{ 81, 166, 167 },
			{ 127, 129 },
		},
	},
	[101146] = { -- activateSecondEscapeVehicle
		ponr = {
			length = 240,
			length_balance_mul = { 1.375, 1.25, 1.125, 1 },
		},
	},
	-- Replace the turrets with spawngroups
	[100450] = {
		on_executed = {
			{ id = 101164, remove = true },
			{ id = 400005, delay = 0, delay_rand = 5 },
		},
	},
	[101293] = {
		on_executed = {
			{ id = 101294, remove = true },
			{ id = 400012, delay = 0, delay_rand = 5 },
		},
	},
	-- Slightly delay the car escape
	[101471] = { -- justBeforeCarComesIn
		on_executed = {
			{ id = 101132, delay = 10, delay_rand = 20 }, -- Vanilla: 10s (with no randomness)
		},
	},
	-- Change loot vehicle arrival timing
	-- Reduce the delay for choosing the loot vehicle location
	[101073] = { -- driver_3
		on_executed = { -- From 38s + 7s to 18s + 7s
			{ id = 100658, delay = 18 }, -- LootVehicleArrived
		},
	},
	-- Increase the delays of elements responsible for moving the vehicle into place by 20s.
	-- Bain's voiceline delays remain unchanged, so you get notified of the loot vehicle's location 20s in advance.
	[100771] = { -- lootDropOff1 (Walkway)
		on_executed = {
			{ id = 100773, delay = 20 },
			{ id = 102693, delay = 20 },
		},
	},
	[100306] = { -- lootDropOff2 (Street)
		on_executed = {
			{ id = 100929, delay = 20 },
			{ id = 102692, delay = 20 },
		},
	},
	[101459] = { -- lootDropOff3 (Crane)
		on_executed = {
			{ id = 100842, delay = 20 },
			{ id = 102695, delay = 20 },
		},
	},
	-- Add weights to loot vehicle RNG.
	[100770] = { -- chooseLootVehicle
		pre_func = function(self)
			local selector = EclipseWeightedSelector:new()
			selector:add(100306, 2) -- Street
			selector:add(101459, 3) -- Crane
			selector:add(100771, 4) -- Walkway
			self._original_on_executed = {
				{ id = selector:select(), delay = 0 },
			}
		end,
	},
	-- Disable the catwalk gap
	[101407] = filter_disable,
	[103762] = filter_easy_above,
	-- Set shields to stay in place
	[102848] = shield_so,
	[102849] = shield_so,
	[102850] = shield_so,
	[102851] = shield_so,
	-- Restore unused navlinks and add new ones
	[102362] = {
		values = {
			so_action = "e_nl_up_2m_var4",
			align_position = false,
			enabled = true,
		},
	},
	[102357] = {
		values = {
			so_action = "e_nl_up_2m",
			align_position = false,
			enabled = true,
		},
	},
	[100812] = {
		on_executed = {
			{ id = 400015, delay = 0 },
			{ id = 400016, delay = 0 },
		},
	},
	-- Add the custom large window jump navlink
	[101735] = {
		on_executed = {
			{ id = 400019, delay = 0 },
		},
	},
	-- Restrict large window jump navlink access
	[100176] = exclude_cop_agents_shields_dozers,
	[400019] = exclude_cop_agents_shields_dozers,
	-- Restore unused cloaker hiding spots
	[103477] = enabled,
	[103478] = enabled,
	[103580] = enabled,
	-- Add a new spawn group
	[100768] = { -- addPrefereds
		values = {
			spawn_groups = {
				100699,
				100711,
				100719,
				100760,
				100767,
				102827,
				400025,
			},
		},
	},
	-- Scripted FBI agents
	[102841] = fbi_agent,
	[102842] = fbi_agent,
	[102843] = fbi_agent,
	[102844] = fbi_agent,
	-- Spawn Group delays
	[100699] = street_spawn,
	[100711] = street_spawn,
	[100719] = street_spawn,
	[100760] = street_spawn,
	[100767] = street_spawn,
	[102827] = catwalk_spawn,
	[101687] = roof_spawn,
	[400025] = wall_spawn,
	[400007] = scripted_swat_van_spawn,
	[400014] = scripted_swat_van_spawn,
}
