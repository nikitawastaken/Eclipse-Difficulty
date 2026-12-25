local scripted_enemy = Eclipse.scripted_enemy
local preferred = Eclipse.preferred
local so_access = Eclipse.access_filter
local is_eclipse = Eclipse.utils.is_eclipse()
local harasser_enemy = is_eclipse and { [scripted_enemy.swat_1] = 9, [scripted_enemy.elite_sniper] = 1 } or scripted_enemy.swat_1
local harasser = {
	enemy = harasser_enemy,
}
local indoor_spawn = {
	values = {
		interval = 10,
	},
}
local agile_horizntal_spawn = {
	values = {
		interval = 20,
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local agile_vertical_spawn = deep_clone(agile_horizntal_spawn)
agile_vertical_spawn.groups = preferred.no_cops_agents

local cloaker_spawn = {
	values = {
		interval = 90,
	},
}
local scripted_swat_van_spawn = {
	groups = preferred.no_cops_agents_hrt_cloakers_snipers,
}
local fastup_navlink = {
	values = {
		interval = 8, -- (Vanilla: 4s)
	},
	so_access_filter = so_access.acrobatic,
}
local ext_to_balcony_navlink = deep_clone(fastup_navlink)

return {
	-- FFO
	[105017] = {
		ponr = {
			length = 240,
			length_balance_mul = { 1.25, 1.125, 1, 1 },
		},
	},
	-- change alarm sfx
	[106254] = {
		values = {
			sound_event = "expensive_alarm_on_slow_fade",
		},
	},
	-- Combine some navigation areas
	[101204] = { -- link_startup
		ai_area = {
			{ 97, 129, 130, 131, 132, 133 },
			{ 94, 134, 135 },
			{ 95, 35 },
			{ 150, 162 },
		},
	},
	-- Add reinforce points
	[103141] = { -- whisper_off
		reinforce = {
			{
				name = "fountain",
				force = 3,
				position = Vector3(2600, 2850, -80),
			},
		},
	},
	-- Tweak Swat Vans arrival
	[107138] = {
		on_executed = {
			{ id = 100285, remove = true },
			{ id = 400073, delay = 14 },
		},
	},
	[103630] = {
		on_executed = {
			{ id = 400074, delay = 10 },
		},
	},
	-- Disable auctioneer sniper objective on damage
	[105761] = {
		values = {
			interruptible = true,
			interrupt_dmg = 0.1,
			interrupt_dis = 3,
		},
	},
	-- Delay the lead curator being outlined
	[102932] = {
		on_executed = {
			{ id = 100285, delay = 30 }, -- Vanilla: 5
		},
	},
	-- Restrict and slow down select navlinks
	[106133] = fastup_navlink,
	[106134] = fastup_navlink,
	[106135] = fastup_navlink,
	[106144] = fastup_navlink,
	[106145] = fastup_navlink,
	[106145] = fastup_navlink,
	[106157] = fastup_navlink,
	[106161] = fastup_navlink,
	[106162] = fastup_navlink,
	[106163] = fastup_navlink,
	[106164] = fastup_navlink,
	[106167] = fastup_navlink,
	[107420] = fastup_navlink,
	[103663] = ext_to_balcony_navlink,
	[103664] = ext_to_balcony_navlink,
	-- Scripted difficulty scaling
	[102228] = { -- instance_output_obj_started_011 (Upstairs open)
		on_executed = {
			{ id = 400075, delay = 0 },
		},
	},
	[105017] = { -- done_cutter (Laser cutter is done and the vault is accessible)
		on_executed = {
			{ id = 400076, delay = 0 },
		},
	},
	-- Spawn group intervals
	[400007] = scripted_swat_van_spawn,
	[400015] = scripted_swat_van_spawn,
	[400023] = scripted_swat_van_spawn,
	[400031] = scripted_swat_van_spawn,
	[400039] = scripted_swat_van_spawn,
	[400047] = scripted_swat_van_spawn,
	[400055] = scripted_swat_van_spawn,
	[400063] = scripted_swat_van_spawn,
	[400071] = scripted_swat_van_spawn,
	[102292] = indoor_spawn,
	[102317] = indoor_spawn,
	[100716] = agile_horizntal_spawn, -- Funny elevator group with 2 dummies.
	[101931] = agile_vertical_spawn,
	[101656] = agile_vertical_spawn,
	[101918] = agile_vertical_spawn,
	[107273] = cloaker_spawn,
	[107274] = cloaker_spawn,
	[107275] = cloaker_spawn,
	[107276] = cloaker_spawn,
	[107277] = cloaker_spawn,
	[107278] = cloaker_spawn,
	[107279] = cloaker_spawn,
	[107280] = cloaker_spawn,
	[107281] = cloaker_spawn,
	[107356] = cloaker_spawn,
	-- All the harasser dummies
	[106074] = harasser,
	[106075] = harasser,
	[106076] = harasser,
	[106077] = harasser,
	[106078] = harasser,
	[106079] = harasser,
	[106080] = harasser,
	[106081] = harasser,
	[106082] = harasser,
	[106083] = harasser,
	[106084] = harasser,
	[106085] = harasser,
	[106086] = harasser,
	[106087] = harasser,
	[106088] = harasser,
	[106088] = harasser,
}
