---@module Drill Unit Overrides
local calc_team_ai_wgt = Eclipse.utils.calculate_team_ai_weight
local armadillo_drill = { -- Armored Transport Trucks in Transport heists
	drill = {
		{
			timer = 120,
			jam_times = 2,
			forbid_reenforce = true,
		},
	},
}
local evil_nightmare_safe = {
	drill = {
		{
			timer = 666, -- Dallas, my friend, the devil.
			forbid_reenforce = true,
			forbid_sabotage = true,
			disable_upgrades = true,
		},
	},
}
local security_door_solo_friendly = {
	drill = {
		{
			timer = 120,
			timer_init_balance_mul = {
				team_ai_balance_mul_weight = calc_team_ai_wgt(2),
				3 / 4,
				3 / 4,
				1,
				1,
			},
			jam_times = { 1, 2 },
		},
	},
}
local big_vault_door = {
	drill = {
		{
			timer = 90,
			timer_init_balance_mul = {
				team_ai_balance_mul_weight = calc_team_ai_wgt(2),
				2 / 3,
				2 / 3,
				1,
				1,
			},
			jam_times = 1,
			forbid_reenforce = true,
		},
	},
}
local firestarter_2_drill = {
	timer = 240,
}
local ranc_cage_door = {
	[100024] = {
		drill = {
			{
				timer_init_balance_mul = {
					team_ai_balance_mul_weight = calc_team_ai_wgt(2),
					2 / 3,
					2 / 3,
					1,
					1,
				},
				can_jam = false,
				forbid_reenforce = true,
			},
		},
	},
}
local teddy_moo_saw = {
	drill = {
		{
			timer = 180,
		},
	},
}
local chca_vault_saw = {
	timer_dt_balance_mul = {
		team_ai_balance_mul_weight = calc_team_ai_wgt(2),
		6 / 8,
		7 / 8,
		1,
		1,
	},
	jam_times = {
		is_balance_mul = true,
		team_ai_balance_mul_weight = calc_team_ai_wgt(2),
		{ 0, 1 },
		{ 1, 1 },
		{ 1, 2 },
		{ 2, 2 },
	},
}
local arena_security_hack = {
	[100041] = {
		timer = 120,
	},
}
local auc_apollonius_cutter = {
	[100000] = {
		timer_dt_balance_mul = {
			team_ai_balance_mul_weight = calc_team_ai_wgt(2),
			6 / 8,
			7 / 8,
			1,
			1,
		},
	},
}
local brb_saw = {
	[100068] = {
		timer = 180,
		jam_times = 1,
		can_jam = true,
	},
}
local crojob3_wagon_drill = {
	[100007] = {
		timer = 90,
		timer_init_balance_mul = {
			team_ai_balance_mul_weight = calc_team_ai_wgt(2),
			2 / 3,
			2 / 3,
			1,
			1,
		},
	},
}
local glace_prison_bus = {
	timer = 240,
	timer_dt_balance_mul = {
		team_ai_balance_mul_weight = calc_team_ai_wgt(2),
		6 / 8,
		7 / 8,
		1,
		1,
	},
	jam_times = {
		is_balance_mul = true,
		team_ai_balance_mul_weight = calc_team_ai_wgt(2),
		{ 1, 1 },
		{ 1, 2 },
		{ 2, 2 },
		{ 2, 3 },
	},
	can_jam = true,
}

