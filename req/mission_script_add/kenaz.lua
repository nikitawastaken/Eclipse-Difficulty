---@module Golden Grin Casino
local M = {}

local get_difficulty_specific_value = Eclipse.utils.get_difficulty_specific_value

local get_hiding_cloaker_so_opts = Eclipse.utils.get_hiding_cloaker_so_opts

local normal_and_above, overkill_and_above = Eclipse.utils.diff_threshold()

local scripted_enemy = Eclipse.scripted_enemy
local diff_i = Eclipse.utils.difficulty_index()
local diff_i_no_easy = Eclipse.utils.difficulty_index_no_easy()
local normal, hard, eclipse = Eclipse.utils.diff_groups()
local diff_i = Eclipse.utils.difficulty_index()
local is_eclipse = Eclipse.utils.is_eclipse()
local is_pro_job = Eclipse.utils.is_pro_job()
local is_eclipse_pro = Eclipse.utils.is_eclipse_pro()
local sniper_amount = normal and 2 or hard and 3 or 4
local snipers_respawn = (is_eclipse and 120 or 180) - (is_pro_job and 30 or 0)

local cloaker_vault_amount = 2
local cloaker_vault_amount_random = is_pro_job and 1 or 0

local cloakers_in_the_vault_chance = 0.4 + (is_pro_job and 0.2 or 0)
if is_eclipse then
    cloakers_in_the_vault_chance = 1
end

local cloakers_in_the_vault = math.random() <= cloakers_in_the_vault_chance

local dozers_in_the_vault_chance = 0.75
if is_eclipse_pro then
    dozers_in_the_vault_chance = 1
end

local dozers_in_the_vault = math.random() <= dozers_in_the_vault_chance 

local random_dozers = {
	scripted_enemy.bulldozer_1,
	scripted_enemy.bulldozer_2,
}
local random_elite_dozers = {
	scripted_enemy.elite_bulldozer_1,
	scripted_enemy.elite_bulldozer_2,
}
local bulldozers = is_eclipse_pro and random_elite_dozers or random_dozers
local specials = {
	[scripted_enemy.taser_1] = 3,
	[scripted_enemy.medic_1] = 2,
	[scripted_enemy.cloaker] = 1,
}

local chopper_delay = 300 - (diff_i_no_easy * 15) - (is_pro_job and 45 or 0)

local optsBesiegeDummyCloaker_1 = {
	trigger_times = 0,
	enemy = scripted_enemy.cloaker,
	participate_to_group_ai = true,
	spawn_action = "e_sp_clk_3_5m_dwn_vent_var2",
	enabled = true,
}
local optsBesiegeDummyCloaker_2 = {
	trigger_times = 0,
	enemy = scripted_enemy.cloaker,
	participate_to_group_ai = true,
	spawn_action = "e_sp_clk_jump_dwn_5m_heli_l",
	enabled = true,
}
local optsBesiegeDummyCloaker_3 = {
	trigger_times = 0,
	enemy = scripted_enemy.cloaker,
	participate_to_group_ai = true,
	spawn_action = "e_sp_fwd_5m_down_5m_swing",
	enabled = true,
}
local optsBesiegeDummyCloaker_4 = {
	trigger_times = 0,
	enemy = scripted_enemy.cloaker,
	participate_to_group_ai = true,
	spawn_action = "e_sp_over_3m_fwd_2m_roll",
	enabled = true,
}
local optsPreferedCloakerAdd1 = {
	spawn_groups = { 500048, 500049, 500050, 500051, 500052, 500053, 500054, 500055, 500056, 500057, 500058, 500059, 500060, 500061, 500062, 500063 },
	on_executed = {
		{ id = 500065, delay = 0 },
	},
	enabled = true,
}
local optsAddCloakerHideGroup = {
	enabled = true,
	on_executed = {
		{ id = 500064, delay = 0 },
	},
}
local optsCloakerHideGroup = {
	followup_elements = {
		500000,
		500001,
		500002,
		500003,
		500004,
		500005,
		500006,
		500007,
		500008,
		500009,
		500010,
		500011,
		500012,
		500013,
		500014,
		500015,
		500016,
		500017,
		500018,
		500019,
		500020,
		500021,
		500022,
		500023,
		500024,
		500025,
		500026,
		500027,
		500028,
		500029,
		500030,
		500031,
	},
}
local optsAssaultStarted = {
	enabled = true,
	global_event = "start_assault",
	trigger_times = 1,
	on_executed = {
		{ id = 500066, delay = 0 },
	},
}

local optsHuntSO = {
	SO_access = tostring(128 + 1024 + 2048 + 4096 + 8192),
	path_style = "none",
	scan = true,
	use_instigator = true,
	interval = 2,
	so_action = "AI_hunt",
}

