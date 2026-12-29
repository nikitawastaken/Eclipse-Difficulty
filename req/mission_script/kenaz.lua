local preferred = Eclipse.preferred
local disabled = {
	values = {
		enabled = false,
	},
}
local standard_spawn = {
	values = {
		interval = 10,
	},
}
local rappel_spawn = {
	values = {
		interval = 35,
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local cloaker_spawn = {
	values = {
		interval = 90,
	},
}
local dozer_so_interrupt = {
	values = {
		interruptible = true,
		interrupt_dmg = 0.1,
		interrupt_dis = 3,
	},
}
return {
	-- change alarm sfx
	[101028] = {
		values = {
			sound_event = "expensive_alarm_on_slow_fade",
		},
	},
	-- Combine some navigation areas
	[100000] = {
		ai_area = {
			{ 2, 32 },
			{ 8, 7, 9 },
			{ 26, 27 },
			{ 28, 29 },
			{ 28, 29 },
			{ 89, 91, 90 },
			{ 161, 164 },
			{ 160, 37 },
			{ 67, 68 },
			{ 63, 64 },
			{ 45, 44 },
			{ 198, 185 },
			{ 199, 186 },
		},
	},
	-- FFO
	[100524] = {
		ponr = {
			length = 240,
			length_balance_mul = { 2, 1.25, 1, 1 },
		},
	},
	[102786] = disabled,
	-- the BFD is running, start spawning interior snipers and the chopper
	[100394] = {
		on_executed = {
			{ id = 400034, delay = 30, delay_rand = 60 },
			{ id = 400049, delay = 30, delay_rand = 60 },
			{ id = 400053, delay = 0 }, -- diff increase
		},
	},
	-- the BFD has finished drilling, spawn ambush units inside the vault
	[100379] = {
		on_executed = {
			{ id = 400075, delay = 1 },
		},
	},
	-- Disable dozer's sniper objective on damage/low distance
	[400072] = dozer_so_interrupt,
	[400073] = dozer_so_interrupt,
	-- Delay initial preferreds and add a new loot drop off point
	[101907] = { -- start enemies delay end
		on_executed = { -- wall spawns
			{ id = 100230, delay = 45 }, -- vanilla: 0
		},
	},
	[100224] = { -- Combat ON
		on_executed = { -- elevators
			{ id = 101024, delay = 45 }, -- vanilla: 0
		},
		loot_drop = {
			{ name = "pool_area", position = Vector3(-4345, -4895, 15) },
		},
	},
	[100405] = disabled,
	-- Move the groups added in u244 to a later preferred
	[103217] = { -- enemies_add_skylight_open
		values = {
			spawn_groups = {
				103218,
				103244,
				103245,
				103246,
			},
		},
	},
	[100229] = { -- enemies_add
		values = {
			spawn_groups = {
				100192,
				100231,
				100571,
				102898,
				102899,
				102900,
				103169,
				103170,
				103171,
				103172,
			},
		},
		reinforce = { -- Add new reinforce
			{
				name = "exterior_entrance",
				force = 4,
				position = Vector3(0, -7000, 0),
			},
			{
				name = "exterior_gate01",
				force = 2,
				position = Vector3(2500, -5500, -0),
			},
			{
				name = "exterior_gate02",
				force = 2,
				position = Vector3(-2500, -5800, -0),
			},
			{
				name = "exterior_relax",
				force = 2,
				position = Vector3(-4075, -2775, 0),
			},
			{
				name = "exterior_balcony",
				force = 2,
				position = Vector3(1950, -2450, 625),
			},
			{
				name = "security01",
				force = 2,
				position = Vector3(-1100, 1500, 110),
			},
			{
				name = "security02",
				force = 2,
				position = Vector3(1000, 1500, 110),
			},
			{
				name = "stairs01",
				force = 2,
				position = Vector3(2600, -400, 350),
			},
			{
				name = "stairs02",
				force = 2,
				position = Vector3(-2600, -400, 350),
			},
		},
	},
	[101620] = { -- assemble the winch
		reinforce = {
			{
				name = "interior_balcony01",
				force = 2,
				position = Vector3(1330, -2440, 525),
			},
			{
				name = "interior_balcony02",
				force = 2,
				position = Vector3(-1310, -2440, 525),
			},
			{
				name = "bar",
				force = 3,
				position = Vector3(50, -3975, 25),
			},
		},
	},
	-- Disable stairs reinforce accordingly
	[101517] = { -- disable_left_stairs
		reinforce = {
			{ name = "stairs02" },
		},
	},
	[101520] = { -- disable_right_stairs
		reinforce = {
			{ name = "stairs01" },
		},
	},
	-- Disable vanilla reinforce
	[103204] = disabled,
	[103205] = disabled,
	[103206] = disabled,
	[103207] = disabled,
	[103209] = disabled,
	-- Scripted difficulty scaling
	[100153] = { -- output_weak_floor_weak_spot_found (Floor weak spot blown)
		on_executed = {
			{ id = 400052, delay = 0 },
		},
	},
	[103161] = { -- func_instance_output_event_BFD_drill_done (BFD finished)
		on_executed = {
			{ id = 400054, delay = 0 },
		},
	},
	-- Spawn group intervals
	[100192] = standard_spawn,
	[100231] = standard_spawn,
	[100571] = standard_spawn,
	[102898] = standard_spawn,
	[102899] = standard_spawn,
	[102900] = standard_spawn,
	[103169] = standard_spawn,
	[103170] = standard_spawn,
	[103171] = standard_spawn,
	[103172] = standard_spawn,
	[103218] = rappel_spawn,
	[103244] = rappel_spawn, -- xtras
	[103245] = rappel_spawn,
	[103246] = rappel_spawn,
	[102035] = cloaker_spawn,
	[102036] = cloaker_spawn,
	[102037] = cloaker_spawn,
	[102038] = cloaker_spawn,
}
