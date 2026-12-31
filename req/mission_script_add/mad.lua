---@module Boiling Point
local M = {}

local get_difficulty_specific_value = Eclipse.utils.get_difficulty_specific_value
local normal_and_above, overkill_and_above = Eclipse.utils.diff_threshold()
local scripted_enemy = Eclipse.scripted_enemy

local get_hiding_cloaker_so_opts = Eclipse.utils.get_hiding_cloaker_so_opts

local optsDifficultyAddend01 = {
	trigger_times = 1,
	difficulty_addends = {
		{
			amount = 0.25,
			delay = 0,
			time = 60,
			time_mul = get_difficulty_specific_value({ 1.2, 1.1, 1, 0.9, 0.8 }),
			time_balance_mul = { 1.5, 1.25, 1, 1 },
		},
	},
	enabled = true,
}

local optsLabAlarmSound = {
	enabled = true,
	sound_event = "alarm_mad_on_slow_fade",
}

local optsSniper_1 = {
	enemy = scripted_enemy.sniper,
	on_executed = {
		{ id = 400016, delay = 0 },
	},
	enabled = true,
}
local optsSniper_2 = {
	enemy = scripted_enemy.sniper,
	on_executed = {
		{ id = 400017, delay = 0 },
	},
	enabled = true,
}
local optsSniper_3 = {
	enemy = scripted_enemy.sniper,
	on_executed = {
		{ id = 400018, delay = 0 },
	},
	enabled = true,
}
local optsSniper_4 = {
	enemy = scripted_enemy.sniper,
	on_executed = {
		{ id = 400019, delay = 0 },
	},
	enabled = true,
}
local optsSniper_5 = {
	enemy = scripted_enemy.sniper,
	spawn_action = "e_sp_window_down_8m",
	on_executed = {
		{ id = 400020, delay = 0 },
	},
	enabled = true,
}
local optsSniper_6 = {
	enemy = scripted_enemy.sniper,
	spawn_action = "e_sp_window_down_8m",
	on_executed = {
		{ id = 400021, delay = 0 },
	},
	enabled = true,
}
local optsSniper_SO = {
	scan = true,
	align_position = true,
	needs_pos_rsrv = true,
	align_rotation = true,
	use_instigator = true,
	interval = 2,
	so_action = "AI_sniper",
}
local optssniperdied_1 = {
	on_executed = {
		{ id = 400010, delay = 60, delay_rand = 30 },
	},
	elements = {
		400010,
	},
	event = "death",
}
local optssniperdied_2 = {
	on_executed = {
		{ id = 400011, delay = 60, delay_rand = 30 },
	},
	elements = {
		400011,
	},
	event = "death",
}
local optssniperdied_3 = {
	on_executed = {
		{ id = 400012, delay = 60, delay_rand = 30 },
	},
	elements = {
		400012,
	},
	event = "death",
}
local optssniperdied_4 = {
	on_executed = {
		{ id = 400013, delay = 60, delay_rand = 30 },
	},
	elements = {
		400013,
	},
	event = "death",
}
local optssniperdied_5 = {
	on_executed = {
		{ id = 400014, delay = 60, delay_rand = 30 },
	},
	elements = {
		400014,
	},
	event = "death",
}
local optssniperdied_6 = {
	on_executed = {
		{ id = 400015, delay = 60, delay_rand = 30 },
	},
	elements = {
		400015,
	},
	event = "death",
}
local optsdisable_sniper_spawns = {
	enabled = true,
	toggle = "off",
	elements = {
		400022,
		400023,
		400024,
		400025,
		400026,
		400027,
	},
}
local Bain_sendsnipers = {
	dialogue = "play_pln_gen_snip_06",
}
local optsSpawnSnipers = {
	enabled = overkill_and_above,
	on_executed = {
		{ id = 400029, delay = 0 },
		{ id = 400010, delay = 0 },
		{ id = 400011, delay = 0 },
		{ id = 400012, delay = 10 },
		{ id = 400013, delay = 10 },
		{ id = 400014, delay = 20 },
		{ id = 400015, delay = 20 },
	},
}