local optsSWAT_heli = {
	enemy = scripted_enemy.heavy_swat_2,
	spawn_action = "e_sp_down_16m_right",
	on_executed = { { id = 400050, delay = 0 } },
	enabled = true,
}
local optsSpecial_heli = {
	enemy_table = specials,
	spawn_action = "e_sp_down_16m_right",
	on_executed = { { id = 400050, delay = 0 } },
	enabled = true,
}
local optsDozer_heli = {
	enemy_table = bulldozers,
	spawn_action = "e_sp_down_16m_right",
	on_executed = { { id = 400050, delay = 0 } },
	enabled = true,
}

local optsSWATChopper_intro = {
	enabled = true,
	trigger_list = {
		{ id = 1, name = "run_sequence", notify_unit_id = 100000, notify_unit_sequence = "swat_night", time = 0 },
		{ id = 2, name = "run_sequence", notify_unit_id = 100000, notify_unit_sequence = "heli_street_fifth_flyin", time = 0 },
	},
	on_executed = {
		{ id = 400046, delay = 20 },
		{ id = 400051, delay = 0 },
	},
}

local optsSWATChopper_deploy = {
	enabled = true,
	trigger_list = {
		{ id = 1, name = "run_sequence", notify_unit_id = 100000, notify_unit_sequence = "open_door_left", time = 0 },
		{ id = 2, name = "run_sequence", notify_unit_id = 100000, notify_unit_sequence = "open_door_right", time = 0 },
	},
	on_executed = {
		{ id = 400040, delay = 2 },
		{ id = 400041, delay = 2.5 },
		{ id = 400042, delay = 3 },
		{ id = 400043, delay = 3.5 },
		{ id = 400047, delay = 20 },
	},
}

local optsSWATChopper_leave = {
	enabled = true,
	trigger_list = {
		{ id = 1, name = "run_sequence", notify_unit_id = 100000, notify_unit_sequence = "close_door_left", time = 0 },
		{ id = 2, name = "run_sequence", notify_unit_id = 100000, notify_unit_sequence = "close_door_right", time = 0 },
		{ id = 3, name = "run_sequence", notify_unit_id = 100000, notify_unit_sequence = "heli_street_fifth_flyout", time = 3 },
	},
	on_executed = {
		{ id = 400048, delay = 18 },
	},
}

local optsSWATChopper_hide_loop = {
	enabled = true,
	trigger_list = {
		{ id = 1, name = "run_sequence", notify_unit_id = 100000, notify_unit_sequence = "hidden", time = 0 },
	},
	on_executed = {
		{ id = 400045, delay = 300, delay_rand = chopper_delay },
	},
}

local optsspawnswatchopper = {
	on_executed = {
		{ id = 400045, delay = 0 },
	},
	trigger_times = 1,
	enabled = diff_i >= 4 and true or false,
}