local M = {
	--[[
	-- For testing, now serves as examples
	["branchbank"] = {
		-- Mission door (rear security office door)
		[104625] = {
			drill = {
				{
					disable_upgrades = true,
					timer = 69,
					jam_times = {
						is_balance_mul = true,
						team_ai_balance_mul_weight = 1,
						1,
						2,
						3,
						15,
					},
				},
			},
		},
		-- Mission door (front security office door)
		[100207] = {
			drill = {
				{
					disable_upgrades = true,
					timer = 96,
					jam_times = {
						is_balance_mul = true,
						{ 1, 2 },
						{ 1, 3 },
						{ 1, 3 },
						{ 6, 7 },
					},
				},
			},
		},
		-- Rear lance
		[104466] = {
			disable_upgrades = true,
			timer = 240,
			timer_init_balance_mul = {
				team_ai_balance_mul_weight = 0.5,
				0.25,
				0.5,
				0.75,
				1,
			},
			jam_times = 9,
		},
		-- Front lance
		[104674] = {
			disable_upgrades = true,
			timer = 420,
			timer_dt_balance_mul = {
				team_ai_balance_mul_weight = 0.5,
				0.25,
				0.5,
				0.75,
				1,
			},
			jam_times = {
				4,
				4,
			},
		},
	},
	]]
	["arena"] = {
		["are_security_room_001"] = arena_security_hack,
		["are_security_room_002"] = arena_security_hack,
		["are_security_room_003"] = arena_security_hack,
		["are_security_room_004"] = arena_security_hack,
	},
	["arm_cro"] = {
		[100006] = armadillo_drill,
		[100007] = armadillo_drill,
		[100021] = armadillo_drill,
		[100022] = armadillo_drill,
		[100023] = armadillo_drill,
		[100024] = armadillo_drill,
		[100025] = armadillo_drill,
		[100097] = armadillo_drill,
		[100100] = armadillo_drill,
		[100101] = armadillo_drill,
		[100226] = armadillo_drill,
		[100227] = armadillo_drill,
	},
	["arm_fac"] = {
		[100006] = armadillo_drill,
		[100007] = armadillo_drill,
		[100021] = armadillo_drill,
		[100022] = armadillo_drill,
		[100023] = armadillo_drill,
		[100024] = armadillo_drill,
		[100025] = armadillo_drill,
		[100097] = armadillo_drill,
		[100100] = armadillo_drill,
		[100101] = armadillo_drill,
		[100226] = armadillo_drill,
		[100227] = armadillo_drill,
	},
	["arm_hcm"] = {
		[100006] = armadillo_drill,
		[100007] = armadillo_drill,
		[100021] = armadillo_drill,
		[100022] = armadillo_drill,
		[100023] = armadillo_drill,
		[100024] = armadillo_drill,
		[100025] = armadillo_drill,
		[100097] = armadillo_drill,
		[100100] = armadillo_drill,
		[100101] = armadillo_drill,
		[100226] = armadillo_drill,
		[100227] = armadillo_drill,
	},
	["arm_par"] = {
		[100006] = armadillo_drill,
		[100007] = armadillo_drill,
		[100021] = armadillo_drill,
		[100022] = armadillo_drill,
		[100023] = armadillo_drill,
		[100024] = armadillo_drill,
		[100025] = armadillo_drill,
		[100097] = armadillo_drill,
		[100100] = armadillo_drill,
		[100101] = armadillo_drill,
		[100226] = armadillo_drill,
		[100227] = armadillo_drill,
	},
	["arm_und"] = {
		[100007] = armadillo_drill,
		[100021] = armadillo_drill,
		[100022] = armadillo_drill,
		[100023] = armadillo_drill,
		[100024] = armadillo_drill,
		[100025] = armadillo_drill,
		[100097] = armadillo_drill,
		[100100] = armadillo_drill,
	},
	["auc"] = {
		["auc_vault_ceiling_001"] = auc_apollonius_cutter,
		["auc_vault_ceiling_002"] = auc_apollonius_cutter,
		["auc_vault_ceiling_003"] = auc_apollonius_cutter,
	},
	["bex"] = {
		[("units/payday2/equipment/gen_interactable_lance_huge/gen_interactable_lance_huge"):key()] = {
			timer_dt_balance_mul = {
				team_ai_balance_mul_weight = calc_team_ai_wgt(2),
				8 / 10,
				9 / 10,
				1,
				1,
			},
			jam_times = {
				is_balance_mul = true,
				team_ai_balance_mul_weight = calc_team_ai_wgt(1),
				{ 2, 2 },
				{ 2, 3 },
				{ 3, 3 },
				{ 3, 4 },
			},
			forbid_sabotage = true,
		},
		[("units/payday2/equipment/gen_interactable_drill_small/gen_interactable_drill_small_no_jam"):key()] = {
			timer = 120,
		},
	},
	["big"] = {
		[("units/payday2/equipment/gen_interactable_lance_huge/gen_interactable_lance_huge"):key()] = {
			timer_dt_balance_mul = {
				team_ai_balance_mul_weight = calc_team_ai_wgt(2),
				8 / 10,
				9 / 10,
				1,
				1,
			},
			jam_times = {
				is_balance_mul = true,
				team_ai_balance_mul_weight = calc_team_ai_wgt(1),
				{ 2, 2 },
				{ 2, 3 },
				{ 3, 3 },
				{ 3, 4 },
			},
			forbid_sabotage = true,
		},
		[101490] = security_door_solo_friendly, -- Steel security doors
		[102834] = security_door_solo_friendly,
		[103009] = security_door_solo_friendly,
		[104582] = security_door_solo_friendly,
		[104584] = security_door_solo_friendly,
		[104585] = security_door_solo_friendly,
		[100331] = security_door_solo_friendly,
		[103322] = security_door_solo_friendly,
		[105317] = security_door_solo_friendly,
		[106336] = security_door_solo_friendly,
		[103891] = big_vault_door, -- Gates inside the vault
		[102905] = big_vault_door,
		[103298] = big_vault_door,
		[103351] = big_vault_door,
		[103340] = big_vault_door,
		[103637] = big_vault_door,
		[104082] = big_vault_door,
		[101729] = big_vault_door,
	},
	["brb"] = {
		["single_door_001"] = brb_saw,
		["single_door_002"] = brb_saw,
		["single_door_003"] = brb_saw,
		["single_door_large_001"] = brb_saw,
	},
	["chas"] = {
		[("units/payday2/equipment/gen_interactable_hack_computer/gen_interactable_hack_computer_b"):key()] = {
			timer = 150,
		},
	},
	["chca"] = {
		["chca_vault_001"] = {
			[100011] = chca_vault_saw,
			[100079] = chca_vault_saw,
			[100080] = chca_vault_saw,
			[100122] = chca_vault_saw,
		},
	},
	["crojob3"] = {
		["train_door_gates_001"] = crojob3_wagon_drill,
		["train_door_gates_002"] = crojob3_wagon_drill,
		["train_door_gates_003"] = crojob3_wagon_drill,
		["train_door_gates_004"] = crojob3_wagon_drill,
		["train_door_gates_005"] = crojob3_wagon_drill,
		["train_door_gates_006"] = crojob3_wagon_drill,
		["train_door_gates_009"] = crojob3_wagon_drill,
		["train_door_gates_010"] = crojob3_wagon_drill,
		["train_door_gates_013"] = crojob3_wagon_drill,
		["train_door_gates_014"] = crojob3_wagon_drill,
		["train_door_gates_017"] = crojob3_wagon_drill,
		["train_door_gates_018"] = crojob3_wagon_drill,
		["train_door_gates_021"] = crojob3_wagon_drill,
		["train_door_gates_022"] = crojob3_wagon_drill,
		["train_door_gates_023"] = crojob3_wagon_drill,
		["train_door_gates_024"] = crojob3_wagon_drill,
		["train_door_gates_025"] = crojob3_wagon_drill,
		["train_door_gates_026"] = crojob3_wagon_drill,
		["train_door_gates_029"] = crojob3_wagon_drill,
		["train_door_gates_030"] = crojob3_wagon_drill,
		["train_door_gates_031"] = crojob3_wagon_drill,
		["train_door_gates_032"] = crojob3_wagon_drill,
		["train_door_gates_033"] = crojob3_wagon_drill,
		["train_door_gates_034"] = crojob3_wagon_drill,
		["train_door_gates_035"] = crojob3_wagon_drill,
		["train_door_gates_036"] = crojob3_wagon_drill,
		["train_door_gates_037"] = crojob3_wagon_drill,
		["train_door_gates_038"] = crojob3_wagon_drill,
	},
	["crojob3_night"] = {
		["train_door_gates_001"] = crojob3_wagon_drill,
		["train_door_gates_002"] = crojob3_wagon_drill,
		["train_door_gates_003"] = crojob3_wagon_drill,
		["train_door_gates_004"] = crojob3_wagon_drill,
		["train_door_gates_005"] = crojob3_wagon_drill,
		["train_door_gates_006"] = crojob3_wagon_drill,
		["train_door_gates_009"] = crojob3_wagon_drill,
		["train_door_gates_010"] = crojob3_wagon_drill,
		["train_door_gates_013"] = crojob3_wagon_drill,
		["train_door_gates_014"] = crojob3_wagon_drill,
		["train_door_gates_017"] = crojob3_wagon_drill,
		["train_door_gates_018"] = crojob3_wagon_drill,
		["train_door_gates_021"] = crojob3_wagon_drill,
		["train_door_gates_022"] = crojob3_wagon_drill,
		["train_door_gates_023"] = crojob3_wagon_drill,
		["train_door_gates_024"] = crojob3_wagon_drill,
		["train_door_gates_025"] = crojob3_wagon_drill,
		["train_door_gates_026"] = crojob3_wagon_drill,
		["train_door_gates_029"] = crojob3_wagon_drill,
		["train_door_gates_030"] = crojob3_wagon_drill,
		["train_door_gates_031"] = crojob3_wagon_drill,
		["train_door_gates_032"] = crojob3_wagon_drill,
		["train_door_gates_033"] = crojob3_wagon_drill,
		["train_door_gates_034"] = crojob3_wagon_drill,
		["train_door_gates_035"] = crojob3_wagon_drill,
		["train_door_gates_036"] = crojob3_wagon_drill,
		["train_door_gates_037"] = crojob3_wagon_drill,
		["train_door_gates_038"] = crojob3_wagon_drill,
	},
	["dah"] = {
		[("units/pd2_dlc_dah/props/dah_prop_hack_box/dah_prop_hack_ipad_unit"):key()] = {
			timer = 240,
			jam_times = 2,
			can_jam = true,
		},
	},
	["deep"] = {
		["deep_server_door_001"] = {
			[100049] = {
				drill = {
					{
						timer = 120,
						timer_init_balance_mul = {
							team_ai_balance_mul_weight = calc_team_ai_wgt(2),
							3 / 4,
							3 / 4,
							1,
							1,
						},
						jam_times = { 1, 2 },
					},
				},
			},
		},
	},
	["des"] = {
		["des_hackbox_001"] = {
			[100000] = {
				timer = 90,
				jam_times = { 1, 2 },
				can_jam = true,
			},
		},
		["des_hackbox_002"] = {
			[100000] = {
				timer = 90,
				jam_times = { 1, 2 },
				can_jam = true,
			},
		},
		["des_drill_001"] = {
			[100030] = {
				jam_times = { 1, 2 },
				can_jam = true,
			},
		},
	},
	["fex"] = {
		["fex_saw_reinforced_door_001"] = {
			[100024] = {
				jam_times = { 1, 2 },
				can_jam = true,
			},
		},
	},
	["firestarter_2"] = {
		[101032] = firestarter_2_drill,
		[101028] = firestarter_2_drill,
		[101244] = firestarter_2_drill,
		[101864] = firestarter_2_drill,
	},
	["glace"] = {
		[105077] = { -- SWAT van saw at the end
			timer = 60,
			jam_times = 1,
		},
		[("units/pd2_dlc_glace/equipment/gen_interactable_saw_no_jam/gen_interactable_saw_no_jam"):key()] = glace_prison_bus,
		[("units/pd2_dlc_glace/equipment/gen_interactable_saw_no_jam/gen_interactable_saw_no_jam_rotated"):key()] = glace_prison_bus,
		-- For testing tweaking inside instances
		--[[
		["glace_prison_bus_001"] = {
			[100038] = {
				timer = 20,
			},
		},
		["glace_prison_bus_002"] = {
			[100038] = {
				timer = 30,
			},
		},
		["glace_prison_bus_003"] = {
			[100038] = {
				timer = 40,
			},
		},
		]]
	},
	["haunted"] = {
		[("units/payday2/equipment/gen_interactable_lance_large/gen_interactable_lance_large"):key()] = {
			timer = 666, -- Spooky scary devil number
			forbid_reenforce = true,
			forbid_sabotage = true,
			disable_upgrades = true,
		},
		[100224] = evil_nightmare_safe,
		[100419] = evil_nightmare_safe,
		[100420] = evil_nightmare_safe,
	},
	["hox_1"] = {
		[("units/payday2/equipment/gen_interactable_hack_computer/gen_interactable_hack_computer_b"):key()] = {
			timer = 90,
		},
	},
	["man"] = {
		[("units/pd2_dlc_jolly/equipment/gen_interactable_saw/gen_interactable_saw"):key()] = {
			timer = 240,
		},
	},
	["mia_2"] = {
		[("units/payday2/equipment/gen_interactable_lance_large/gen_interactable_lance_large"):key()] = {
			timer_dt_balance_mul = {
				team_ai_balance_mul_weight = calc_team_ai_wgt(2),
				6 / 8,
				7 / 8,
				1,
				1,
			},
			jam_times = {
				is_balance_mul = true,
				team_ai_balance_mul_weight = calc_team_ai_wgt(2),
				{ 1, 2 },
				{ 2, 2 },
				{ 2, 3 },
				{ 3, 3 },
			},
			forbid_sabotage = true,
		},
	},
	["nightclub"] = {
		[104445] = security_door_solo_friendly,
		[300050] = security_door_solo_friendly,
		[300957] = security_door_solo_friendly,
		[301068] = security_door_solo_friendly,
	},
	["nmh"] = {
		[("units/pd2_dlc_nmh/props/nmh_interactable_teddy_saw/nmh_interactable_teddy_saw"):key()] = {
			timer = 180,
		},
	},
	["pal"] = {
		[("units/world/props/suburbia_hackbox/suburbia_hackbox"):key()] = {
			timer = 240,
			jam_times = 2,
			can_jam = true,
		},
		[("units/pd2_dlc_pal/equipment/gen_interactable_drill_small_upright/gen_interactable_drill_small_upright"):key()] = {
			timer = 240,
			jam_times = 2,
			can_jam = true,
		},
	},
	["peta2"] = {
		[("units/pd2_dlc_peta/equipment/pta_interactable_door_drill/pta_interactable_door_drill"):key()] = {
			timer = 90,
			timer_init_balance_mul = {
				team_ai_balance_mul_weight = calc_team_ai_wgt(2),
				4 / 6,
				5 / 6,
				1,
				1,
			},
			jam_times = 1,
		},
	},
	["ranc"] = {
		["ranc_cage_door_001"] = ranc_cage_door,
		["ranc_cage_door_002"] = ranc_cage_door,
		["ranc_cage_door_003"] = ranc_cage_door,
		["ranc_cage_door_004"] = ranc_cage_door,
		["ranc_cage_door_005"] = ranc_cage_door,
		["ranc_cage_door_006"] = ranc_cage_door,
		["ranc_cage_door_007"] = ranc_cage_door,
		["ranc_cage_door_008"] = ranc_cage_door,
		["ranc_cage_door_009"] = ranc_cage_door,
		["ranc_cage_door_010"] = ranc_cage_door,
		["ranc_cage_door_011"] = ranc_cage_door,
		["ranc_cage_door_012"] = ranc_cage_door,
		["ranc_cage_door_013"] = ranc_cage_door,
		["ranc_cage_door_014"] = ranc_cage_door,
		["ranc_cage_door_015"] = ranc_cage_door,
	},
	["red2"] = {
		[("units/payday2/equipment/gen_interactable_lance_large/gen_interactable_lance_large"):key()] = {
			timer_dt_balance_mul = {
				team_ai_balance_mul_weight = calc_team_ai_wgt(2),
				6 / 8,
				7 / 8,
				1,
				1,
			},
			jam_times = {
				is_balance_mul = true,
				team_ai_balance_mul_weight = calc_team_ai_wgt(2),
				{ 1, 2 },
				{ 2, 2 },
				{ 2, 3 },
				{ 3, 3 },
			},
			forbid_sabotage = true,
		},
	},
	["sand"] = {
		["sand_swat_van_drillable_001"] = {
			[100022] = {
				timer = 90,
				timer_init_balance_mul = {
					team_ai_balance_mul_weight = calc_team_ai_wgt(2),
					4 / 6,
					5 / 6,
					1,
					1,
				},
				jam_times = 1,
				can_jam = true,
			},
		},
	},
	["trai"] = {
		[101874] = security_door_solo_friendly,
		[101013] = security_door_solo_friendly,
	},
}

return M