local optsBesiegeDummyCloaker_1 = {
	trigger_times = 0,
	enemy = scripted_enemy.cloaker,
	participate_to_group_ai = true,
	enabled = true,
}
local optsBesiegeDummyCloaker_2 = {
	trigger_times = 0,
	enemy = scripted_enemy.cloaker,
	participate_to_group_ai = true,
	spawn_action = "e_sp_window_down_8m",
	enabled = true,
}
local optsPreferedCloakerAdd1 = {
	spawn_groups = { 400054, 400055, 400056, 400057, 400058, 400059 },
	on_executed = {
		{ id = 400061, delay = 0 },
	},
	enabled = true,
}
local optsPreferedRemove1 = {
	elements = { 400060 },
	enabled = true,
}
local optsAddCloakerHideGroup = {
	enabled = true,
	on_executed = {
		{ id = 400060, delay = 0 },
	},
}
local optsCloakerHideGroup = {
	followup_elements = {
		400040,
		400041,
		400042,
		400043,
		400044,
		400045,
		400046,
		400047,
	},
}

-- Hiding Cloaker SOs are funny
local hide_so_search_pos = Vector3(2046, 1382, -799.999)
local optsCloaker_Hide_SpotSO_1 = get_hiding_cloaker_so_opts("e_so_hide_behind_door_enter", hide_so_search_pos)
local optsCloaker_Hide_SpotSO_2 = get_hiding_cloaker_so_opts("e_so_hide_under_car_enter", hide_so_search_pos)
local optsCloaker_Hide_SpotSO_3 = get_hiding_cloaker_so_opts("e_so_sneak_wait_crh_var3", hide_so_search_pos)