local optsSniper_1 = {
	enemy = scripted_enemy.sniper,
	spawn_action = "e_sp_clk_3_5m_dwn_vent_var2",
	on_executed = {
		{ id = 400005, delay = 0 },
	},
	enabled = true,
}
local optsSniper_2 = {
	enemy = scripted_enemy.sniper,
	spawn_action = "e_sp_clk_3_5m_dwn_vent_var2",
	on_executed = {
		{ id = 400006, delay = 0 },
	},
	enabled = true,
}
local optsSniper_3 = {
	enemy = scripted_enemy.sniper,
	spawn_action = "e_sp_clk_3_5m_dwn_vent_var2",
	on_executed = {
		{ id = 400008, delay = 0 },
	},
	enabled = true,
}
local optsSniper_4 = {
	enemy = scripted_enemy.sniper,
	spawn_action = "e_sp_clk_3_5m_dwn_vent_var2",
	on_executed = {
		{ id = 400007, delay = 0 },
	},
	enabled = true,
}
local optsSniper_5 = {
	enemy = scripted_enemy.sniper,
	spawn_action = "e_sp_dwn_5m",
	on_executed = {
		{ id = 400009, delay = 0 },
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
local optsSniper_3_1SO = {
	scan = true,
	align_position = true,
	needs_pos_rsrv = true,
	align_rotation = true,
	use_instigator = true,
	interval = 2,
	so_action = "AI_sniper",
	on_executed = {
		{ id = 400035, delay = 20 },
	},
}
local optsSniper_3_2SO = {
	scan = true,
	align_position = true,
	needs_pos_rsrv = true,
	align_rotation = true,
	use_instigator = true,
	interval = 2,
	so_action = "AI_sniper",
	on_executed = {
		{ id = 400007, delay = 20 },
	},
}
local optsSniper_4_1SO = {
	scan = true,
	align_position = true,
	needs_pos_rsrv = true,
	align_rotation = true,
	use_instigator = true,
	interval = 2,
	so_action = "AI_sniper",
	on_executed = {
		{ id = 400036, delay = 20 },
	},
}
local optsSniper_4_2SO = {
	scan = true,
	align_position = true,
	needs_pos_rsrv = true,
	align_rotation = true,
	use_instigator = true,
	interval = 2,
	so_action = "AI_sniper",
	on_executed = {
		{ id = 400008, delay = 20 },
	},
}
local disable_sniper_mission_script = {
	enabled = true,
	toggle = "off",
	elements = {
		400010,
	},
}
local enable_sniper_mission_script = {
	enabled = true,
	set_trigger_times = 1,
	elements = {
		400010,
	},
}
local optsdisable_sniper_1 = {
	enabled = true,
	toggle = "off",
	elements = {
		400000,
	},
}
local optsdisable_sniper_2 = {
	enabled = true,
	toggle = "off",
	elements = {
		400001,
	},
}
local optsdisable_sniper_3 = {
	enabled = true,
	toggle = "off",
	elements = {
		400002,
	},
}
local optsdisable_sniper_4 = {
	enabled = true,
	toggle = "off",
	elements = {
		400003,
	},
}
local optsdisable_sniper_5 = {
	enabled = true,
	toggle = "off",
	elements = {
		400004,
	},
}
local optsenable_sniper_1 = {
	enabled = true,
	elements = {
		400000,
	},
}
local optsenable_sniper_2 = {
	enabled = true,
	elements = {
		400001,
	},
}
local optsenable_sniper_3 = {
	enabled = true,
	elements = {
		400002,
	},
}
local optsenable_sniper_4 = {
	enabled = true,
	elements = {
		400003,
	},
}
local otpsenable_sniper_5 = {
	enabled = true,
	elements = {
		400004,
	},
}

local optssniperdied_1 = {
	on_executed = {
		{ id = 400011, delay = 1 },
		{ id = 400010, delay = snipers_respawn },
		{ id = 400032, delay = 0 },
	},
	elements = {
		400000,
	},
	event = "death",
}
local optssniperdied_2 = {
	on_executed = {
		{ id = 400012, delay = 1 },
		{ id = 400010, delay = snipers_respawn },
		{ id = 400032, delay = 0 },
	},
	elements = {
		400001,
	},
	event = "death",
}
local optssniperdied_3 = {
	on_executed = {
		{ id = 400013, delay = 1 },
		{ id = 400010, delay = snipers_respawn },
		{ id = 400032, delay = 0 },
	},
	elements = {
		400002,
	},
	event = "death",
}
local optssniperdied_4 = {
	on_executed = {
		{ id = 400014, delay = 1 },
		{ id = 400010, delay = snipers_respawn },
		{ id = 400032, delay = 0 },
	},
	elements = {
		400003,
	},
	event = "death",
}
local optssniperdied_5 = {
	on_executed = {
		{ id = 400015, delay = 1 },
		{ id = 400010, delay = snipers_respawn },
		{ id = 400032, delay = 0 },
	},
	elements = {
		400004,
	},
	event = "death",
}
local optssniperspawned_1 = {
	on_executed = {
		{ id = 400016, delay = 1 }, -- apperantly they are broken if it's set to 0
		{ id = 400031, delay = 0 },
	},
	elements = {
		400000,
	},
}
local optssniperspawned_2 = {
	on_executed = {
		{ id = 400017, delay = 1 },
		{ id = 400031, delay = 0 },
	},
	elements = {
		400001,
	},
}
local optssniperspawned_3 = {
	on_executed = {
		{ id = 400018, delay = 1 },
		{ id = 400031, delay = 0 },
	},
	elements = {
		400002,
	},
}
local optssniperspawned_4 = {
	on_executed = {
		{ id = 400019, delay = 1 },
		{ id = 400031, delay = 0 },
	},
	elements = {
		400003,
	},
}
local optssniperspawned_5 = {
	on_executed = {
		{ id = 400020, delay = 1 },
		{ id = 400031, delay = 0 },
	},
	elements = {
		400004,
	},
}
local spawn_random_snipers = {
	amount = sniper_amount,
	trigger_times = 1,
	on_executed = {
		{ id = 400000, delay = 0 },
		{ id = 400001, delay = 0 },
		{ id = 400002, delay = 0 },
		{ id = 400003, delay = 0 },
		{ id = 400004, delay = 0 },
	},
}
local spawn_snipers_global = {
	enabled = true,
	trigger_times = 1,
	on_executed = {
		{ id = 400010, delay = 0 },
		{ id = 400033, delay = 0 },
	},
}
local Bain_sendsnipers = {
	dialogue = "play_pln_gen_snip_06",
}

local Bain_chopperinbound = {
	dialogue = "Play_pln_heli_01",
}
local optsDifficultyAddend01 = {
	trigger_times = 1,
	difficulty_addends = {
		{
			amount = 0.25,
			delay = 0,
			time = 90,
			time_mul = get_difficulty_specific_value({ 1.2, 1.1, 1, 0.9, 0.8 }),
			time_balance_mul = { 2, 1.5, 1, 1 },
		},
	},
	enabled = true,
}

local optsCloaker_Hide_Vault_SO_1 = {
	SO_access = "1024",
	scan = true,
	align_position = true,
	needs_pos_rsrv = true,
	align_rotation = true,
	use_instigator = true,
	interrupt_dis = 7,
	interrupt_dmg = 0,
	interval = 2,
	so_action = "e_so_hide_ledge_enter",
}
local optsCloaker_Hide_Vault_SO_2 = {
	SO_access = "1024",
	scan = true,
	align_position = true,
	needs_pos_rsrv = true,
	align_rotation = true,
	use_instigator = true,
	interrupt_dis = 7,
	interrupt_dmg = 0,
	interval = 2,
	so_action = "e_so_hide_under_car_enter",
}
local optsCloaker_Hide_Vault_SO_3 = {
	SO_access = "1024",
	scan = true,
	align_position = true,
	needs_pos_rsrv = true,
	align_rotation = true,
	use_instigator = true,
	interrupt_dis = 7,
	interrupt_dmg = 0,
	interval = 2,
	so_action = "e_so_sneak_wait_crh_var3",
}

local optsCloaker_1 = {
	enemy = scripted_enemy.cloaker,
	participate_to_group_ai = true,
	on_executed = { { id = 400064, delay = 0 } },
	enabled = true,
}
local optsCloaker_2 = {
	enemy = scripted_enemy.cloaker,
	participate_to_group_ai = true,
	on_executed = { { id = 400065, delay = 0 } },
	enabled = true,
}
local optsCloaker_3 = {
	enemy = scripted_enemy.cloaker,
	participate_to_group_ai = true,
	on_executed = { { id = 400066, delay = 0 } },
	enabled = true,
}
local optsCloaker_4 = {
	enemy = scripted_enemy.cloaker,
	participate_to_group_ai = true,
	on_executed = { { id = 400067, delay = 0 } },
	enabled = true,
}
local optsSpawnVaultCloakers = {
	on_executed = {
		{ id = 400068, delay = 0 },
	},
	enabled = normal_and_above and cloakers_in_the_vault,
}
local spawn_random_cloakers = {
	amount = cloaker_vault_amount,
	amount_random = cloaker_vault_amount_random,
	on_executed = {
		{ id = 400060, delay = 0 },
		{ id = 400061, delay = 0 },
		{ id = 400062, delay = 0 },
		{ id = 400063, delay = 0 },
	},
}

local optsDozer_vault_1 = {
	enemy_table = bulldozers,
	on_executed = { { id = 400072, delay = 0 } },
	enabled = true,
}
local optsDozer_vault_2 = {
	enemy_table = bulldozers,
	on_executed = { { id = 400073, delay = 0 } },
	enabled = true,
}
local optsDozerSniper_SO = {
	SO_access = "4096",
	scan = true,
	align_position = true,
	needs_pos_rsrv = true,
	align_rotation = true,
	use_instigator = true,
	interval = 2,
	so_action = "AI_sniper",
}

local optsSpawnVaultDozers = {
	on_executed = {
		{ id = 400070, delay = 0 },
		{ id = 400071, delay = 0 },
	},
	enabled = overkill_and_above and dozers_in_the_vault,
}

local optsSpawnVaultAmbush = {
	on_executed = {
		{ id = 400069, delay = 0 },
		{ id = 400074, delay = 0 },
	},
	enabled = true,
}

-- Hiding Cloaker SOs are funny
local hide_so_search_pos = Vector3(0, -712, -147.500)
local optsCloaker_Hide_SpotSO_1 = get_hiding_cloaker_so_opts("e_so_hide_under_car_enter", hide_so_search_pos)
local optsCloaker_Hide_SpotSO_2 = get_hiding_cloaker_so_opts("e_so_sneak_wait_stand", hide_so_search_pos)
local optsCloaker_Hide_SpotSO_3 = get_hiding_cloaker_so_opts("e_so_sneak_wait_crh_var3", hide_so_search_pos)

M.elements = {
	-- snipers in the interior
	Eclipse.mission_elements.gen_dummy(400000, "sniper_1", Vector3(1423, 2448, 598), Rotation(180, 0, 0), optsSniper_1),
	Eclipse.mission_elements.gen_dummy(400001, "sniper_2", Vector3(-1383, 2448, 598), Rotation(180, 0, 0), optsSniper_2),
	Eclipse.mission_elements.gen_dummy(400002, "sniper_3", Vector3(-1383.001, -6840, 699), Rotation(0, 0, 0), optsSniper_3),
	Eclipse.mission_elements.gen_dummy(400003, "sniper_4", Vector3(1427.999, -6840, 699), Rotation(0, 0, 0), optsSniper_4),
	Eclipse.mission_elements.gen_dummy(400004, "sniper_5", Vector3(-1869, -1887, 602.500), Rotation(-90, 0, 0), optsSniper_5),
	Eclipse.mission_elements.gen_so(400005, "sniper_spot_so_1", Vector3(907.007, -670.306, 600), Rotation(160, 0, 0), optsSniper_SO),
	Eclipse.mission_elements.gen_so(400006, "sniper_spot_so_2", Vector3(-1005, -942, 602.500), Rotation(-130, -0, 0), optsSniper_SO),
	Eclipse.mission_elements.gen_so(400007, "sniper_spot_so_3_1", Vector3(1069, -3349, 602.500), Rotation(51, 0, 0), optsSniper_3_1SO),
	Eclipse.mission_elements.gen_so(400035, "sniper_spot_so_3_2", Vector3(392.921, -3504.528, 307.501), Rotation(0, 0, 0), optsSniper_3_2SO),
	Eclipse.mission_elements.gen_so(400008, "sniper_spot_so_4_1", Vector3(-1018, -3197, 602.500), Rotation(-52, 0, 0), optsSniper_4_1SO),
	Eclipse.mission_elements.gen_so(400036, "sniper_spot_so_4_2", Vector3(-339, -3495.679, 312.449), Rotation(-8, 0, 0), optsSniper_4_2SO),
	Eclipse.mission_elements.gen_so(400009, "sniper_spot_so_5", Vector3(-613, -2409, 502.708), Rotation(-90, 0, 0), optsSniper_SO),

	-- sniper spawn stuff
	Eclipse.mission_elements.gen_element_random(400010, "bfd_sniper_event_random_loop", spawn_random_snipers),
	Eclipse.mission_elements.gen_toggleelement(400011, "enable_sniper_1", optsenable_sniper_1),
	Eclipse.mission_elements.gen_toggleelement(400012, "enable_sniper_2", optsenable_sniper_2),
	Eclipse.mission_elements.gen_toggleelement(400013, "enable_sniper_3", optsenable_sniper_3),
	Eclipse.mission_elements.gen_toggleelement(400014, "enable_sniper_4", optsenable_sniper_4),
	Eclipse.mission_elements.gen_toggleelement(400015, "enable_sniper_5", optsenable_sniper_5),
	Eclipse.mission_elements.gen_toggleelement(400016, "disable_sniper_1", optsdisable_sniper_1),
	Eclipse.mission_elements.gen_toggleelement(400017, "disable_sniper_2", optsdisable_sniper_2),
	Eclipse.mission_elements.gen_toggleelement(400018, "disable_sniper_3", optsdisable_sniper_3),
	Eclipse.mission_elements.gen_toggleelement(400019, "disable_sniper_4", optsdisable_sniper_4),
	Eclipse.mission_elements.gen_toggleelement(400020, "disable_sniper_5", optsdisable_sniper_5),
	Eclipse.mission_elements.gen_dummytrigger(400021, "sniper_spawned_1", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperspawned_1),
	Eclipse.mission_elements.gen_dummytrigger(400022, "sniper_spawned_2", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperspawned_2),
	Eclipse.mission_elements.gen_dummytrigger(400023, "sniper_spawned_3", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperspawned_3),
	Eclipse.mission_elements.gen_dummytrigger(400024, "sniper_spawned_4", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperspawned_4),
	Eclipse.mission_elements.gen_dummytrigger(400025, "sniper_spawned_5", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperspawned_5),
	Eclipse.mission_elements.gen_dummytrigger(400026, "sniper_died_1", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperdied_1),
	Eclipse.mission_elements.gen_dummytrigger(400027, "sniper_died_2", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperdied_2),
	Eclipse.mission_elements.gen_dummytrigger(400028, "sniper_died_3", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperdied_3),
	Eclipse.mission_elements.gen_dummytrigger(400029, "sniper_died_4", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperdied_4),
	Eclipse.mission_elements.gen_dummytrigger(400030, "sniper_died_5", Vector3(0, 0, 0), Rotation(0, 0, 0), optssniperdied_5),
	Eclipse.mission_elements.gen_toggleelement(400031, "disable_random_snipers", disable_sniper_mission_script),
	Eclipse.mission_elements.gen_toggleelement(400032, "enable_random_snipers", enable_sniper_mission_script),
	Eclipse.mission_elements.gen_dialogue(400033, "they_sending_snipers", Bain_sendsnipers),
	Eclipse.mission_elements.gen_missionscript(400034, "bfd_snipers_event_global", spawn_snipers_global),

	-- swat chopper
	Eclipse.mission_elements.gen_dummy(400040, "swat_heli_1", Vector3(-85, -2517, -147.500), Rotation(0, 0, 0), optsSpecial_heli),
	Eclipse.mission_elements.gen_dummy(400041, "swat_heli_2", Vector3(-10, -2517, -147.500), Rotation(0, 0, 0), optsSpecial_heli),
	Eclipse.mission_elements.gen_dummy(400042, "swat_heli_3", Vector3(-89, -2345, -147.500), Rotation(-180, 0, 0), optsSWAT_heli),
	Eclipse.mission_elements.gen_dummy(400043, "swat_heli_4", Vector3(-10, -2345, -147.500), Rotation(-180, 0, 0), optsSWAT_heli),
	Eclipse.mission_elements.gen_object_editor(400045, "swat_heli_sequence_intro", Vector3(0, 0, 0), Rotation(0, 0, 0), optsSWATChopper_intro),
	Eclipse.mission_elements.gen_object_editor(400046, "swat_heli_sequence_deploy", Vector3(0, 0, 0), Rotation(0, 0, 0), optsSWATChopper_deploy),
	Eclipse.mission_elements.gen_object_editor(400047, "swat_heli_sequence_leave", Vector3(0, 0, 0), Rotation(0, 0, 0), optsSWATChopper_leave),
	Eclipse.mission_elements.gen_object_editor(400048, "swat_heli_sequence_hide_and_loop", Vector3(0, 0, 0), Rotation(0, 0, 0), optsSWATChopper_hide_loop),
	Eclipse.mission_elements.gen_missionscript(400049, "swat_heli_event", optsspawnswatchopper),

	Eclipse.mission_elements.gen_so(400050, "hunt_so", Vector3(0, 0, 0), Rotation(0, 0, 0), optsHuntSO),
	Eclipse.mission_elements.gen_dialogue(400051, "chopper_inbound", Bain_chopperinbound),

	Eclipse.mission_elements.gen_difficulty(400052, "kenaz_difficulty_addend01", Vector3(0, 0, 0), Rotation(0, 0, 0), optsDifficultyAddend01),
	Eclipse.mission_elements.gen_difficulty(400053, "kenaz_difficulty_addend02", Vector3(0, 0, 0), Rotation(0, 0, 0), optsDifficultyAddend01),
	Eclipse.mission_elements.gen_difficulty(400054, "kenaz_difficulty_addend03", Vector3(0, 0, 0), Rotation(0, 0, 0), optsDifficultyAddend01),
	
	-- New Cloakers and their hiding spots
	-- hiding spots
	Eclipse.mission_elements.gen_so(500000, "cloaker_hide_so_1", Vector3(1675, 302, 602.500), Rotation(90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500001, "cloaker_hide_so_2", Vector3(1913, -1200, 0), Rotation(-90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500002, "cloaker_hide_so_3", Vector3(-1923, -1229, 0), Rotation(90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500003, "cloaker_hide_so_4", Vector3(-1518, 2156, 100), Rotation(0, 0, 0), optsCloaker_Hide_SpotSO_2),
	Eclipse.mission_elements.gen_so(500004, "cloaker_hide_so_5", Vector3(-131.007, 2100.861, 100), Rotation(-151, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500005, "cloaker_hide_so_6", Vector3(1977, 952, 100), Rotation(0, 0, 0), optsCloaker_Hide_SpotSO_2),
	Eclipse.mission_elements.gen_so(500006, "cloaker_hide_so_7", Vector3(1250.701, 1854.805, 100), Rotation(-90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500007, "cloaker_hide_so_8", Vector3(-291.300, -1043.194, -897), Rotation(-90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500008, "cloaker_hide_so_9", Vector3(-1256, 93, 0), Rotation(-90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500009, "cloaker_hide_so_10", Vector3(-1924, 53, 0), Rotation(-90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500010, "cloaker_hide_so_11", Vector3(-1724, 252, 602.500), Rotation(-90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500011, "cloaker_hide_so_12", Vector3(-309, -3595, 312.499), Rotation(180, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500012, "cloaker_hide_so_13", Vector3(340, -3813, 312.499), Rotation(0, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500013, "cloaker_hide_so_14", Vector3(1670, -765, 602.500), Rotation(0, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500014, "cloaker_hide_so_15", Vector3(1649, -3451, 602.500), Rotation(0, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500015, "cloaker_hide_so_16", Vector3(-1145, -1288, 602.500), Rotation(180, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500016, "cloaker_hide_so_17", Vector3(1625, -3438, 2.500), Rotation(0, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500017, "cloaker_hide_so_18", Vector3(1662, -2096, 2.500), Rotation(0, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500018, "cloaker_hide_so_19", Vector3(-1596, -3390, 2.500), Rotation(180, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500019, "cloaker_hide_so_20", Vector3(-1596, -3370, 602.500), Rotation(180, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500020, "cloaker_hide_so_21", Vector3(239, -176, -708.500), Rotation(90, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500021, "cloaker_hide_so_22", Vector3(2870, -274, 302.500), Rotation(90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500022, "cloaker_hide_so_23", Vector3(-2786, 530, 302.500), Rotation(-90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500023, "cloaker_hide_so_24", Vector3(-1701.741, 995.667, 606.275), Rotation(-90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500024, "cloaker_hide_so_25", Vector3(-298, 2135, 702.495), Rotation(180, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500025, "cloaker_hide_so_26", Vector3(360.994, -6518, 802.495), Rotation(0, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500026, "cloaker_hide_so_27", Vector3(1761.996, -5374, 705.495), Rotation(90, 0, 0), optsCloaker_Hide_SpotSO_3),
	Eclipse.mission_elements.gen_so(500027, "cloaker_hide_so_28", Vector3(-1076.183, -2515.391, 9.499), Rotation(12, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500028, "cloaker_hide_so_29", Vector3(-224.631, -3004, -138.501), Rotation(90, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500029, "cloaker_hide_so_30", Vector3(-252.630, -2052, -138.501), Rotation(90, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500030, "cloaker_hide_so_31", Vector3(-424.628, 986, -138.501), Rotation(180, 0, 0), optsCloaker_Hide_SpotSO_1),
	Eclipse.mission_elements.gen_so(500031, "cloaker_hide_so_32", Vector3(121, -3840, 2.500), Rotation(-20, 0, 0), optsCloaker_Hide_SpotSO_3),
	-- cloakers
	Eclipse.mission_elements.gen_dummy(500032, "cloaker_spawn_1", Vector3(3087, 196, 2), Rotation(90, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(500033, "cloaker_spawn_2", Vector3(2882, 895, 101), Rotation(90, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(500034, "cloaker_spawn_3", Vector3(2280, 1523, 101), Rotation(90, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(500035, "cloaker_spawn_4", Vector3(-2237, 1522, 101), Rotation(-90, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(500036, "cloaker_spawn_5", Vector3(-2816, 899, 101), Rotation(-90, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(500037, "cloaker_spawn_6", Vector3(-3043, 200, 0), Rotation(-90, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(500038, "cloaker_spawn_7", Vector3(1423, 2448, 598), Rotation(180, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(500039, "cloaker_spawn_8", Vector3(-1383, 2448, 598), Rotation(180, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(500040, "cloaker_spawn_9", Vector3(-1383.001, -6840, 699), Rotation(0, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(500041, "cloaker_spawn_10", Vector3(1427.999, -6840, 699), Rotation(0, 0, 0), optsBesiegeDummyCloaker_1),
	Eclipse.mission_elements.gen_dummy(500042, "cloaker_spawn_11", Vector3(3125, -1307, 602.500), Rotation(-180, 0, 0), optsBesiegeDummyCloaker_2),
	Eclipse.mission_elements.gen_dummy(500043, "cloaker_spawn_12", Vector3(2350, -3845, 602.500), Rotation(90, 0, 0), optsBesiegeDummyCloaker_3),
	Eclipse.mission_elements.gen_dummy(500044, "cloaker_spawn_13", Vector3(-2432.085, -1336.069, 602.500), Rotation(-90, 0, 0), optsBesiegeDummyCloaker_3),
	Eclipse.mission_elements.gen_dummy(500045, "cloaker_spawn_14", Vector3(-4910, -1581, 0), Rotation(-180, 0, 0), optsBesiegeDummyCloaker_4),
	Eclipse.mission_elements.gen_dummy(500046, "cloaker_spawn_15", Vector3(-4125, -5812, 0), Rotation(0, 0, 0), optsBesiegeDummyCloaker_4),
	Eclipse.mission_elements.gen_dummy(500047, "cloaker_spawn_16", Vector3(3340, -4788, 0), Rotation(0, 0, 0), optsBesiegeDummyCloaker_4),
	-- spawngroups
	Eclipse.mission_elements.gen_spawngroup(500048, "kenaz_cloaker_spawngroup_01", { 500032 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500049, "kenaz_cloaker_spawngroup_02", { 500033 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500050, "kenaz_cloaker_spawngroup_03", { 500034 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500051, "kenaz_cloaker_spawngroup_04", { 500035 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500052, "kenaz_cloaker_spawngroup_05", { 500036 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500053, "kenaz_cloaker_spawngroup_06", { 500037 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500054, "kenaz_cloaker_spawngroup_07", { 500038 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500055, "kenaz_cloaker_spawngroup_08", { 500039 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500056, "kenaz_cloaker_spawngroup_09", { 500040 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500057, "kenaz_cloaker_spawngroup_10", { 500041 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500058, "kenaz_cloaker_spawngroup_11", { 500042 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500059, "kenaz_cloaker_spawngroup_12", { 500043 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500060, "kenaz_cloaker_spawngroup_13", { 500044 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500061, "kenaz_cloaker_spawngroup_14", { 500045 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500062, "kenaz_cloaker_spawngroup_15", { 500046 }, 0),
	Eclipse.mission_elements.gen_spawngroup(500063, "kenaz_cloaker_spawngroup_16", { 500047 }, 0),
	-- the whole system that does the thing
	Eclipse.mission_elements.gen_preferedadd(500064, "kenaz_cloaker_spawns", optsPreferedCloakerAdd1),
	Eclipse.mission_elements.gen_sogroup(500065, "kenaz_cloaker_hide_group", hide_so_search_pos, Rotation(0, 0, 0), optsCloakerHideGroup),
	Eclipse.mission_elements.gen_missionscript(500066, "kenaz_cloaker_spawn_global", optsAddCloakerHideGroup),
	Eclipse.mission_elements.gen_global_event(500067, "kenaz_assault_start", Vector3(0, 0, 0), Rotation(0, 0, 0), optsAssaultStarted),
	
	-- vault ambush
	-- Cloakers
	Eclipse.mission_elements.gen_dummy(400060, "vault_cloaker_1", Vector3(14, -3269, -500), Rotation(-180, 0, 0), optsCloaker_1),
	Eclipse.mission_elements.gen_dummy(400061, "vault_cloaker_2", Vector3(278, -1721, -500), Rotation(-180, 0, 0), optsCloaker_2),
	Eclipse.mission_elements.gen_dummy(400062, "vault_cloaker_3", Vector3(-373, -3347, -900), Rotation(-90, 0, 0), optsCloaker_3),
	Eclipse.mission_elements.gen_dummy(400063, "vault_cloaker_4", Vector3(220, -2067, -900), Rotation(-180, 0, 0), optsCloaker_4),

	Eclipse.mission_elements.gen_so(400064, "vault_cloaker_hide_so_1", Vector3(30, -3274, -500), Rotation(-180, 0, 0), optsCloaker_Hide_Vault_SO_1),
	Eclipse.mission_elements.gen_so(400065, "vault_cloaker_hide_so_2", Vector3(280, -1763, -500), Rotation(-180, 0, 0), optsCloaker_Hide_Vault_SO_2),
	Eclipse.mission_elements.gen_so(400066, "vault_cloaker_hide_so_3", Vector3(-260, -3349, -900), Rotation(-90, 0, 0), optsCloaker_Hide_Vault_SO_3),
	Eclipse.mission_elements.gen_so(400067, "vault_cloaker_hide_so_4", Vector3(175, -2258, -900), Rotation(-90, 0, 0), optsCloaker_Hide_Vault_SO_3),

	Eclipse.mission_elements.gen_element_random(400068, "random_vault_cloakers", spawn_random_cloakers),
	Eclipse.mission_elements.gen_missionscript(400069, "spawn_vault_cloakers", optsSpawnVaultCloakers),
	
	-- bulldozers
	Eclipse.mission_elements.gen_dummy(400070, "vault_dozer_1", Vector3(-193, -2071, -900), Rotation(-90, 0, 0), optsDozer_vault_1),
	Eclipse.mission_elements.gen_dummy(400071, "vault_dozer_2", Vector3(-193, -1944, -900), Rotation(-90, 0, 0), optsDozer_vault_2),
	
	Eclipse.mission_elements.gen_so(400072, "vault_dozer_so_1", Vector3(-53, -2071, -900), Rotation(-90, 0, 0), optsDozerSniper_SO),
	Eclipse.mission_elements.gen_so(400073, "vault_dozer_so_2", Vector3(-53, -1944, -900), Rotation(-90, 0, 0), optsDozerSniper_SO),
	
	Eclipse.mission_elements.gen_missionscript(400074, "spawn_vault_dozers", optsSpawnVaultDozers),
	-- global
	Eclipse.mission_elements.gen_missionscript(400075, "spawn_vault_ambush", optsSpawnVaultAmbush),
}
return M