M.elements = {
	Eclipse.mission_elements.gen_difficulty(400001, "mad_difficulty_addend01", Vector3(0, 0, 0), Rotation(0, 0, 0), optsDifficultyAddend01),
	Eclipse.mission_elements.gen_difficulty(400002, "mad_difficulty_addend02", Vector3(0, 0, 0), Rotation(0, 0, 0), optsDifficultyAddend01),
	Eclipse.mission_elements.gen_difficulty(400003, "mad_difficulty_addend03", Vector3(0, 0, 0), Rotation(0, 0, 0), optsDifficultyAddend01),

	Eclipse.mission_elements.gen_play_sound(400004, "lab_alarm_sfx", Vector3(2039, 1833, -363.576), Rotation(0, 0, 0), optsLabAlarmSound),

	--Snipers
	Eclipse.mission_elements.gen_dummy(400010, "sniper_1", Vector3(-230, 3181, -409.296), Rotation(-90, 0, 0), optsSniper_1),
	Eclipse.mission_elements.gen_dummy(400011, "sniper_2", Vector3(-230, 21, -409.296), Rotation(-90, 0, 0), optsSniper_2),
	Eclipse.mission_elements.gen_dummy(400012, "sniper_3", Vector3(2658, -83.001, -495.660), Rotation(-180, 0, 0), optsSniper_3),
	Eclipse.mission_elements.gen_dummy(400013, "sniper_4", Vector3(860, -83.001, -495.660), Rotation(-180, 0, 0), optsSniper_4),
	Eclipse.mission_elements.gen_dummy(400014, "sniper_5", Vector3(2332, 2884, 0), Rotation(90, 0, 0), optsSniper_5),
	Eclipse.mission_elements.gen_dummy(400015, "sniper_6", Vector3(2332, 2884, 0), Rotation(90, 0, 0), optsSniper_6),

	Eclipse.mission_elements.gen_so(400016, "sniper_spot_so_1", Vector3(270, 2581, -409.296), Rotation(-137, 0, 0), optsSniper_SO),
	Eclipse.mission_elements.gen_so(400017, "sniper_spot_so_2", Vector3(-79, 721, -409.296), Rotation(-40, 0, 0), optsSniper_SO),
	Eclipse.mission_elements.gen_so(400018, "sniper_spot_so_3", Vector3(2343, -483, -495.660), Rotation(34, 0, 0), optsSniper_SO),
	Eclipse.mission_elements.gen_so(400019, "sniper_spot_so_4", Vector3(1189, -483, -495.660), Rotation(-26, 0, 0), optsSniper_SO),
	Eclipse.mission_elements.gen_so(400020, "sniper_spot_so_5", Vector3(2513, 1559, -399.691), Rotation(82, 0, 0), optsSniper_SO),
	Eclipse.mission_elements.gen_so(400021, "sniper_spot_so_6", Vector3(1649.707, 2176.827, -399.691), Rotation(-134, 0, 0), optsSniper_SO),

	Eclipse.mission_elements.gen_dummytrigger(400022, "respawn_sniper_1", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperdied_1),
	Eclipse.mission_elements.gen_dummytrigger(400023, "respawn_sniper_2", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperdied_2),
	Eclipse.mission_elements.gen_dummytrigger(400024, "respawn_sniper_3", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperdied_3),
	Eclipse.mission_elements.gen_dummytrigger(400025, "respawn_sniper_4", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperdied_4),
	Eclipse.mission_elements.gen_dummytrigger(400026, "respawn_sniper_5", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperdied_5),
	Eclipse.mission_elements.gen_dummytrigger(400027, "respawn_sniper_6", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperdied_6),

	Eclipse.mission_elements.gen_missionscript(400028, "mad_spawn_snipers", optsSpawnSnipers),
	Eclipse.mission_elements.gen_dialogue(400029, "they_sending_snipers", Bain_sendsnipers),
	Eclipse.mission_elements.gen_toggleelement(400030, "disable_sniper_spawns", optsdisable_sniper_spawns),

	-- New Cloakers and their hiding spots
	-- hiding spots
	Eclipse.mission_elements.gen_so(400040, "cloaker_hide_so_1", Vector3(1784, 738, -799.999), Rotation(-90, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(400041, "cloaker_hide_so_2", Vector3(1577.168, 1103.974, -799.999), Rotation(45, 0, 0), optsCloaker_Hide_SpotSO_2),
	Eclipse.mission_elements.gen_so(400042, "cloaker_hide_so_3", Vector3(2787.014, 1284.523, -799.999), Rotation(-42, 0, 0), optsCloaker_Hide_SpotSO_2),
	Eclipse.mission_elements.gen_so(400043, "cloaker_hide_so_4", Vector3(2107.505, 3637.819, -597.999), Rotation(0, 0, 0), optsCloaker_Hide_SpotSO_2),
	Eclipse.mission_elements.gen_so(400044, "cloaker_hide_so_5", Vector3(3105, 3341, -599.992), Rotation(0, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(400045, "cloaker_hide_so_6", Vector3(3640, 2902, -800), Rotation(90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(400046, "cloaker_hide_so_7", Vector3(788, 1177, -800), Rotation(0, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(400047, "cloaker_hide_so_8", Vector3(2288.643, 2346.459, -799.999), Rotation(-178, 0, 0), optsCloaker_Hide_SpotSO_3),
	-- cloakers
	Eclipse.mission_elements.gen_dummy(400048, "cloaker_spawn_1", Vector3(2814, -24, -495.660), Rotation(-180, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(400049, "cloaker_spawn_2", Vector3(783, -24, -495.660), Rotation(-180, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(400050, "cloaker_spawn_3", Vector3(-269, 94, -409.296), Rotation(-90, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(400051, "cloaker_spawn_4", Vector3(-250, 3122, -409.296), Rotation(-90, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(400052, "cloaker_spawn_5", Vector3(2369.043, 5148.957, -600), Rotation(-135, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(400053, "cloaker_spawn_6", Vector3(2333, 3712, 0), Rotation(90, 0, 0), optsBesiegeDummyCloaker_2),
	-- spawngroups
	Eclipse.mission_elements.gen_spawngroup(400054, "mad_cloaker_spawngroup_01", { 400048 }, 0),
	Eclipse.mission_elements.gen_spawngroup(400055, "mad_cloaker_spawngroup_02", { 400049 }, 0),
	Eclipse.mission_elements.gen_spawngroup(400056, "mad_cloaker_spawngroup_03", { 400050 }, 0),
	Eclipse.mission_elements.gen_spawngroup(400057, "mad_cloaker_spawngroup_04", { 400051 }, 0),
	Eclipse.mission_elements.gen_spawngroup(400058, "mad_cloaker_spawngroup_05", { 400052 }, 0),
	Eclipse.mission_elements.gen_spawngroup(400059, "mad_cloaker_spawngroup_06", { 400053 }, 0),
	-- the whole system that does the thing
	Eclipse.mission_elements.gen_preferedadd(400060, "mad_cloaker_spawns", optsPreferedCloakerAdd1),
	Eclipse.mission_elements.gen_sogroup(400061, "mad_cloaker_hide_group", hide_so_search_pos, Rotation(0, 0, 0), optsCloakerHideGroup),
	Eclipse.mission_elements.gen_missionscript(400062, "mad_cloaker_spawn_global", optsAddCloakerHideGroup),
	Eclipse.mission_elements.gen_preferedremove(400063, "mad_cloaker_preferedremove", optsPreferedRemove1),
}

return M
