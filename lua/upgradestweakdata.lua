local old_pd2_values_init = UpgradesTweakData._init_pd2_values
function UpgradesTweakData:_init_pd2_values(tweak_data)
	old_pd2_values_init(self, tweak_data)

	self.values.revolver = {} -- init revolver category table
	self.values.grenade_case = {} -- init grenade case category table

	-- why is this here?
	self.explosive_bullet = {
		curve_pow = 0.5,
		player_dmg_mul = 1 / 4,
		range = 200,
	}

	-- 100 skill points
	self.values.rep_upgrades.values = { 0 }

	self.values.player.body_armor = {
		armor = { 0, 2, 4.5, 7, 10, 14, 18 },
		movement = { 1, 0.95, 0.9, 0.85, 0.775, 0.7, 0.625 },
		concealment = { 30, 26, 23, 21, 18, 12, 1 },
		dodge = { 0.1, 0.05, 0, -0.05, -0.2, -0.25, -0.55 },
		damage_shake = { 1, 0.9, 0.8, 0.7, 0.55, 0.4, 0.25 },
		stamina = { 1, 0.95, 0.9, 0.85, 0.8, 0.75, 0.7 },
		regen_timer = { 3, 3.25, 3.5, 3.75, 4, 4.5, 5 },
		grace_period = { 0.25, 0.225, 0.2, 0.175, 0.15, 0.125, 0.1 },
		criminal_hurt_drama_mul = { 1.45, 1.3, 1.15, 1, 0.8, 0.6, 0.4 },
		criminal_hurt_drama_mul_capped = { 1, 0.925, 0.85, 0.775, 0.65, 0.525, 0.4 },
	}

	-- fak heals 40% hp on use
	self.values.first_aid_kit.heal_amount = 0.4

	-- Saw Massacre (baseline)
	self.saw_through_shield_dmg_mul = 0.5

	-- Sentry Gun civilian Intimidation
	self.sentry_gun_intimidation = {
		range = 2000,
		interval = 0.5,
	}

	-- Ammo Bag base ammo ammount
	self.ammo_bag_base = 3

	-- Bullet damage Shield stagger effect (only used for the Team AI ability)
	self.values.player.shield_knock_bullet.max_damage = 80
	self.values.player.shield_knock_bullet.chance = 0.8

	-- Maniac stuff deck14
	self.max_cocaine_stacks_per_tick = 120
	self.max_total_cocaine_stacks = 300
	self.cocaine_stacks_tick_t = 0.2
	self.cocaine_stacks_decay_t = 1.2
	self.cocaine_stacks_decay_amount_per_tick = 24
	self.cocaine_stacks_decay_percentage_per_tick = 0
	self.cocaine_stacks_dmg_absorption_value = 0.1
	self.cocaine_stacks_convert_levels = { 20, 15 }
	self.values.player.cocaine_stacks_decay_multiplier = { 0.75 }
	self.values.player.cocaine_stack_absorption_multiplier = { 1.5 }
end

local old_init = UpgradesTweakData.init
function UpgradesTweakData:init(tweak_data)
	old_init(self, tweak_data)

	-- LEVELING PROGRESION OVERHAUL --
	self.level_tree = {
		[0] = {
			upgrades = {
				"wpn_dallas_mask",
				"wpn_prj_ace",

				-- melee bloat bullshit
				"weapon",
				"fists",
				"rambo",
				"gerber",
				"kampfmesser",
				"brass_knuckles",
				"tomahawk",
				"baton",
				"shovel",
				"becker",
				"moneybundle",
				"barbedwire",
				"x46",
				"dingdong",
				"spoon",
				"spoon_gold",
				"bayonet",
				"bullseye",
				"baseballbat",
				"cleaver",
				"fireaxe",
				"machete",
				"briefcase",
				"fairbair",
				"freedom",
				"model24",
				"swagger",
				"alien_maul",
				"piggy_hammer",
				"shillelagh",
				"boxing_gloves",
				"meat_cleaver",
				"hammer",
				"whiskey",
				"scalper",
				"mining_pick",
				"branding_iron",
				"bowie",
				"microphone",
				"detector",
				"micstand",
				"oldbaton",
				"switchblade",
				"taser",
				"slot_lever",
				"croupier_rake",
				"hockey",
				"twins",
				"cqc",
				"tiger",
				"fight",
				"sandsteel",
				"great",
				"beardy",
				"buck",
				"morning",
				"cutters",
				"boxcutter",
				"selfie",
				"gator",
				"pugio",
				"iceaxe",
				"shawn",
				"stick",
				"pitchfork",
				"scoutknife",
				"nin",
				"ballistic",
				"zeus",
				"wing",
				"road",
				"cs",
				"brick",
				"ostry",
				"catch",
				"oxide",
				"sword",
				"agave",
				"happy",
				"push",
				"grip",
				"sap",
				"clean",
				"meter",
				"aziz",
				"hauteur",
				"shock",
				"fear",
				"chac",
				"funder_strike",
				"tenderizer",
				"kabar",
				"fork",
				"poker",
				"spatula",
				"chef",
				"shock",
				"bonk",
				"bonk2",
			},
		},
		{ -- skip level 1, it's reached too fast
			upgrades = {},
		},
		{
			name_id = "weapons",
			upgrades = {
				"b92fs",
				"pl14",
				"packrat",
				"holt",
				"g26",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"m1928",
				"mac10",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"ak74",
				"new_m4",
				"g36",
			},
		},
		{ -- lvl 5
			name_id = "body_armor",
			upgrades = {
				"body_armor1",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"frag",
				"frag_com",
				"dada_com",
				"dynamite",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"p90",
				"cobray",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"ksg",
				"r870",
				"m590",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"g22c",
				"p226",
				"hs2000",
				"sparrow",
			},
		},
		{ -- lvl 10
			name_id = "body_armor",
			upgrades = {
				"body_armor2",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"m16",
				"akm",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"wpn_prj_four",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"s552",
				"aug",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"new_raging_bull",
				"chinchilla",
				"model3",
			},
		},
		{ -- lvl 15
			name_id = "body_armor",
			upgrades = {
				"body_armor3",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"vhs",
				"corgi",
				"hajk",
				"ak5",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"new_mp5",
				"mp7",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"molotov",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"huntsman",
				"boot",
				"b682",
			},
		},
		{ -- lvl 20
			name_id = "body_armor",
			upgrades = {
				"body_armor4",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"judge",
				"serbu",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"usp",
				"ppk",
				"breech",
				"shrew",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"mateba",
				"korth",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"wpn_prj_hur",
				"wpn_prj_target",
			},
		},
		{ -- lvl 25
			name_id = "body_armor",
			upgrades = {
				"body_armor5",
				"spas12",
				"benelli",
				"ultima",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"scar",
				"fal",
				"galil",
				"g3",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"olympic",
				"famas",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"l85a2",
				"asval",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"flint",
				"tkb",
			},
		},
		{ -- lvl 30
			name_id = "weapons",
			upgrades = {
				"coach",
				"concussion",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"new_m14",
				"shak12",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"mp9",
				"scorpion",
				"tec9",
				"fmg9",
				"sr2",
				"baka",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"m249",
				"tecci",
				"mg42",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"lemming",
				"peacemaker",
				"rsh12",
				"welrod",
			},
		},
		{ -- lvl 35
			name_id = "weapons",
			upgrades = {
				"shepheard",
				"coal",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"ching",
				"sub2000",
				"speen",
				"wpn_prj_jav",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"r700",
				"msr",
				"winchester1874",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"glock_18c",
				"beer",
				"czech",
				"stech",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"saiga",
				"aa12",
				"sko12",
			},
		},
		{ -- lvl 40
			name_id = "weapons",
			upgrades = {
				"gre_m79",
				"slap",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"par",
				"hk21",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"sbl",
				"fir_com",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"colt_1911",
				"m1911",
				"type54",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"basset",
				"striker",
			},
		},
		{ -- lvl 45
			name_id = "weapons",
			upgrades = {
				"china",
				"flun",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"r93",
				"mosin",
				"model70",
				"desertfox",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"jowi",
				"x_1911",
				"x_b92fs",
				"x_g17",
				"x_usp",
				"x_packrat",
				"x_g22c",
				"x_g18c",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"komodo",
				"akmsu",
				"wpn_gre_electric",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"erma",
				"sterling",
				"schakal",
			},
		},
		{ -- lvl 50
			name_id = "weapons",
			upgrades = {
				"ms3gl",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"rpk",
				"hk51b",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"m45",
				"uzi",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"tti",
				"siltstone",
				"qbu88",
				"wa2000",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"legacy",
				"c96",
				"maxim9",
				"pmm",
				"laser_watch",
			},
		},
		{ -- lvl 55
			name_id = "weapons",
			upgrades = {
				"contraband",
				"groza",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"deagle",
				"sticky_grenade",
				"no69",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"supernova",
				"m1897",
				"bleckert",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"polymer",
				"vityaz",
				"pm9",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"m37",
				"rota",
			},
		},
		{ -- lvl 60
			name_id = "weapons",
			upgrades = {
				"m32",
				"arbiter",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"scout",
				"perry",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"hcar",
				"poison_gas_grenade",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"arblast",
				"long",
				"elastic",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"awp",
			},
		},
		{ -- lvl 65
			name_id = "weapons",
			upgrades = {
				"hunter",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"x_chinchilla",
				"x_model3",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"plainsrider",
				"ecp",
				"frankish",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"m60",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"flamethrower_mk2",
			},
		},
		{ -- lvl 70
			name_id = "weapons",
			upgrades = {
				"m95",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"system",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"shuno",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"x_judge",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"hailstorm",
			},
		},
		{ -- lvl 75
			name_id = "weapons",
			upgrades = {
				"kacchainsaw",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"ray",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"contender",
				"victor",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"x_akmsu",
				"x_mac10",
				"x_sr2",
				"x_olympic",
				"x_mp5",
				"x_baka",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"rpg7",
			},
		},
		{ -- lvl 80
			name_id = "weapons",
			upgrades = {
				"m134",
			},
		},
		{
			name_id = "weapons",
			upgrades = {
				"dart",
			},
		},
		[100] = {
			name_id = "weapons",
			upgrades = {
				"akm_gold",
			},
		},
	}

	-- Weapons
	-------------

	-- Akimbo price multiplier
	self.weapon_cost_multiplier.akimbo = 0.2

	-- LMG / Minigun movement penalties revert
	self.weapon_movement_penalty.lmg = 0.8
	self.weapon_movement_penalty.heavy = 0.8
	self.weapon_movement_penalty.minigun = 0.7
	-- Skills
	-------------

	-- Mastermind --

	-- Aftercare
	self.revive_health_multiplier[1] = 0.05
	self.values.temporary.passive_revive_damage_reduction[1] = { 0.9, 5 }
	self.definitions.player_action_revive_health_regen = {
		category = "feature",
		name_id = "menu_player_action_revive_health_regen",
		upgrade = {
			category = "player",
			upgrade = "action_revive_health_regen",
			value = 1,
		},
	}
	self.values.player.action_revive_health_regen = { 0.15 }
	self.skill_descs.combat_medic.multibasic = "10%"
	self.skill_descs.combat_medic.multibasic2 = "5"
	self.skill_descs.combat_medic.multibasic3 = "5%"
	self.skill_descs.combat_medic.multipro = "15%"

	-- Bandages
	self.definitions.player_revive_health_boost_2 = {
		name_id = "menu_player_revive_health_boost_2",
		category = "feature",
		upgrade = {
			value = 2,
			upgrade = "revive_health_boost",
			category = "player",
		},
	}
	self.revive_health_multiplier[2] = 0.2 -- actual multiplier
	self.values.player.revive_health_boost[2] = 2 -- second level, not multiplier or a static amount of hp (yes it's stupid that way)
	self.values.player.revived_health_regain[1] = 0.2
	self.skill_descs.fast_learner.multibasic = "15%"
	self.skill_descs.fast_learner.multipro = "20%"

	-- Painkillers
	self.values.temporary.passive_revive_damage_reduction[2] = { 0.5, 5 }
	self.values.temporary.revived_damage_resist[1] = { 0.5, 5 }
	self.skill_descs.tea_time.multibasic = "40%"
	self.skill_descs.tea_time.multipro = "50%"
	self.skill_descs.tea_time.multibasic2 = "5"

	-- Combat Doctor
	self.values.player.revive_damage_reduction[1] = 0.6
	self.values.temporary.revive_damage_reduction[1][1] = 0.6
	self.values.player.revive_interaction_speed_multiplier = { 2 / 3 }
	self.values.temporary.combat_medic_damage_multiplier[1][2] = 20
	self.skill_descs.tea_cookies.multibasic = "40%"
	self.skill_descs.tea_cookies.multibasic2 = "5"
	self.skill_descs.tea_cookies.multipro = "33%"
	self.skill_descs.tea_cookies.multipro2 = "25%"
	self.skill_descs.tea_cookies.multipro3 = "20"

	-- Keepers
	self.values.doctor_bag.amount_increase[1] = 1
	self.skill_descs.medic_2x.multibasic = "1"
	self.skill_descs.medic_2x.multipro = "2"

	-- Inspire
	self.morale_boost_speed_bonus = 1.2
	self.morale_boost_reload_speed_bonus = 1.2
	self.morale_boost_suppression_resistance = 0.9
	self.morale_boost_time = 7
	self.values.init_inspire_charges = 3
	self.values.cooldown.long_dis_revive[1][2] = 360
	self.skill_descs.inspire.multibasic = "7m"
	self.skill_descs.inspire.multibasic2 = "20%"
	self.skill_descs.inspire.multibasic3 = "10%"
	self.skill_descs.inspire.multibasic4 = "7"
	self.skill_descs.inspire.multipro = "7m"
	self.skill_descs.inspire.multipro2 = "3"
	self.skill_descs.inspire.multipro3 = "360"

	-- Forced Friendship
	self.values.cable_tie.quantity_1[1] = 2
	self.values.cable_tie.interact_speed_multiplier[1] = 0.75
	self.definitions.player_extra_hostages = {
		category = "feature",
		name_id = "menu_player_extra_hostages",
		upgrade = {
			category = "player",
			upgrade = "extra_hostages",
			value = 1,
		},
	}
	self.values.player.extra_hostages = { 1 }
	self.definitions.cable_tie_pickup_chance = {
		category = "equipment_upgrade",
		name_id = "menu_cable_tie_pickup_chance",
		upgrade = {
			category = "cable_tie",
			upgrade = "pickup_chance",
			value = 1,
		},
	}
	self.values.cable_tie.pickup_chance = { 0.1 }
	self.skill_descs.triathlete.multibasic = "2"
	self.skill_descs.triathlete.multibasic2 = "25%"
	self.skill_descs.triathlete.multipro = "10%"

	-- Control Freak
	self.values.player.civ_intimidation_mul[1] = 1.25
	self.values.player.intimidation_multiplier[1] = 1.5
	self.values.player.intimidate_range_mul[1] = 1.5
	self.skill_descs.cable_guy.multibasic = "25%"
	self.skill_descs.cable_guy.multipro = "50%"

	-- Stockholm Syndrome
	self.values.player.civilian_subdued_indicator = { true }
	self.definitions.player_civilian_subdued_indicator = {
		category = "feature",
		name_id = "menu_player_civilian_subdued_indicator",
		upgrade = {
			category = "player",
			upgrade = "civilian_subdued_indicator",
			value = 1,
		},
	}
	self.values.player.civilians_dont_flee = { true }
	self.definitions.player_civilians_dont_flee = {
		category = "feature",
		name_id = "menu_player_civilians_dont_flee",
		upgrade = {
			category = "player",
			upgrade = "civilians_dont_flee",
			value = 1,
		},
	}
	self.skill_descs.joker.multibasic = "35%"
	self.skill_descs.joker.multibasic2 = "50%"
	self.skill_descs.joker.multipro = "30%"
	self.skill_descs.joker.multipro2 = "65%"

	-- Human Shield
	self.hostage_max_num.damage_reduction = 4
	self.hostage_max_num.health_regen = 4
	self.values.player.hostage_stamina_addend = { 0.05 }
	self.definitions.player_hostage_stamina_addend = {
		category = "feature",
		name_id = "menu_player_hostage_stamina_addend",
		upgrade = {
			category = "player",
			upgrade = "hostage_stamina_addend",
			value = 1,
		},
	}
	self.values.player.hostage_damage_reduction_addend = { 0.05 }
	self.definitions.player_hostage_damage_reduction_addend = {
		category = "feature",
		name_id = "menu_player_hostage_damage_reduction_addend",
		upgrade = {
			category = "player",
			upgrade = "hostage_damage_reduction_addend",
			value = 1,
		},
	}
	-- self.values.player.near_hostage_damage_multiplier = { 0.8 }
	-- self.definitions.player_near_hostage_damage_multiplier = {
	-- 	category = "feature",
	-- 	name_id = "menu_player_near_hostage_damage_multiplier",
	-- 	upgrade = {
	-- 		category = "player",
	-- 		upgrade = "near_hostage_damage_multiplier",
	-- 		value = 1,
	-- 	},
	-- }
	self.skill_descs.stockholm_syndrome.multibasic = "5%"
	self.skill_descs.stockholm_syndrome.multibasic2 = "4"
	self.skill_descs.stockholm_syndrome.multipro = "5%"
	self.skill_descs.stockholm_syndrome.multipro2 = "4"

	-- Partnerns in Crime
	self.values.player.passive_convert_enemies_health_multiplier[1] = 0.25
	self.definitions.player_convert_camouflage_mul = {
		name_id = "menu_player_convert_camouflage_mul",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "convert_camouflage_mul",
			category = "player",
		},
	}
	self.definitions.player_convert_counts_as_hostage = {
		name_id = "menu_player_convert_counts_as_hostage",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "convert_counts_as_hostage",
			category = "player",
		},
	}
	self.values.player.convert_camouflage_mul = { 1.20 }
	self.values.player.convert_counts_as_hostage = { true }
	self.skill_descs.control_freak.multibasic = "75%"
	self.skill_descs.control_freak.multipro = "20%"
	self.skill_descs.control_freak.multipro2 = "65%"

	-- Hostage Taker
	self.hostage_near_player_addend = 0.5
	self.hostage_near_player_radius = 700
	self.values.player.hostage_health_regen_addend[1] = 1
	self.skill_descs.black_marketeer.multibasic = "5"
	self.skill_descs.black_marketeer.multibasic2 = "5"
	self.skill_descs.black_marketeer.multibasic3 = "7m"
	self.skill_descs.black_marketeer.multipro = "10"
	self.skill_descs.black_marketeer.multipro2 = "5"
	self.skill_descs.black_marketeer.multipro3 = "1"

	-- Stable Shot
	self.values.player.weapon_accuracy_increase[1] = 1
	self.values.player.steelsight_aimpunch_multiplier = { 0.8 }
	self.definitions.player_steelsight_aimpunch_multiplier = {
		name_id = "menu_player_steelsight_aimpunch_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "steelsight_aimpunch_multiplier",
			category = "player",
		},
	}
	self.skill_descs.stable_shot.multibasic = "4"
	self.skill_descs.stable_shot.multipro = "20%"

	-- Rifleman
	self.values.player.steelsight_stamina_reduction_multiplier = { 0.85 }
	self.definitions.player_steelsight_stamina_reduction_multiplier = {
		name_id = "menu_player_steelsight_stamina_reduction_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "steelsight_stamina_reduction_multiplier",
			category = "player",
		},
	}
	self.definitions.weapon_faster_recoil_recentering = {
		name_id = "menu_weapon_faster_recoil_recentering",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "faster_recoil_recentering",
			category = "weapon",
		},
	}
	self.values.weapon.faster_recoil_recentering = { 1.66 }
	self.definitions.weapon_faster_spread_bloom_recovery = {
		name_id = "menu_weapon_faster_spread_bloom_recovery",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "faster_spread_bloom_recovery",
			category = "weapon",
		},
	}
	self.values.weapon.faster_spread_bloom_recovery = { 1.5 }
	self.skill_descs.rifleman.multibasic = "33%"
	self.skill_descs.rifleman.multipro = "50%"

	-- Marksman
	self.values.weapon.standing_spread_multiplier = { 0.85 }
	self.definitions.weapon_standing_spread_multiplier = {
		name_id = "menu_weapon_standing_spread_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "standing_spread_multiplier",
			category = "weapon",
		},
	}
	self.values.weapon.steelsight_recoil_multiplier = { 0.8 }
	self.definitions.weapon_steelsight_recoil_multiplier = {
		name_id = "menu_weapon_steelsight_recoil_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "steelsight_recoil_multiplier",
			category = "weapon",
		},
	}
	self.skill_descs.sharpshooter.multibasic = "15%"
	self.skill_descs.sharpshooter.multipro = "20%"

	-- Ammo Efficiency
	self.values.player.head_shot_ammo_return = {
		{
			headshots = 2,
			ammo = 1,
			time = 3,
		},
		{
			headshots = 2,
			ammo = 1,
			time = 5,
		},
	}
	self.values.player.head_shot_ammo_return_straight_to_mag = { true }
	self.definitions.head_shot_ammo_return_straight_to_mag = {
		name_id = "menu_player_head_shot_ammo_return_straight_to_mag",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "head_shot_ammo_return_straight_to_mag",
			category = "player",
		},
	}
	self.skill_descs.spotter_teamwork.multibasic = "2"
	self.skill_descs.spotter_teamwork.multibasic2 = "3"
	self.skill_descs.spotter_teamwork.multibasic3 = "1"
	self.skill_descs.spotter_teamwork.multipro = "5"

	-- Kilmer
	self.values.snp.reload_speed_multiplier = { 1.25 }
	self.values.assault_rifle.reload_speed_multiplier = { 1.25 }
	self.values.temporary.single_shot_fast_reload[1][1] = 1.4
	self.values.temporary.single_shot_fast_reload[1][2] = 6
	self.skill_descs.speedy_reload.multibasic = "25%"
	self.skill_descs.speedy_reload.multipro = "40%"
	self.skill_descs.speedy_reload.multipro2 = "6"

	-- Headshot Fury
	self.values.snp.consecutive_headshots = {
		{
			damage_mul_addend = 0.2,
			max_headshots = 5,
			lose_on_miss = 2,
		},
	}
	self.definitions.snp_consecutive_headshots = {
		name_id = "menu_snp_consecutive_headshots",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "consecutive_headshots",
			category = "snp",
		},
	}

	self.values.snp.charged_shot = {
		{
			time_to_charge = 2,
			radius = 500,
			times = 4,
			damage_factor = 1,
			chain_multiplier = 0.67,
		},
	}
	self.definitions.snp_charged_shot = {
		name_id = "menu_snp_charged_shot",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "charged_shot",
			category = "snp",
		},
	}

	self.skill_descs.single_shot_ammo_return.multibasic = "20%"
	self.skill_descs.single_shot_ammo_return.multibasic2 = "5"
	self.skill_descs.single_shot_ammo_return.multibasic3 = "2"
	self.skill_descs.single_shot_ammo_return.multipro = "2"
	self.skill_descs.single_shot_ammo_return.multipro2 = "100%"
	self.skill_descs.single_shot_ammo_return.multipro3 = "4m"
	self.skill_descs.single_shot_ammo_return.multipro4 = "4"
	self.skill_descs.single_shot_ammo_return.multipro5 = "33%"

	-- Enforcer --

	-- Hot Pursuit
	self.values.player.sprint_to_fire_multiplier = { 1.25 }
	self.definitions.player_sprint_to_fire_multiplier = {
		name_id = "menu_player_sprint_to_fire_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "sprint_to_fire_multiplier",
			category = "player",
		},
	}
	self.skill_descs.underdog.multibasic = "25%"

	-- Point Blank
	self.values.player.speed_stack_on_kill = {
		{
			max_stacks = 3,
			max_time = 5,
			speed_bonus = 0.05,
		},
	}
	self.definitions.player_speed_stack_on_kill = {
		name_id = "menu_player_speed_stack_on_kill",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "speed_stack_on_kill",
			category = "player",
		},
	}
	self.skill_descs.shotgun_cqb.multibasic = "5%"
	self.skill_descs.shotgun_cqb.multibasic2 = "5"
	self.skill_descs.shotgun_cqb.multibasic3 = "3"

	-- Heavy Impact
	self.values.weapon.knock_down[1] = 0.25
	-- self.values.player.enemy_hurt_damage_multiplier = { 1.15 }
	-- self.definitions.player_enemy_hurt_damage_multiplier = {
	-- 	name_id = "menu_player_enemy_hurt_damage_multiplier",
	-- 	category = "feature",
	-- 	upgrade = {
	-- 		value = 1,
	-- 		upgrade = "enemy_hurt_damage_multiplier",
	-- 		category = "player",
	-- 	},
	-- }
	self.values.player.close_damage_multiplier = {
		{
			multiplier = 1.15,
			range = 700,
		},
	}
	self.definitions.player_close_damage_multiplier = {
		name_id = "menu_player_close_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "close_damage_multiplier",
			category = "player",
		},
	}
	self.values.shotgun.enemy_push = { true }
	self.definitions.shotgun_enemy_push = {
		name_id = "menu_shotgun_enemy_push",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "enemy_push",
			category = "shotgun",
		},
	}
	self.skill_descs.shotgun_impact.multibasic = "25%"
	self.skill_descs.shotgun_impact.multipro = "15%"
	self.skill_descs.shotgun_impact.multipro2 = "7m"

	-- Fast Hands
	self.values.shotgun.pump_reload_speed_mul = { 1.4 }
	self.definitions.shotgun_pump_reload_speed_mul = {
		name_id = "menu_shotgun_pump_reload_speed_mul",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "pump_reload_speed_mul",
			category = "shotgun",
		},
	}
	self.values.shotgun.mag_reload_speed_mul = { 1.25 }
	self.definitions.shotgun_mag_reload_speed_mul = {
		name_id = "menu_shotgun_mag_reload_speed_mul",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "mag_reload_speed_mul",
			category = "shotgun",
		},
	}
	self.values.shotgun.hip_rate_of_fire[1] = 1.25
	self.skill_descs.far_away.multibasic = "40%"
	self.skill_descs.far_away.multibasic2 = "25%"
	self.skill_descs.far_away.multipro = "25%"

	-- Far Away
	self.values.shotgun.effective_range_multiplier = { 1.25 }
	self.definitions.shotgun_effective_range_multiplier = {
		name_id = "menu_shotgun_effective_range_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "effective_range_multiplier",
			category = "shotgun",
		},
	}
	self.values.shotgun.steelsight_accuracy_inc[1] = 0.7
	self.skill_descs.close_by.multibasic = "25%"
	self.skill_descs.close_by.multipro = "30%"

	-- OVERKILL
	self.definitions.cooldown_shotgun_panic_on_kill = {
		name_id = "menu_cooldown_shotgun_panic_on_kill",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "shotgun_panic_on_kill",
			category = "cooldown",
		},
	}
	self.values.cooldown.shotgun_panic_on_kill = { { 1, 5 } }
	self.values.shotgun.panic = { { chance = 0.5, area = 800, amount = "panic" } }
	self.definitions.cooldown_overkill_damage_multiplier = {
		name_id = "menu_cooldown_overkill_damage_multiplier",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "overkill_damage_multiplier",
			category = "cooldown",
		},
	}
	self.values.cooldown.overkill_damage_multiplier = { { 1, 20 } }
	self.values.temporary.overkill_damage_multiplier = {
		{
			1.5,
			10,
		},
	}
	self.skill_descs.overkill.multibasic = "50%"
	self.skill_descs.overkill.multibasic2 = "10"
	self.skill_descs.overkill.multipro = "50%"
	self.skill_descs.overkill.multipro2 = "10"
	self.skill_descs.overkill.multipro3 = "10"

	-- Impact Padding
	self.values.player.stationary_damage_multiplier = { 0.9 }
	self.definitions.player_stationary_damage_multiplier = {
		name_id = "menu_player_stationary_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "stationary_damage_multiplier",
			category = "player",
		},
	}
	self.definitions.cooldown_damage_multiplier_on_armor_regen = {
		name_id = "menu_cooldown_damage_multiplier_on_armor_regen",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "damage_multiplier_on_armor_regen",
			category = "cooldown",
		},
	}
	self.values.cooldown.damage_multiplier_on_armor_regen = { { 1, 10 } }
	self.values.temporary.armor_regen_damage_multiplier = { { 0.85, 4 } }
	self.definitions.temporary_armor_regen_damage_multiplier = {
		name_id = "menu_temporary_armor_regen_damage_multiplier",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "armor_regen_damage_multiplier",
			category = "temporary",
		},
	}
	self.skill_descs.oppressor.multibasic = "10%"
	self.skill_descs.oppressor.multipro = "15%"
	self.skill_descs.oppressor.multipro2 = "4"
	self.skill_descs.oppressor.multipro3 = "10"

	-- Nerves of Steel
	self.values.player.damage_shake_addend[1] = 0.5
	self.values.player.suppressed_multiplier[1] = 0.8
	self.skill_descs.show_of_force.multibasic = "5"
	self.skill_descs.show_of_force.multipro = "20%"

	-- Protective Mask
	self.values.player.gas_mask = { true }
	self.definitions.player_gas_mask = {
		name_id = "menu_player_gas_mask",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "gas_mask",
			category = "player",
		},
	}
	self.values.player.flashbang_multiplier[1] = 0.65
	self.skill_descs.pack_mule.multipro = "35%"

	-- Pack Mule
	self.values.player.carry_stacker = { true }
	self.definitions.player_carry_stacker = {
		name_id = "menu_player_carry_stacker",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "carry_stacker",
			category = "player",
		},
	}
	self.values.player.armor_carry_bonus[1] = 0.01
	self.skill_descs.iron_man.multipro = "2"
	self.skill_descs.iron_man.multipro2 = "10"
	self.skill_descs.iron_man.multipro3 = "1%"

	-- Regen Plating
	self.values.player.armor_regen_time_mul[1] = 0.85
	self.definitions.cooldown_health_regen_on_armor_regen = {
		name_id = "menu_cooldown_health_regen_on_armor_regen",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "health_regen_on_armor_regen",
			category = "cooldown",
		},
	}
	self.values.cooldown.health_regen_on_armor_regen = { { 1, 10 } }
	self.values.player.armor_regen_health_regen = { 1 }
	self.values.player.armor_regen_plating_bonus = {
		extra_cooldown = 1,
		extra_health = 0.1,
	}
	self.skill_descs.prison_wife.multibasic = "15%"
	self.skill_descs.prison_wife.multipro = "10"
	self.skill_descs.prison_wife.multipro2 = "1"
	self.skill_descs.prison_wife.multipro3 = "20"

	-- Iron Man
	self.definitions.player_armor_threshold_damage_multiplier = {
		name_id = "menu_player_armor_threshold_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "armor_threshold_damage_multiplier",
			category = "player",
		},
	}
	self.values.player.armor_threshold_damage_multiplier = {
		{
			armor_threshold = 0.8,
			damage_multiplier = 0.75,
		},
	}
	self.skill_descs.juggernaut.multibasic = "80%"
	self.skill_descs.juggernaut.multibasic2 = "25%"

	-- Scavenger
	self.definitions.player_stamina_regen_on_ammo_pickup = {
		name_id = "menu_player_stamina_regen_on_ammo_pickup",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "stamina_regen_on_ammo_pickup",
			category = "player",
		},
	}
	self.values.player.stamina_regen_on_ammo_pickup = { 0.02 }
	self.definitions.player_armor_pickup_range_bonus = {
		name_id = "menu_player_armor_pickup_range_bonus",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "armor_pickup_range_bonus",
			category = "player",
		},
	}
	self.values.player.armor_pickup_range_bonus = { 0.01 }
	self.values.player.increased_pickup_area[1] = 1.2
	self.skill_descs.scavenging.multibasic = "2%"
	self.skill_descs.scavenging.multipro = "20%"
	self.skill_descs.scavenging.multipro2 = "1%"
	self.skill_descs.scavenging.multipro3 = "10"

	-- Fully Loaded
	self.definitions.player_start_out_ammo_multiplier = {
		name_id = "menu_player_start_out_ammo_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "start_out_ammo_multiplier",
			category = "player",
		},
	}
	self.values.player.start_out_ammo_multiplier = { 1.33 }

	self.skill_descs.ammo_reservoir.multibasic = "33%"
	self.skill_descs.ammo_reservoir.multipro = "25%"

	-- Mag Plus
	self.definitions.weapon_consume_no_ammo_chance = {
		name_id = "menu_weapon_consume_no_ammo_chance",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "consume_no_ammo_chance",
			category = "weapon",
		},
	}
	self.values.weapon.consume_no_ammo_chance = { { normal = 0.05, low_ammo = 0.2, low_ammo_threshold = 3 } }
	self.values.weapon.clip_ammo_increase[1] = 1.2
	self.skill_descs.portable_saw.multibasic = "5%"
	self.skill_descs.portable_saw.multibasic2 = "20%"
	self.skill_descs.portable_saw.multibasic3 = "3"
	self.skill_descs.portable_saw.multipro = "20%"

	-- Extra Lead
	self.values.ammo_bag.ammo_increase[1] = 1.5
	self.skill_descs.ammo_2x.multibasic = "50%"
	self.skill_descs.ammo_2x.multipro = "2"

	-- Big Game Hunters
	self.values.temporary.double_drop_damage_multiplier = { { 1.25, 8 } }
	self.definitions.temporary_double_drop_damage_multiplier = {
		name_id = "menu_temporary_double_drop_damage_multiplier",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "double_drop_damage_multiplier",
			category = "temporary",
		},
	}
	self.values.player.double_drop_extra_damage = { true }
	self.definitions.player_double_drop_extra_damage = {
		name_id = "menu_player_double_drop_extra_damage",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "double_drop_extra_damage",
			category = "player",
		},
	}
	self.skill_descs.carbon_blade.multibasic = "6th"
	self.skill_descs.carbon_blade.multipro = "25%"
	self.skill_descs.carbon_blade.multipro2 = "8"

	-- Firestorm
	self.values.autoreload_mag_funnel_multiplier = 2
	self.values.ammo_bag.auto_reload = { true }
	self.definitions.ammo_bag_auto_reload = {
		name_id = "menu_ammo_bag_auto_reload",
		category = "equipment_upgrade",
		upgrade = {
			value = 1,
			upgrade = "auto_reload",
			category = "ammo_bag",
		},
	}
	self.skill_descs.bandoliers.multibasic = "100%"
	self.skill_descs.bandoliers.multipro = "60"

	-- Technician --

	-- Hands-On Approach
	self.definitions.player_hack_interaction_speed_multiplier = {
		name_id = "menu_player_hack_interaction_speed_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "hack_interaction_speed_multiplier",
			category = "player",
		},
	}
	self.values.player.hack_interaction_speed_multiplier = { 0.75 }
	self.values.player.drill_fix_interaction_speed_multiplier[1] = 0.75
	self.skill_descs.defense_up.multibasic = "25%"
	self.skill_descs.defense_up.multipro = "25%"

	-- Daredevil
	self.values.player.interacting_damage_multiplier[1] = 0.75
	self.values.player.total_interaction_timer_multiplier = { 0.75 }
	self.definitions.player_total_interaction_timer_multiplier = {
		name_id = "menu_player_total_interaction_timer_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "total_interaction_timer_multiplier",
			category = "player",
		},
	}
	self.skill_descs.sentry_targeting_package.multibasic = "25%"
	self.skill_descs.sentry_targeting_package.multipro = "25%"

	-- Kickstarter
	self.silent_drill_min_force_delay = { 45, 45 }
	self.skill_descs.jack_of_all_trades.multibasic = tostring(self.silent_drill_min_force_delay[2])
	self.drill_hits_to_restart = 3
	self.skill_descs.jack_of_all_trades.multipro = "3"

	-- Portable Saw
	self.values.saw.lock_damage_multiplier[2] = 1.6
	self.values.player.saw_speed_multiplier[2] = 0.4
	self.skill_descs.engineering.multibasic = "1"
	self.skill_descs.engineering.multibasic2 = "60%"

	-- Sentry Nest
	self.skill_descs.tower_defense.multipro = "25%"
	self.skill_descs.tower_defense.multipro2 = "50%"

	-- PhD in Engineering
	self.values.sentry_gun.standstill_omniscience = { true }
	self.definitions.sentry_gun_standstill_omniscience = {
		name_id = "menu_sentry_gun_standstill_omniscience",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "standstill_omniscience",
			synced = true,
			category = "sentry_gun",
		},
	}
	self.skill_descs.eco_sentry.multibasic = "100%"
	self.skill_descs.eco_sentry.multipro = "75%"
	self.skill_descs.eco_sentry.multipro2 = "250%"

	-- Blast Shield
	self.values.player.explosive_damage_multiplier = { 0.8 }
	self.definitions.player_explosive_damage_multiplier = {
		name_id = "menu_player_explosive_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "explosive_damage_multiplier",
			category = "player",
		},
	}
	self.values.weapon.explosive_team_damage_multiplier = { 0.7 }
	self.definitions.weapon_explosive_team_damage_multiplier = {
		name_id = "menu_weapon_explosive_team_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "explosive_team_damage_multiplier",
			synced = true,
			category = "weapon",
		},
	}
	self.skill_descs.hardware_expert.multibasic = "20%"
	self.skill_descs.hardware_expert.multipro = "30%"

	-- Combat Engineering
	self.values.trip_mine.explosion_size_multiplier_1 = { 1.4 }
	self.skill_descs.combat_engineering.multibasic = "40%"

	-- Arms Cache
	self.values.grenade_case.amount_increase = { 1.5 }
	self.definitions.grenade_case_amount_increase = {
		category = "equipment_upgrade",
		name_id = "debug_upgrade_grenade_case_amount_increase",
		upgrade = {
			upgrade = "amount_increase",
			category = "grenade_case",
			value = 1,
		},
	}
	self.values.grenade_case.quantity = { 1 }
	self.definitions.grenade_case_quantity = {
		name_id = "menu_grenade_case_quantity",
		category = "equipment_upgrade",
		upgrade = {
			value = 1,
			upgrade = "quantity",
			category = "grenade_case",
		},
	}
	-- self.values.grenade_crate.amount_increase = { 1.5 }
	-- self.definitions.grenade_crate_amount_increase = {
	-- 	category = "equipment_upgrade",
	-- 	name_id = "debug_upgrade_grenade_crate_amount_increase",
	-- 	upgrade = {
	-- 		upgrade = "amount_increase",
	-- 		category = "grenade_crate",
	-- 		value = 1,
	-- 	},
	-- }
	-- self.values.grenade_crate.quantity = { 1 }
	-- self.definitions.grenade_crate_quantity = {
	-- 	name_id = "menu_grenade_crate_quantity",
	-- 	category = "equipment_upgrade",
	-- 	upgrade = {
	-- 		value = 1,
	-- 		upgrade = "quantity",
	-- 		category = "grenade_crate",
	-- 	},
	-- }
	self.skill_descs.drill_expert.multibasic = "50%"
	self.skill_descs.drill_expert.multipro = "2"

	-- Hellwire
	self.values.shape_charge.quantity[1] = 4
	self.values.trip_mine.quantity[1] = 6
	self.values.trip_mine.fire_trap[1] = { 30, 1.5 }
	self.skill_descs.more_fire_power.multibasic = "4"
	self.skill_descs.more_fire_power.multibasic2 = "6"
	self.skill_descs.more_fire_power.multipro = "40"
	self.skill_descs.more_fire_power.multipro2 = "6"

	-- Powder Keg
	self.values.weapon.explosive_range_multiplier = { 1.2 }
	self.definitions.weapon_explosive_range_multiplier = {
		name_id = "menu_player_explosive_range_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "explosive_range_multiplier",
			synced = true,
			category = "weapon",
		},
	}
	self.values.weapon.explosive_curve_multiplier = { 0.8 }
	self.definitions.weapon_explosive_curve_multiplier = {
		name_id = "menu_weapon_explosive_curve_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "explosive_curve_multiplier",
			synced = true,
			category = "weapon",
		},
	}
	self.values.weapon.explosive_tank_shield_damage_multiplier = { 1.5 }
	self.definitions.weapon_explosive_tank_shield_damage_multiplier = {
		name_id = "menu_weapon_explosive_tank_shield_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "explosive_tank_shield_damage_multiplier",
			synced = true,
			category = "weapon",
		},
	}
	self.skill_descs.kick_starter.multibasic = "20%"
	self.skill_descs.kick_starter.multipro = "50%"

	-- Carpet Bombing
	self.cluster_grenade_damage_multiplier = 0.25
	self.values.weapon.explosive_cluster_grenades = { true }
	self.definitions.weapon_explosive_cluster_grenades = {
		name_id = "menu_player_explosive_cluster_grenades",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "explosive_cluster_grenades",
			synced = true,
			category = "weapon",
		},
	}
	self.definitions.player_extra_throwables_multiplier = {
		name_id = "menu_player_extra_throwables_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "extra_throwables_multiplier",
			category = "player",
		},
	}
	self.values.player.extra_throwables_multiplier = { 2 }
	self.values.weapon.launchers_allow_clusters = { true }
	self.definitions.weapon_launchers_allow_clusters = {
		name_id = "menu_player_launchers_allow_clusters",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "launchers_allow_clusters",
			synced = true,
			category = "weapon",
		},
	}
	-- unused upgrade
	-- self.values.weapon.cluster_incendiary_grenades = { true }
	-- self.definitions.weapon_cluster_incendiary_grenades = {
	-- 	name_id = "menu_player_cluster_incendiary_grenades",
	-- 	category = "feature",
	-- 	upgrade = {
	-- 		value = 1,
	-- 		upgrade = "cluster_incendiary_grenades",
	-- 		synced = true,
	-- 		category = "weapon",
	-- 	},
	-- }
	self.skill_descs.fire_trap.multibasic = "4"
	self.skill_descs.fire_trap.multibasic2 = "3m"
	self.skill_descs.fire_trap.multibasic3 = "25%"
	self.skill_descs.fire_trap.multibasic4 = "100%"
	self.skill_descs.fire_trap.multipro = "30"
	self.skill_descs.fire_trap.multipro2 = "4"

	-- Steady Grip
	self.values.weapon.moving_recoil_penalty_reduction = { 0.8 }
	self.definitions.weapon_moving_recoil_penalty_reduction = {
		name_id = "menu_weapon_moving_recoil_penalty_reduction",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "moving_recoil_penalty_reduction",
			category = "weapon",
		},
	}
	self.values.player.stability_increase_bonus_1[1] = 1
	self.skill_descs.steady_grip.multibasic = "4"
	self.skill_descs.steady_grip.multipro = "20%"

	-- Oppressor
	self.values.player.enemy_on_hit_extra_panic = { true }
	self.definitions.player_enemy_on_hit_extra_panic = {
		name_id = "menu_player_enemy_on_hit_extra_panic",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "enemy_on_hit_extra_panic",
			category = "player",
		},
	}
	self.values.player.enemy_panic_damage_multiplier = { 1.15 }
	self.definitions.player_enemy_panic_damage_multiplier = {
		name_id = "menu_player_enemy_panic_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "enemy_panic_damage_multiplier",
			category = "player",
		},
	}
	self.skill_descs.heavy_impact.multipro = "15%"

	-- Fire Control
	self.values.weapon.hipfire_spread_penalty_reduction = { 0.8 }
	self.definitions.weapon_hipfire_spread_penalty_reduction = {
		name_id = "menu_weapon_hipfire_spread_penalty_reduction",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "hipfire_spread_penalty_reduction",
			category = "weapon",
		},
	}
	self.values.weapon.moving_spread_multiplier = { 0.75 }
	self.definitions.weapon_moving_spread_multiplier = {
		name_id = "menu_weapon_moving_spread_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "moving_spread_multiplier",
			category = "weapon",
		},
	}
	self.skill_descs.fire_control.multibasic = "20%"
	self.skill_descs.fire_control.multipro = "25%"

	-- Sleight of Hand
	self.values.lmg.reload_speed_multiplier = { 1.25 }
	self.values.smg.reload_speed_multiplier = { 1.25 }
	self.values.minigun.reload_speed_multiplier = { 1.25 }
	self.definitions.minigun_reload_speed_multiplier = {
		name_id = "menu_minigun_reload_speed_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "reload_speed_multiplier",
			category = "minigun",
		},
	}
	self.values.player.automatic_faster_reload.target_enemies = 3
	self.values.player.automatic_faster_reload.max_reload_increase = 1.4
	self.skill_descs.shock_and_awe.multibasic = "25%"
	self.skill_descs.shock_and_awe.multipro = "3"
	self.skill_descs.shock_and_awe.multipro2 = "40%"

	-- Spray N' Pray
	self.definitions.minigun_spray_recoil_multiplier = {
		name_id = "menu_minigun_spray_recoil_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "spray_recoil_multiplier",
			category = "minigun",
		},
	}
	self.values.minigun.spray_recoil_multiplier = {
		0.01,
	}
	self.definitions.lmg_spray_recoil_multiplier = {
		name_id = "menu_lmg_spray_recoil_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "spray_recoil_multiplier",
			category = "lmg",
		},
	}
	self.values.lmg.spray_recoil_multiplier = {
		0.02,
	}
	self.definitions.smg_spray_recoil_multiplier = {
		name_id = "menu_smg_spray_recoil_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "spray_recoil_multiplier",
			category = "smg",
		},
	}
	self.values.smg.spray_recoil_multiplier = {
		0.03,
	}
	self.definitions.minigun_spray_damage_multiplier = {
		name_id = "menu_minigun_spray_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "spray_damage_multiplier",
			category = "minigun",
		},
	}
	self.values.minigun.spray_damage_multiplier = {
		0.01,
	}
	self.definitions.lmg_spray_damage_multiplier = {
		name_id = "menu_lmg_spray_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "spray_damage_multiplier",
			category = "lmg",
		},
	}
	self.values.lmg.spray_damage_multiplier = {
		0.02,
	}
	self.definitions.smg_spray_damage_multiplier = {
		name_id = "menu_smg_spray_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "spray_damage_multiplier",
			category = "smg",
		},
	}
	self.values.smg.spray_damage_multiplier = {
		0.03,
	}
	self.spray_n_pray_values = {
		max_recoil_reduction = 0.5,
		max_dmg_increase = 1.5,
		grace_period = 1,
	}
	self.skill_descs.fast_fire.multibasic = "50%"
	self.skill_descs.fast_fire.multibasic2 = "1"
	self.skill_descs.fast_fire.multipro = "50%"
	self.skill_descs.fast_fire.multipro2 = "1"

	-- Body Expertise
	self.values.player.no_movement_penalty = { true }
	self.definitions.player_no_movement_penalty = {
		name_id = "menu_player_no_movement_penalty",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "no_movement_penalty",
			category = "player",
		},
	}
	self.values.weapon.automatic_head_shot_add[1] = 0.6
	self.skill_descs.body_expertise.multipro = "60%"

	-- Ghost --

	-- Cat Burglar
	self.values.player.less_noise_multiplier = { 0.5 }
	self.definitions.player_less_noise_multiplier = {
		name_id = "menu_player_less_noise_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "less_noise_multiplier",
			category = "player",
		},
	}
	self.values.player.armor_absorbs_fall_damage = { true }
	self.definitions.player_armor_absorbs_fall_damage = {
		name_id = "menu_player_armor_absorbs_fall_damage",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "armor_absorbs_fall_damage",
			category = "player",
		},
	}
	self.values.player.fall_damage_noise_multiplier = { 0.5 }
	self.definitions.player_fall_damage_noise_multiplier = {
		name_id = "menu_player_fall_damage_noise_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "fall_damage_noise_multiplier",
			category = "player",
		},
	}
	self.skill_descs.cleaner.multibasic = "50%"
	self.skill_descs.cleaner.multipro = "50%"

	-- Logistician
	self.values.player.pick_lock_easy_speed_multiplier[1] = 0.5
	self.skill_descs.second_chances.multibasic = "50%"
	self.skill_descs.second_chances.multipro = "50%"

	-- Kleptomaniac
	self.values.player.extra_mission_pickups_multiplier = { 2 }
	self.definitions.player_extra_mission_pickups_multiplier = {
		name_id = "menu_player_extra_mission_pickups_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "extra_mission_pickups_multiplier",
			category = "player",
		},
	}

	-- Sixth Sense
	self.values.player.standstill_omniscience = {
		{
			outside_of_whisper_mode = false,
			all_at_once = false,
			start_t = 3,
			interval_t = 3,
			sense_radius = 1000,
			target_resense_t = 15,
		},
		{
			outside_of_whisper_mode = true,
			all_at_once = true,
			start_t = 3,
			interval_t = 3,
			sense_radius = 1200,
			target_resense_t = 0,
		},
	}
	self.definitions.player_standstill_omniscience_2 = {
		name_id = "menu_player_standstill_omniscience_2",
		category = "feature",
		upgrade = {
			value = 2,
			upgrade = "standstill_omniscience",
			category = "player",
		},
	}
	self.skill_descs.jail_workout.multibasic = "10"
	self.skill_descs.jail_workout.multibasic2 = "3"
	self.skill_descs.jail_workout.multipro = "12"
	self.skill_descs.jail_workout.multipro2 = "3"

	-- ECM Blackout
	self.values.ecm_jammer.quantity[1] = 2
	self.ecm_jammer_comms_jamming_multiplier = 0.2
	self.values.ecm_jammer.blocks_snipers = { true }
	self.definitions.ecm_jammer_blocks_snipers = {
		name_id = "menu_ecm_jammer_blocks_snipers",
		category = "equipment_upgrade",
		upgrade = {
			value = 1,
			upgrade = "blocks_snipers",
			synced = true,
			category = "ecm_jammer",
		},
	}
	self.values.ecm_jammer.affects_police_comms = { true }
	self.definitions.ecm_jammer_affects_police_comms = {
		name_id = "menu_ecm_jammer_affects_police_comms",
		category = "equipment_upgrade",
		upgrade = {
			value = 1,
			upgrade = "affects_police_comms",
			synced = true,
			category = "ecm_jammer",
		},
	}
	self.skill_descs.ecm_2x.multibasic = "2"
	self.skill_descs.ecm_2x.multipro = "80%"

	-- Background Threat
	self.values.player.detection_risk_transparency = {
		{
			1,
			1,
			"below",
			35,
			10,
		},
	}
	self.definitions.player_detection_risk_transparency = {
		name_id = "menu_player_detection_risk_transparency",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "detection_risk_transparency",
			synced = true,
			category = "player",
		},
	}
	self.values.player.unaware_of_aggressor_damage_multiplier = { 1.5 }
	self.definitions.player_unaware_of_aggressor_damage_multiplier = {
		name_id = "menu_player_unaware_of_aggressor_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "unaware_of_aggressor_damage_multiplier",
			category = "player",
		},
	}
	self.skill_descs.chameleon.multibasic = "1"
	self.skill_descs.chameleon.multibasic2 = "1"
	self.skill_descs.chameleon.multibasic3 = "35"
	self.skill_descs.chameleon.multibasic4 = "10"
	self.skill_descs.chameleon.multibasic5 = "5%"
	self.skill_descs.chameleon.multipro = "50%"

	-- Athlete
	self.values.player.stamina_regen_timer_multiplier[1] = 0.85
	self.values.player.stamina_regen_multiplier[1] = 1.15
	self.skill_descs.sprinter.multibasic = "15%"
	self.skill_descs.sprinter.multipro = "10%"

	-- Duck and Cover
	self.values.player.stamina_regen_multiplier_crouched = { 1.33 }
	self.definitions.player_stamina_regen_multiplier_crouched = {
		name_id = "menu_player_stamina_regen_multiplier_crouched",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "stamina_regen_multiplier_crouched",
			category = "player",
		},
	}
	self.values.player.crouch_dodge_chance[1] = 0.1
	self.skill_descs.awareness.multibasic = "33%"
	self.skill_descs.awareness.multipro = "10%"

	-- Sprinter
	self.values.player.can_sprint_swap = { true }
	self.definitions.player_can_sprint_swap = {
		name_id = "menu_player_can_sprint_swap",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "can_sprint_swap",
			category = "player",
		},
	}
	self.values.player.on_zipline_dodge_chance[1] = 0.1
	self.skill_descs.optic_illusions.multibasic = "15%"
	self.skill_descs.optic_illusions.multipro = "10%"

	-- Second Wind
	self.definitions.cooldown_dodge_on_armor_break = {
		name_id = "menu_cooldown_dodge_on_armor_break",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "dodge_on_armor_break",
			category = "cooldown",
		},
	}
	self.values.cooldown.dodge_on_armor_break = { { 1, 10 } }
	self.values.player.armor_break_dodge = { 0.1 }
	self.values.temporary.damage_speed_multiplier = { { 1.2, 5 } }
	self.skill_descs.dire_need.multibasic = "20%"
	self.skill_descs.dire_need.multibasic2 = "5"
	self.skill_descs.dire_need.multipro = "10%"
	self.skill_descs.dire_need.multipro2 = "10"

	-- Shockproof
	self.values.player.weaker_tase_effect = { 0.33 }
	self.definitions.player_weaker_tase_effect = {
		name_id = "menu_weaker_tase_effect",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "weaker_tase_effect",
			category = "player",
		},
	}
	self.skill_descs.insulation.multibasic = "33%"

	-- Sneaky Bastard
	self.values.player.detection_risk_add_dodge_chance[1] = { 0.01, 1, "below", 35, 0.1 }
	self.values.cooldown.dodge_replenish_armor = { { 1, 10 } }
	self.definitions.cooldown_dodge_replenish_armor = {
		name_id = "menu_cooldown_dodge_replenish_armor",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "dodge_replenish_armor",
			category = "cooldown",
		},
	}
	self.skill_descs.jail_diet.multibasic2 = "1"
	self.skill_descs.jail_diet.multipro = "10"

	-- Eagle Eye
	self.values.player.marked_distance_mul[1] = 2
	self.skill_descs.scavenger.multibasic = "2"

	-- Resilient Assault
	self.values.cooldown.armor_depleted_mark_culprit = { { 1, 10 } }
	self.definitions.cooldown_armor_depleted_mark_culprit = {
		name_id = "menu_cooldown_armor_depleted_mark_culprit",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "armor_depleted_mark_culprit",
			category = "cooldown",
		},
	}
	self.values.player.armor_depleted_stagger_shot[1] = 4
	self.skill_descs.thick_skin.multibasic = "10"
	self.skill_descs.thick_skin.multipro = "4"

	-- The Professional
	self.values.weapon.silencer_enter_steelsight_speed_multiplier[1] = 1.25
	self.skill_descs.silence_expert.multibasic = "25%"
	self.skill_descs.silence_expert.multipro = "1"
	self.skill_descs.silence_expert.multipro2 = "2"

	-- HVT
	self.values.player.marked_inc_dmg_distance[1][2] = 1.2
	self.values.player.marked_enemy_damage_mul = 1.3
	self.skill_descs.hitman.multibasic = "20%"
	self.skill_descs.hitman.multibasic2 = "10"
	self.skill_descs.hitman.multipro = "30%"
	self.skill_descs.hitman.multipro2 = "100%"

	-- Silent Killer
	self.definitions.weapon_silencer_damage_multiplier = {
		category = "feature",
		name_id = "silencer_damage_multiplier",
		upgrade = {
			category = "weapon",
			upgrade = "silencer_damage_multiplier",
			value = 1,
		},
	}
	self.definitions.weapon_armor_piercing_chance_silencer = {
		category = "feature",
		name_id = "armor_piercing_chance_silencer",
		upgrade = {
			category = "weapon",
			upgrade = "armor_piercing_chance_silencer",
			value = 1,
		},
	}
	self.values.weapon.silencer_spread_index_addend[1] = 1
	self.values.weapon.silencer_recoil_index_addend[1] = 1
	self.values.weapon.armor_piercing_chance_silencer[1] = 0.3
	self.values.weapon.silencer_damage_multiplier[1] = 1.2
	self.skill_descs.backstab.multibasic = "4"
	self.skill_descs.backstab.multibasic2 = "30%"
	self.skill_descs.backstab.multipro = "20%"

	-- Low Blow
	self.values.player.detection_risk_add_crit_chance[1] = { 0.02, 1, "below", 35, 0.2 }
	self.definitions.weapon_extra_crit_damage_mul = {
		category = "feature",
		name_id = "extra_crit_damage_mul",
		upgrade = {
			category = "weapon",
			upgrade = "extra_crit_damage_mul",
			value = 1,
		},
	}
	self.values.player.base_critical_hit_damage_multiplier = 1.5
	self.values.player.critical_hit_chance[1] = 0.3
	self.values.weapon.extra_crit_damage_mul = { 0.5 }
	self.skill_descs.unseen_strike.multibasic = "2%"
	self.skill_descs.unseen_strike.multibasic2 = "1"
	self.skill_descs.unseen_strike.multibasic3 = "35"
	self.skill_descs.unseen_strike.multibasic4 = "20%"
	self.skill_descs.unseen_strike.multibasic5 = "150%"
	self.skill_descs.unseen_strike.multipro = "30%"
	self.skill_descs.unseen_strike.multipro2 = "50%"

	-- Fugitive --

	-- Equilibrium
	self.values.weapon.steelsight_move_speed_penalty_multiplier = { 0.8 }
	self.definitions.weapon_steelsight_move_speed_penalty_multiplier = {
		incremental = true,
		name_id = "menu_weapon_steelsight_move_speed_penalty_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "steelsight_move_speed_penalty_multiplier",
			category = "weapon",
		},
	}
	self.values.weapon.enter_steelsight_speed_multiplier[1] = 1.3
	self.skill_descs.equilibrium.multibasic = "20%"
	self.skill_descs.equilibrium.multipro = "30%"

	-- Field Operator
	self.definitions.player_can_autoreload = {
		name_id = "menu_player_can_autoreload",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "can_autoreload",
			category = "player",
		},
	}
	self.values.player.can_autoreload = { true }
	self.values.weapon.swap_speed_multiplier[1] = 1.33
	self.skill_descs.dance_instructor.multibasic = "25%"
	self.skill_descs.dance_instructor.multipro = "33%"

	-- In a Rush
	self.values.player.empty_reload_move_speed_multiplier = { 1.2 }
	self.definitions.player_empty_reload_move_speed_multiplier = {
		name_id = "menu_player_empty_reload_move_speed_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "empty_reload_move_speed_multiplier",
			category = "player",
		},
	}
	self.values.weapon.empty_reload_speed_multiplier = { 1.2 }
	self.definitions.weapon_empty_reload_speed_multiplier = {
		name_id = "menu_weapon_empty_reload_speed_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "empty_reload_speed_multiplier",
			category = "weapon",
		},
	}
	--[[
	self.values.player.sidearms_reload_primary = {
		{
			kills = 3,
			max_time = 3,
		},
	}
	self.definitions.player_sidearms_reload_primary = {
		name_id = "menu_player_sidearms_reload_primary",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "sidearms_reload_primary",
			category = "player",
		},
	}
	]]
	self.skill_descs.akimbo.multibasic = "20%"
	self.skill_descs.akimbo.multipro = "20%"

	-- Trigger Overdrive
	self.values.pistol.stacked_reload_bonus = {
		{
			max_stacks = 6,
			reload_bonus = 0.075,
			max_time = 3,
		},
	}
	self.definitions.pistol_stacked_reload_bonus = {
		name_id = "menu_pistol_stacked_reload_bonus",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "stacked_reload_bonus",
			category = "pistol",
		},
	}
	self.values.pistol.stacked_accuracy_bonus = {
		{
			max_stacks = 4,
			accuracy_bonus = 0.12,
			max_time = 6,
		},
	}
	self.skill_descs.gun_fighter.multibasic = "7.5%"
	self.skill_descs.gun_fighter.multibasic2 = "3"
	self.skill_descs.gun_fighter.multibasic3 = "6"
	self.skill_descs.gun_fighter.multipro = "12%"
	self.skill_descs.gun_fighter.multipro2 = "6"
	self.skill_descs.gun_fighter.multipro3 = "4"

	-- Deadeye
	self.values.revolver.headshot_chain_instant_reload = {
		{
			headshots = 4,
		},
	}
	self.definitions.revolver_headshot_chain_instant_reload = {
		name_id = "menu_revolver_headshot_chain_instant_reload",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "headshot_chain_instant_reload",
			category = "revolver",
		},
	}
	self.values.revolver.headshot_chain_ammo_restore = {
		{
			headshots = 4,
			max_time = 10,
			ammo_restore_percentage = 0.2,
		},
	}
	self.definitions.revolver_headshot_chain_ammo_restore = {
		name_id = "menu_revolver_headshot_chain_ammo_restore",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "headshot_chain_ammo_restore",
			category = "revolver",
		},
	}
	self.skill_descs.expert_handling.multibasic = "4"
	self.skill_descs.expert_handling.multipro = "4"
	self.skill_descs.expert_handling.multipro2 = "10"
	self.skill_descs.expert_handling.multipro3 = "20%"

	-- Mag-Dumping Interest
	self.values.player.sidearm_magdump_damage_rampup = { true }
	self.definitions.player_sidearm_magdump_damage_rampup = {
		name_id = "menu_player_sidearm_magdump_damage_rampup",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "sidearm_magdump_damage_rampup",
			category = "player",
		},
	}
	self.values.player.sidearm_ricochet_damage = {
		{
			radius = 500,
			times = 1,
			damage_factor = 1,
			shots_to_activate = 4,
		},
	}
	self.definitions.player_sidearm_ricochet_damage = {
		name_id = "menu_player_sidearm_ricochet_damage",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "sidearm_ricochet_damage",
			category = "player",
		},
	}
	--[[
	self.values.temporary.sidearm_pullout_damage_multiplier = { { 1.5, 5 } }
	self.definitions.temporary_sidearm_pullout_damage_multiplier = {
		name_id = "menu_temporary_sidearm_pullout_damage_multiplier",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "sidearm_pullout_damage_multiplier",
			category = "temporary",
		},
	}
	self.values.temporary.sidearm_reload_damage_multiplier = { { 2, 5 } }
	self.definitions.temporary_sidearm_reload_damage_multiplier = {
		name_id = "menu_temporary_sidearm_reload_damage_multiplier",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "sidearm_reload_damage_multiplier",
			category = "temporary",
		},
	}
	self.values.cooldown.sidearm_reload_damage_multiplier = { { 1, 15 } }
	self.definitions.cooldown_sidearm_reload_damage_multiplier = {
		name_id = "menu_cooldown_sidearm_reload_damage_multiplier",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "sidearm_reload_damage_multiplier",
			category = "cooldown",
		},
	}
	]]
	self.skill_descs.trigger_happy.multibasic = "100%"
	self.skill_descs.trigger_happy.multibasic2 = "50%"
	self.skill_descs.trigger_happy.multipro = "4th"
	self.skill_descs.trigger_happy.multipro2 = "5m"
	self.skill_descs.trigger_happy.multipro3 = "100%"

	-- Tough Guy
	self.definitions.player_swap_weapon_when_downed = {
		name_id = "menu_player_swap_weapon_when_downed",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "swap_weapon_when_downed",
			category = "player",
		},
	}
	self.values.player.swap_weapon_when_downed = { true }

	-- Quick Fix
	self.values.first_aid_kit.movement_speed_upgrade = {
		true,
	}
	self.definitions.first_aid_kit_movement_speed_upgrade = {
		name_id = "menu_first_aid_kit_movement_speed_upgrade",
		category = "equipment_upgrade",
		upgrade = {
			value = 1,
			upgrade = "movement_speed_upgrade",
			category = "first_aid_kit",
		},
	}
	self.values.temporary.first_aid_movement_speed_multiplier = { { 1.15, 10 } }
	self.definitions.temporary_first_aid_movement_speed_multiplier = {
		name_id = "menu_temporary_first_aid_movement_speed_multiplier",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "first_aid_movement_speed_multiplier",
			category = "temporary",
		},
	}
	self.values.temporary.first_aid_damage_reduction[1] = { 0.8, 10 }
	self.skill_descs.running_from_death.multibasic = "15%"
	self.skill_descs.running_from_death.multibasic2 = "10"
	self.skill_descs.running_from_death.multipro = "20%"
	self.skill_descs.running_from_death.multipro2 = "10"

	-- More Blood to Bleed
	self.definitions.player_health_multiplier = {
		name_id = "menu_player_health_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "health_multiplier",
			category = "player",
		},
	}
	self.values.player.health_multiplier = { 1.15 }
	self.skill_descs.up_you_go.multibasic = "50%"
	self.skill_descs.up_you_go.multipro = "15%"

	-- Uppers
	self.definitions.first_aid_kit_hot_regen_1 = {
		name_id = "menu_first_aid_kit_hot_regen_1",
		category = "equipment_upgrade",
		upgrade = {
			value = 1,
			upgrade = "first_aid_kit_hot_regen",
			category = "first_aid_kit",
		},
	}
	self.definitions.player_first_aid_health_regen = {
		name_id = "menu_temporary_first_aid_health_regen",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "first_aid_health_regen",
			category = "temporary",
		},
	}
	self.values.player.uppers_cooldown = 30
	self.values.first_aid_kit.first_aid_kit_hot_regen = { true }
	self.values.temporary.first_aid_health_regen = { { 0.8, 60.1 } }
	self.skill_descs.feign_death.multibasic = "8"
	self.skill_descs.feign_death.multibasic2 = "5"
	self.skill_descs.feign_death.multibasic3 = "60"
	self.skill_descs.feign_death.multipro = "5"
	self.skill_descs.feign_death.multipro2 = "30"

	-- Swan Song
	self.values.player.bleedout_timer_multiplier = { 1.33 }
	self.definitions.player_bleedout_timer_multiplier = {
		name_id = "menu_player_bleedout_timer_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "bleedout_timer_multiplier",
			category = "player",
		},
	}
	self.values.temporary.berserker_damage_multiplier[1] = { 1, 10 }
	self.berserker_movement_speed_multiplier = 0.6
	self.skill_descs.perseverance.multibasic = "33%"
	self.skill_descs.perseverance.multipro = "10"
	self.skill_descs.perseverance.multipro2 = "40%"

	-- Messiah
	self.values.player.bleedout_damage_multiplier = { 2 }
	self.definitions.player_bleedout_damage_multiplier = {
		name_id = "menu_player_bleedout_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "bleedout_damage_multiplier",
			category = "player",
		},
	}
	self.values.player.messiah_revive_from_bleed_out[1] = 3
	self.values.messiah_panic = { { chance = 1, area = 10000, amount = "panic" } }
	self.skill_descs.messiah.multibasic = "100%"
	self.skill_descs.messiah.multipro = "3"

	-- Underdog
	self.skill_descs.martial_arts.multibasic = "18"
	self.skill_descs.martial_arts.multibasic2 = "15%"
	self.skill_descs.martial_arts.multibasic3 = "7"
	self.skill_descs.martial_arts.multipro = "18"
	self.skill_descs.martial_arts.multipro2 = "10%"
	self.skill_descs.martial_arts.multipro3 = "7"

	-- Bloodthirst
	self.values.player.non_special_melee_multiplier[1] = 1.33
	self.values.player.melee_damage_multiplier[1] = 1.33
	self.values.player.melee_knockdown_mul[1] = 1.33
	self.values.player.melee_damage_stacking = { { max_multiplier = 8, melee_multiplier = 0.25 } }
	self.skill_descs.bloodthirst.multibasic = "33%"
	self.skill_descs.bloodthirst.multibasic2 = "33%"
	self.skill_descs.bloodthirst.multipro = "25%"
	self.skill_descs.bloodthirst.multipro2 = "800%"

	-- Pumping Iron
	self.values.melee.faster_reswing = { 0.667 } -- omg six seven
	self.definitions.melee_faster_reswing = {
		name_id = "menu_melee_faster_reswing",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "faster_reswing",
			category = "melee",
		},
	}
	self.values.player.run_and_melee = { true }
	self.definitions.player_run_and_melee = {
		name_id = "menu_player_run_and_melee",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "run_and_melee",
			category = "player",
		},
	}
	self.skill_descs.steroids.multibasic = "50%"

	-- Shock and Awe
	self.values.cooldown.melee_dozer_knock = { { 1, 30 } }
	self.definitions.cooldown_melee_dozer_knock = {
		name_id = "menu_cooldown_melee_dozer_knock",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "melee_dozer_knock",
			category = "cooldown",
		},
	}
	self.skill_descs.drop_soap.multipro = "30"

	-- Berserker
	self.definitions.player_berserker_hit_stacking = {
		name_id = "menu_player_berserker_hit_stacking",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "berserker_hit_stacking",
			category = "player",
		},
	}
	self.values.player.berserker_hit_stacking = {
		{
			stacks_per_hit = 1,
			max_stacks = 20,
			stack_decay_t = 1,
		},
	}
	self.values.player.berserker_melee_damage_addend = { 0.05 }
	self.definitions.player_berserker_melee_damage_addend = {
		name_id = "menu_player_berserker_melee_damage_addend",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "berserker_melee_damage_addend",
			category = "player",
		},
	}
	self.values.player.berserker_ranged_damage_addend = { 0.025 }
	self.definitions.player_berserker_ranged_damage_addend = {
		name_id = "menu_player_berserker_ranged_damage_addend",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "berserker_ranged_damage_addend",
			category = "player",
		},
	}

	self.skill_descs.wolverine.multibasic = "5%"
	self.skill_descs.wolverine.multibasic2 = "20"
	self.skill_descs.wolverine.multibasic3 = "1"
	self.skill_descs.wolverine.multipro = "2.5%"
	self.skill_descs.wolverine.multipro2 = "20"
	self.skill_descs.wolverine.multipro3 = "1"

	-- Frenzy
	self.values.cooldown.melee_attack_frenzy = { { 1, 20 } }
	self.definitions.cooldown_melee_attack_frenzy = {
		name_id = "menu_cooldown_melee_attack_frenzy",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "melee_attack_frenzy",
			category = "cooldown",
		},
	}
	self.values.frenzy_guaranteed_armor_regen_timer = 2
	self.values.temporary.frenzy_guaranteed_armor_regen = { { true, 6 } }
	self.definitions.temporary_frenzy_guaranteed_armor_regen = {
		name_id = "menu_temporary_frenzy_guaranteed_armor_regen",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "frenzy_guaranteed_armor_regen",
			category = "temporary",
		},
	}
	self.values.temporary.frenzy_damage_reduction = { { 0.75, 6 } }
	self.definitions.temporary_frenzy_damage_reduction = {
		name_id = "menu_temporary_frenzy_damage_reduction",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "frenzy_damage_reduction",
			category = "temporary",
		},
	}
	self.values.player.cooldown_reset_frenzy = { true }
	self.definitions.player_cooldown_reset_frenzy = {
		name_id = "menu_player_cooldown_reset_frenzy",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "cooldown_reset_frenzy",
			category = "player",
		},
	}
	self.skill_descs.frenzy.multibasic = "2"
	self.skill_descs.frenzy.multibasic2 = "25%"
	self.skill_descs.frenzy.multibasic3 = "6"
	self.skill_descs.frenzy.multibasic4 = "20"
	self.skill_descs.frenzy.multipro = "20"

	-- Perk Decks
	-------------

	-- Crew Chief
	self.definitions.team_resource_trading_health = {
		category = "team",
		name_id = "resource_trading_health",
		upgrade = {
			category = "player",
			upgrade = "resource_trading_health",
			value = 1,
		},
	}
	self.values.team.player.resource_trading_health = { { 0.15, 0.2, 0.25 } }
	self.definitions.team_civilian_hostage_speed_bonus = {
		category = "team",
		name_id = "civilian_hostage_speed_bonus",
		upgrade = {
			category = "player",
			upgrade = "civilian_hostage_speed_bonus",
			value = 1,
		},
	}
	self.values.team.player.civilian_hostage_speed_bonus = { 1.5 }
	self.definitions.player_extra_hostages_chief = {
		category = "feature",
		name_id = "menu_player_extra_hostages_chief",
		upgrade = {
			category = "player",
			upgrade = "extra_hostages_chief",
			value = 1,
		},
	}
	self.values.player.extra_hostages_chief = { 2 }
	self.values.player.passive_intimidate_range_mul[1] = 1.5
	self.definitions.team_resource_trading_ammo = {
		category = "team",
		name_id = "resource_trading_ammo",
		upgrade = {
			category = "player",
			upgrade = "resource_trading_ammo",
			value = 1,
		},
	}
	self.values.team.player.resource_trading_ammo = { { 3, 4, 5 } }
	self.values.team.health.hostage_multiplier[1] = 1.05
	self.definitions.team_resource_trading_assault_delay = {
		category = "team",
		name_id = "resource_trading_assault_delay",
		upgrade = {
			category = "player",
			upgrade = "resource_trading_assault_delay",
			value = 1,
		},
	}
	self.values.team.player.resource_trading_assault_delay = { { 5, 10, 15 } }
	self.resource_trade_assault_delay_balance_multiplier = { 2, 1, 1, 1 }
	self.values.team.player.resource_trading_no_downs = { true }
	self.definitions.team_resource_trading_no_downs = {
		category = "team",
		name_id = "resource_trading_no_downs",
		upgrade = {
			category = "player",
			upgrade = "resource_trading_no_downs",
			value = 1,
		},
	}
	self.values.team.player.resource_trading_before_first_assault = { true }
	self.definitions.team_resource_trading_before_first_assault = {
		category = "team",
		name_id = "resource_trading_before_first_assault",
		upgrade = {
			category = "player",
			upgrade = "resource_trading_before_first_assault",
			value = 1,
		},
	}
	self.specialization_descs[1][1].multiperk = "15%"
	self.specialization_descs[1][1].multiperk2 = "20%"
	self.specialization_descs[1][1].multiperk3 = "25%"
	self.specialization_descs[1][1].multiperk4 = "1st"
	self.specialization_descs[1][1].multiperk5 = "2nd"
	self.specialization_descs[1][1].multiperk6 = "3rd"
	self.specialization_descs[1][3].multiperk = "2"
	self.specialization_descs[1][3].multiperk2 = "50%"
	self.specialization_descs[1][3].multiperk3 = "50%"
	self.specialization_descs[1][5].multiperk = "3"
	self.specialization_descs[1][5].multiperk2 = "4"
	self.specialization_descs[1][5].multiperk3 = "5"
	self.specialization_descs[1][5].multiperk4 = "1st"
	self.specialization_descs[1][5].multiperk5 = "2nd"
	self.specialization_descs[1][5].multiperk6 = "3rd"
	self.specialization_descs[1][7].multiperk = "5%"
	self.specialization_descs[1][7].multiperk2 = "4"
	self.specialization_descs[1][9].multiperk = "5"
	self.specialization_descs[1][9].multiperk2 = "10"
	self.specialization_descs[1][9].multiperk3 = "15"
	self.specialization_descs[1][9].multiperk4 = "1st"
	self.specialization_descs[1][9].multiperk5 = "2nd"
	self.specialization_descs[1][9].multiperk6 = "3rd"
	self.specialization_descs[1][9].multiperk7 = "doubled"

	-- Muscle
	self.values.player.uncover_multiplier[1] = 1.25
	self.values.player.health_ratio_invulnerable_ratio = { 0.25 }
	self.values.cooldown.health_ratio_invulnerable = { { 1, 60 } }
	self.definitions.cooldown_health_ratio_invulnerable = {
		name_id = "menu_cooldown_health_ratio_invulnerable",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "health_ratio_invulnerable",
			category = "cooldown",
		},
	}
	self.values.player.extra_health_multiplier = { 1.3, 1.6 }
	self.definitions.player_extra_health_multiplier_1 = {
		name_id = "menu_player_health_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "extra_health_multiplier",
			category = "player",
		},
	}
	self.definitions.player_extra_health_multiplier_2 = {
		name_id = "menu_player_health_multiplier",
		category = "feature",
		upgrade = {
			value = 2,
			upgrade = "extra_health_multiplier",
			category = "player",
		},
	}
	self.values.temporary.health_ratio_invulnerable = { { 1, 2 } }
	self.definitions.temporary_health_ratio_invulnerable = {
		name_id = "menu_temporary_health_ratio_invulnerable",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "health_ratio_invulnerable",
			category = "temporary",
		},
	}
	self.specialization_descs[2][3].multiperk = "30%"
	self.specialization_descs[2][5].multiperk = "25%"
	self.specialization_descs[2][7].multiperk = "25%"
	self.specialization_descs[2][7].multiperk2 = "2"
	self.specialization_descs[2][7].multiperk3 = "60"
	self.specialization_descs[2][9].multiperk = "30%"

	-- Armorer
	self.values.player.armor_regen_timer_multiplier_passive[1] = 0.85
	self.values.player.passive_armor_movement_penalty_multiplier[1] = 0.8
	self.values.player.tier_armor_multiplier[3] = 1.15
	self.values.cooldown.crewmate_damage_reduction = { { 1, 60 } }
	self.definitions.cooldown_crewmate_damage_reduction = {
		name_id = "menu_cooldown_crewmate_damage_reduction",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "crewmate_damage_reduction",
			category = "cooldown",
		},
	}
	self.values.player.armor_break_invulnerable_duration = { 2 }
	self.values.cooldown.armor_break_invulnerable = { { 1, 60 } }
	self.definitions.cooldown_armor_break_invulnerable = {
		name_id = "menu_cooldown_armor_break_invulnerable",
		category = "cooldown",
		upgrade = {
			value = 1,
			upgrade = "armor_break_invulnerable",
			category = "cooldown",
		},
	}
	self.values.temporary.damage_reduction_from_crewmate = { { 0.8, 10 } }
	self.definitions.temporary_damage_reduction_from_crewmate = {
		name_id = "menu_temporary_damage_reduction_from_crewmate",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "damage_reduction_from_crewmate",
			category = "temporary",
		},
	}
	self.specialization_descs[3][1].multiperk = "15%"
	self.specialization_descs[3][3].multiperk = "20%"
	self.specialization_descs[3][5].multiperk = "15%"
	self.specialization_descs[3][7].multiperk = "20%"
	self.specialization_descs[3][7].multiperk2 = "10"
	self.specialization_descs[3][7].multiperk3 = "60"
	self.specialization_descs[3][9].multiperk = "2"
	self.specialization_descs[3][9].multiperk2 = "60"

	-- All dodge decks
	self.values.player.passive_dodge_chance = { 0.05, 0.1, 0.15 }
	self.values.player.tier_dodge_chance = { 0.1, 0.15, 0.2 }
	self.specialization_descs[4][1].multiperk = "5%"
	self.specialization_descs[4][5].multiperk = "5%"
	self.specialization_descs[4][7].multiperk = "5%"
	self.specialization_descs[6][1].multiperk = "5%"
	self.specialization_descs[7][1].multiperk = "10%"
	self.specialization_descs[13][5].multiperk3 = "5%"
	self.specialization_descs[18][5].multiperk = "15%"
	self.specialization_descs[21][5].multiperk2 = "5%"

	-- Rogue Specific
	self.values.temporary.unseen_dodge = {
		{
			0.1,
			6,
		},
	}
	self.definitions.player_unseen_temp_increased_dodge_chance = {
		name_id = "menu_player_unseen_increased_dodge_chance",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "unseen_dodge",
			category = "temporary",
		},
	}
	self.specialization_descs[4][3].multiperk = "4"
	self.specialization_descs[4][3].multiperk2 = "10%"
	self.specialization_descs[4][3].multiperk3 = "6"
	self.specialization_descs[4][9].multiperk = "4"
	self.specialization_descs[4][9].multiperk2 = "20%"
	self.specialization_descs[4][9].multiperk3 = "6"
	self.specialization_descs[4][9].multiperk4 = "150%"

	-- Hitman
	self.definitions.player_chain_hitman_kills = {
		name_id = "menu_player_chain_hitman_kills",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "chain_hitman_kills",
			category = "player",
		},
	}
	self.values.player.chain_hitman_kills = {
		{
			kills = 3,
			max_time = 10,
		},
	}
	self.definitions.temporary_chain_hitman_dodge_1 = {
		name_id = "menu_player_chain_hitman_dodge",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "chain_hitman_dodge",
			category = "temporary",
		},
	}
	self.definitions.temporary_chain_hitman_dodge_2 = {
		name_id = "menu_player_chain_hitman_dodge",
		category = "temporary",
		upgrade = {
			value = 2,
			upgrade = "chain_hitman_dodge",
			category = "temporary",
		},
	}
	self.values.temporary.chain_hitman_dodge = {
		{ 0.1, 10 },
		{ 0.2, 10 },
	}
	self.definitions.temporary_dodge_outnumbered = {
		name_id = "menu_player_dodge_outnumbered",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "dodge_outnumbered",
			category = "temporary",
		},
	}
	self.values.temporary.dodge_outnumbered = { { 0.1, 7 } }
	self.values.player.cheat_death_chance[1] = 0.2
	self.definitions.player_cheat_death_inc = {
		name_id = "menu_player_cheat_death_inc",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "cheat_death_inc",
			category = "player",
		},
	}
	self.values.player.cheat_death_inc = { 0.04 }
	self.specialization_descs[5][1].multiperk = "3"
	self.specialization_descs[5][1].multiperk2 = "10"
	self.specialization_descs[5][1].multiperk3 = "10%"
	self.specialization_descs[5][1].multiperk4 = "10"
	self.specialization_descs[5][3].multiperk = "10%"
	self.specialization_descs[5][5].multiperk = "3"
	self.specialization_descs[5][5].multiperk2 = "10"
	self.specialization_descs[5][5].multiperk3 = "10%"
	self.specialization_descs[5][5].multiperk4 = "10"
	self.specialization_descs[5][7].multiperk = "20%"
	self.specialization_descs[5][9].multiperk = "3"
	self.specialization_descs[5][9].multiperk2 = "10"
	self.specialization_descs[5][9].multiperk3 = "4%"

	-- Crook
	self.values.player.bv_stamina_reduction_multiplier = { 0.7 }
	self.definitions.player_bv_stamina_reduction_multiplier = {
		name_id = "menu_player_bv_stamina_reduction_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "bv_stamina_reduction_multiplier",
			category = "player",
		},
	}
	self.values.player.bv_health_damage_reduction = { 0.75 }
	self.definitions.player_bv_health_damage_reduction = {
		name_id = "menu_player_bv_health_damage_reduction",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "bv_health_damage_reduction",
			category = "player",
		},
	}
	self.values.player.bv_ap_rnds_protection = { true }
	self.definitions.player_bv_ap_rnds_protection = {
		name_id = "menu_player_bv_ap_rnds_protection",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "bv_ap_rnds_protection",
			category = "player",
		},
	}
	self.values.player.level_2_armor_multiplier[1] = 1.25
	self.values.player.level_3_armor_multiplier[1] = 1.25
	self.values.player.level_4_armor_multiplier[1] = 1.25
	self.values.player.bv_no_armor_suppression = { true }
	self.definitions.player_bv_no_armor_suppression = {
		name_id = "menu_player_bv_no_armor_suppression",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "bv_no_armor_suppression",
			category = "player",
		},
	}
	self.specialization_descs[6][1].multiperk = "30%"
	self.specialization_descs[6][3].multiperk = "25%"
	self.specialization_descs[6][7].multiperk = "25%"

	-- Tactician
	self.values.player.near_teammate_damage_multiplier = {
		{
			mul = 0.8,
			range = 700,
		},
	}
	self.definitions.player_near_teammate_damage_multiplier = {
		name_id = "menu_player_near_teammate_damage_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "near_teammate_damage_multiplier",
			category = "player",
		},
	}
	self.drill_time_to_autorepair = 60
	self.drill_electrocution_chance = 0.9
	self.values.player.electrocuting_drill = { true }
	self.definitions.player_electrocuting_drill = {
		name_id = "menu_player_electrocuting_drill",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "electrocuting_drill",
			synced = true,
			category = "player",
		},
	}
	self.values.player.no_secondary_deployable_penalty = { true }
	self.definitions.player_no_secondary_deployable_penalty = {
		name_id = "menu_player_no_secondary_deployable_penalty",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "no_secondary_deployable_penalty",
			category = "player",
		},
	}
	self.specialization_descs[7][1].multiperk = "half"
	self.specialization_descs[7][3].multiperk = "30%"
	self.specialization_descs[7][3].multiperk2 = "3"
	self.specialization_descs[7][5].multiperk = "20%"
	self.specialization_descs[7][5].multiperk2 = "7m"
	self.specialization_descs[7][7].multiperk = "90%"
	self.specialization_descs[7][7].multiperk2 = "60"
	self.specialization_descs[7][9].multiperk = "full"
	self.specialization_descs[7][9].multiperk2 = "100%"

	-- Infiltrator
	self.values.player.melee_kill_health_regen = { 1 }
	self.values.cooldown.melee_kill_health_leech = { { 1, 5 } }
	self.definitions.cooldown_melee_kill_health_leech = {
		name_id = "menu_cooldown_melee_kill_health_leech",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "melee_kill_health_leech",
			category = "cooldown",
		},
	}
	self.specialization_descs[8][9].multiperk = "10"
	self.specialization_descs[8][9].multiperk2 = "5"

	-- Sociopath
	self.on_killshot_cooldown = 2
	self.values.player.killshot_regen_armor_bonus[1] = 2
	self.values.player.melee_kill_armor_regen = { 4 }
	self.values.cooldown.melee_kill_armor_leech = { { 1, 1 } }
	self.definitions.cooldown_melee_kill_armor_leech = {
		name_id = "menu_cooldown_melee_kill_armor_leech",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "melee_kill_armor_leech",
			category = "cooldown",
		},
	}
	self.values.player.killshot_close_regen_armor_bonus[1] = 2
	self.specialization_descs[9][3].multiperk = "20"
	self.specialization_descs[9][3].multiperk2 = "2"
	self.specialization_descs[9][5].multiperk = "40"
	self.specialization_descs[9][5].multiperk2 = "2"
	self.specialization_descs[9][7].multiperk = "20"
	self.specialization_descs[9][7].multiperk2 = "2"

	-- Infil / Socio shared melee card
	self.max_melee_weapon_dmg_mul_stacks = 4
	self.values.melee.stacking_hit_damage_multiplier = {
		1,
		1,
	}
	self.specialization_descs[8][1].multiperk2 = "1"
	self.specialization_descs[8][1].multiperk3 = "100%"
	self.specialization_descs[8][1].multiperk4 = "4"
	self.specialization_descs[9][1].multiperk2 = "1"
	self.specialization_descs[9][1].multiperk3 = "100%"
	self.specialization_descs[9][1].multiperk4 = "4"

	-- Gambler
	self.values.player.pickup_restore_health = { 0.3, 0.6 }
	self.definitions.player_pickup_restore_health_1 = {
		name_id = "menu_player_pickup_restore_health",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "pickup_restore_health",
			category = "player",
		},
	}
	self.loose_ammo_give_team_ratio = 0.25
	self.values.player.pickup_restore_team_ammo = { true }
	self.definitions.player_pickup_restore_team_ammo = {
		name_id = "menu_player_pickup_restore_team_ammo",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "pickup_restore_team_ammo",
			category = "player",
		},
	}
	self.loose_health_give_team_ratio = 0.5
	self.values.player.pickup_restore_team_health = { true }
	self.definitions.player_pickup_restore_team_health = {
		name_id = "menu_player_pickup_restore_team_health",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "pickup_restore_team_health",
			category = "player",
		},
	}
	self.definitions.player_pickup_restore_health_2 = {
		name_id = "menu_player_pickup_restore_health",
		category = "feature",
		upgrade = {
			value = 2,
			upgrade = "pickup_restore_health",
			category = "player",
		},
	}
	self.values.player.increased_pickup_area_gambler = { 2 }
	self.definitions.player_increased_pickup_area_gambler = {
		name_id = "menu_player_increased_pickup_area_gambler",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "increased_pickup_area_gambler",
			category = "player",
		},
	}
	self.specialization_descs[10][1].multiperk = "3"
	self.specialization_descs[10][3].multiperk = "25%"
	self.specialization_descs[10][5].multiperk = "50%"
	self.specialization_descs[10][7].multiperk = "100%"
	self.specialization_descs[10][7].multiperk2 = "20%"
	self.specialization_descs[10][9].multiperk = "100%"

	-- Grinder
	self.damage_to_hot_data.stacking_cooldown = 1
	self.values.player.decreased_drama_hurt = { true }
	self.definitions.player_decreased_drama_hurt = {
		name_id = "menu_player_decreased_drama_hurt",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "decreased_drama_hurt",
			category = "player",
		},
	}
	self.values.player.extra_health_multiplier_weak = { 1.2, 1.4 }
	self.definitions.player_extra_health_multiplier_weak_1 = {
		name_id = "menu_player_health_multiplier_weak_1",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "extra_health_multiplier_weak",
			category = "player",
		},
	}
	self.definitions.player_extra_health_multiplier_weak_2 = {
		name_id = "menu_player_health_multiplier_weak_2",
		category = "feature",
		upgrade = {
			value = 2,
			upgrade = "extra_health_multiplier_weak",
			category = "player",
		},
	}
	self.values.player.body_armor.headshot_regen_health_bonus = {
		{ 1, 3 },
		{ 1.25, 4 },
		{ 1.5, 5 },
		{ 1.75, 6 },
		{ 2.5, 8 },
		{ 3.25, 10 },
		{ 4, 12 },
	}
	self.values.cooldown.headshot_regen_health_bonus = { { 1, 0 } } -- Cooldown set to 0. The body armor value acts as an addend that sets the actual cooldown.
	self.definitions.cooldown_headshot_regen_health_bonus = {
		name_id = "menu_cooldown_headshot_regen_health_bonus",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "headshot_regen_health_bonus",
			category = "cooldown",
		},
	}

	self.values.player.damage_to_hot_extra_ticks[1] = 5
	self.damage_to_hot_data.armors_allowed = { "level_1", "level_2", "level_3", "level_4", "level_5", "level_6", "level_7" }
	self.damage_to_hot_data.add_stack_sources.fire = false
	self.damage_to_hot_data.add_stack_sources.poison = false
	self.damage_to_hot_data.add_stack_sources.swat_van = false
	self.damage_to_hot_data.add_stack_sources.sentry_gun = false

	self.values.player.fall_damage_multiplier = { 0.5 }

	self.specialization_descs[11][1].multiperk = "1"
	self.specialization_descs[11][1].multiperk2 = "0.3"
	self.specialization_descs[11][1].multiperk3 = "3"
	self.specialization_descs[11][1].multiperk4 = "1"
	self.specialization_descs[11][3].multiperk = "20%"
	self.specialization_descs[11][3].multiperk2 = "50%"
	self.specialization_descs[11][7].multiperk = "20%"
	self.specialization_descs[11][9].multiperk = "2"
	self.specialization_descs[11][9].multiperk2 = "0.3"
	self.specialization_descs[11][9].multiperk3 = "4.5"

	-- Yakuza
	self.values.player.damage_health_ratio_multiplier = { 0.30 }
	self.values.player.armor_regen_damage_health_ratio_multiplier[1] = 0.3
	self.values.player.armor_regen_damage_health_ratio_threshold_multiplier[1] = 4
	self.values.player.damage_damage_health_ratio_threshold_multiplier = { 2 }
	self.values.player.dodge_health_ratio_multiplier = { 0.3 }
	self.definitions.player_dodge_health_ratio_multiplier = {
		name_id = "menu_player_dodge_health_ratio_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "dodge_health_ratio_multiplier",
			category = "player",
		},
	}
	self.definitions.player_damage_damage_health_ratio_threshold_multiplier = {
		name_id = "menu_player_damage_damage_health_ratio_threshold_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "damage_damage_health_ratio_threshold_multiplier",
			category = "player",
		},
	}
	self.specialization_descs[12][1].multiperk = "30%"
	self.specialization_descs[12][3].multiperk = "80%"
	self.specialization_descs[12][5].multiperk = "15%"
	self.specialization_descs[12][7].multiperk = "30%"
	self.specialization_descs[12][9].multiperk = "30%"

	-- Ex-President
	self.values.player.body_armor.skill_max_health_store = { 4, 3.75, 3.5, 3.25, 2.5, 1.75, 1 }
	self.values.player.body_armor.skill_kill_change_regenerate_speed = { 5, 4.5, 4, 3.5, 3, 2.5, 2 }
	self.values.player.armor_health_store_amount = { 0.2, 0.4, 0.6 }
	self.values.player.armor_health_store_no_waste = { true }

	self.definitions.player_armor_health_store_no_waste = {
		name_id = "menu_player_armor_health_store_no_waste",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "armor_health_store_no_waste",
			category = "player",
		},
	}

	self.specialization_descs[13][1].multiperk = "2"
	self.specialization_descs[13][3].multiperk = "2"
	self.specialization_descs[13][3].multiperk2 = "10%"
	self.specialization_descs[13][5].multiperk = "50%"
	self.specialization_descs[13][7].multiperk = "2"
	self.specialization_descs[13][7].multiperk2 = "10%"

	-- Maniac
	self.cocaine_stacks_convert_levels = { 600 / 8, 60 }
	self.values.player.cocaine_stack_absorption_multiplier = { 1.5 }
	self.specialization_descs[14][1].multiperk6 = "75"
	self.specialization_descs[14][7].multiperk2 = "60"
	self.specialization_descs[14][9].multiperk = "50%"

	-- Anarchist
	self.values.player.armor_grinding = { {
		{ 1, 2 },
		{ 1.5, 2.5 },
		{ 2, 3 },
		{ 2.5, 3.75 },
		{ 3, 4.5 },
		{ 3.5, 6 },
		{ 4, 8 },
	} }
	self.values.player.health_decrease = { 0.25, 0.5 }
	self.definitions.player_health_decrease_2 = {
		name_id = "menu_player_health_decrease",
		category = "feature",
		upgrade = {
			value = 2,
			upgrade = "health_decrease",
			category = "player",
		},
	}
	self.values.player.level_2_anarchist_armor_multiplier = { 1.1 }
	self.values.player.level_3_anarchist_armor_multiplier = { 1.15 }
	self.values.player.level_4_anarchist_armor_multiplier = { 1.25 }
	self.values.player.level_5_anarchist_armor_multiplier = { 1.4 }
	self.values.player.level_6_anarchist_armor_multiplier = { 1.6 }
	self.values.player.level_7_anarchist_armor_multiplier = { 1.8 }
	self.definitions.player_level_2_anarchist_armor_multiplier = {
		name_id = "menu_player_level_2_anarchist_armor_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "level_2_anarchist_armor_multiplier",
			category = "player",
		},
	}
	self.definitions.player_level_3_anarchist_armor_multiplier = {
		name_id = "menu_player_level_3_anarchist_armor_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "level_3_anarchist_armor_multiplier",
			category = "player",
		},
	}
	self.definitions.player_level_4_anarchist_armor_multiplier = {
		name_id = "menu_player_level_4_anarchist_armor_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "level_4_anarchist_armor_multiplier",
			category = "player",
		},
	}
	self.definitions.player_level_5_anarchist_armor_multiplier = {
		name_id = "menu_player_level_5_anarchist_armor_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "level_5_anarchist_armor_multiplier",
			category = "player",
		},
	}
	self.definitions.player_level_6_anarchist_armor_multiplier = {
		name_id = "menu_player_level_6_anarchist_armor_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "level_6_anarchist_armor_multiplier",
			category = "player",
		},
	}
	self.definitions.player_level_7_anarchist_armor_multiplier = {
		name_id = "menu_player_level_7_anarchist_armor_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "level_7_anarchist_armor_multiplier",
			category = "player",
		},
	}
	self.values.player.headshot_to_armor = { {
		{ 1, 2 },
		{ 1.5, 2.5 },
		{ 2, 3 },
		{ 2.5, 3.75 },
		{ 3, 4.5 },
		{ 3.5, 6 },
		{ 4, 8 },
	} }
	self.definitions.player_headshot_to_armor = {
		name_id = "menu_player_headshot_to_armor",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "headshot_to_armor",
			category = "player",
		},
	}
	self.values.player.damage_to_armor = { {
		{ 1, 2 },
		{ 1.5, 2.5 },
		{ 2, 3 },
		{ 2.5, 3.75 },
		{ 3, 4.5 },
		{ 3.5, 6 },
		{ 4, 8 },
	} }
	self.specialization_descs[15][3].multiperk = "75%"
	self.specialization_descs[15][7].multiperk2 = "50%"

	-- Biker
	self.wild_trigger_time = 16
	self.wild_max_triggers_per_time = 2
	self.values.player.wild_health_amount = { 0.75 }
	self.values.player.less_health_wild_cooldown = {
		{
			1 / 6,
			1,
		},
	}
	self.values.player.less_armor_wild_cooldown = {
		{
			1 / 6,
			1,
		},
	}
	self.specialization_descs[16][1].multiperk = "7.5"
	self.specialization_descs[16][1].multiperk3 = "2"
	self.specialization_descs[16][1].multiperk4 = "16"
	self.specialization_descs[16][5].multiperk = "1/6"
	self.specialization_descs[16][5].multiperk2 = "16"
	self.specialization_descs[16][5].multiperk3 = "1"
	self.specialization_descs[16][9].multiperk = "1/6"
	self.specialization_descs[16][9].multiperk2 = "16"
	self.specialization_descs[16][9].multiperk3 = "1"

	-- Kingpin
	self.chico_injector_criminal_hurt_drama_mul = 0.1
	self.specialization_descs[17][1].multiperk3 = "45"
	self.specialization_descs[17][9].multiperk3 = "5 points"
	self.specialization_descs[17][9].multiperk3 = "1"

	-- Sicario
	self.definitions.player_smoke_grenade_no_armor_suppression = {
		name_id = "menu_smoke_grenade_no_armor_suppression",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "smoke_grenade_no_armor_suppression",
			synced = true,
			category = "player",
		},
	}
	self.values.player.smoke_grenade_no_armor_suppression = { true }
	self.definitions.player_smoke_screen_armor_regen_mul = {
		name_id = "menu_smoke_screen_armor_regen_mul",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "smoke_screen_armor_regen_mul",
			category = "player",
		},
	}
	self.values.player.smoke_screen_armor_regen_mul = { 0.7 }
	self.definitions.player_smoke_grenade_dodge_buff = {
		name_id = "menu_smoke_grenade_dodge_buff",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "smoke_grenade_dodge_buff",
			synced = true,
			category = "player",
		},
	}
	self.values.player.smoke_grenade_dodge_buff = { true }
	self.definitions.player_smoke_screen_dodge_add = {
		name_id = "menu_smoke_screen_dodge_add",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "smoke_screen_dodge_add",
			category = "player",
		},
	}
	self.values.player.smoke_screen_dodge_add = { 0.25 }
	self.definitions.player_smoke_grenade_lingering_effect = {
		name_id = "menu_smoke_grenade_lingering_effect",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "smoke_grenade_lingering_effect",
			synced = true,
			category = "player",
		},
	}
	self.values.player.smoke_grenade_lingering_effect = { 3 }
	self.specialization_descs[18][3].multiperk = "30%"
	self.specialization_descs[18][7].multiperk = "25%"
	self.specialization_descs[18][9].multiperk = "3"

	-- Stoic
	self.values.player.body_armor.damage_control_passive = {
		{ 75, 9 },
		{ 70, 9 },
		{ 65, 9 },
		{ 60, 9 },
		{ 55, 9 },
		{ 50, 9 },
		{ 45, 9 },
	}
	self.values.player.emergency_throwable_regen_speed = {
		{ 1.5, 0.33 },
	}
	self.definitions.player_emergency_throwable_regen_speed = {
		name_id = "menu_player_emergency_throwable_regen_speed",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "emergency_throwable_regen_speed",
			category = "player",
		},
	}

	self.specialization_descs[19][1].multiperk3 = "16"
	self.specialization_descs[19][3].multiperk = "50%"
	self.specialization_descs[19][7].multiperk = "33%"
	self.specialization_descs[19][7].multiperk2 = "50%"

	-- Tag Team
	self.values.player.tag_team_kill_extension = {
		{
			tagged = 0,
			owner = 1.5,
		},
		{
			tagged = 2.5,
			owner = 2.5,
		},
	}
	self.definitions.player_tag_team_kill_extension_1 = {
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "tag_team_kill_extension",
			category = "player",
		},
	}
	self.definitions.player_tag_team_kill_extension_2 = {
		category = "feature",
		upgrade = {
			value = 2,
			upgrade = "tag_team_kill_extension",
			category = "player",
		},
	}
	self.values.player.tag_team_base.kill_health_gain = 0.5
	self.values.player.tag_team_base.tagged_health_gain_ratio = 1
	self.values.player.tag_team_damage_absorption = { { kill_gain = 0.15, max = 0.6 } }
	self.specialization_descs[20][1].multiperk2 = "5"
	self.specialization_descs[20][1].multiperk3 = "5"
	self.specialization_descs[20][1].multiperk4 = "1.5"
	self.specialization_descs[20][5].multiperk = "1.5"
	self.specialization_descs[20][5].multiperk2 = "6"
	self.specialization_descs[20][9].multiperk = "2.5"

	-- Hacker
	self.values.player.pocket_ecm_heal_on_kill = {
		1.5,
	}
	self.values.team.pocket_ecm_heal_on_kill = {
		0.5,
	}
	self.specialization_descs[21][3].multiperk = "10%"
	self.specialization_descs[21][5].multiperk = "15"
	self.specialization_descs[21][7].multiperk = "10%"
	self.specialization_descs[21][9].multiperk = "5"

	-- Leech
	self.copr_ability_cooldown = 60
	self.copr_ability_criminal_hurt_drama_mul = 0.1
	self.copr_high_damage_multiplier = { 6, 2 }
	self.values.player.body_armor.copr_static_damage_ratio = {
		1 / 8,
		1 / 10,
		1 / 12,
		1 / 14,
		1 / 16,
		1 / 18,
		1 / 20,
	}
	self.values.player.body_armor.copr_static_damage_grace_period = {
		0.25,
		0.225,
		0.2,
		0.175,
		0.15,
		0.125,
		0.1,
	}
	self.values.player.body_armor.copr_life_leech_invulnerable = {
		1,
		0.875,
		0.75,
		0.625,
		0.5,
		0.375,
		0.25,
	}
	self.values.player.copr_activate_bonus_health_ratio = { 0.25 }
	self.values.player.copr_out_of_health_move_slow = { 0.4 }
	self.values.player.copr_teammate_heal = { 0.3, 0.6 }

	self.values.temporary.copr_ability_new = deep_clone(self.values.temporary.copr_ability)

	self.definitions.temporary_copr_ability_new_1 = {
		name_id = "menu_temporary_copr_ability_1",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "copr_ability_new",
			synced = true,
			category = "temporary",
		},
	}
	self.definitions.temporary_copr_ability_new_2 = {
		name_id = "menu_temporary_copr_ability_2",
		category = "temporary",
		upgrade = {
			value = 2,
			upgrade = "copr_ability_new",
			synced = true,
			category = "temporary",
		},
	}

	self.specialization_descs[22][1].multiperk = "25%"
	self.specialization_descs[22][1].multiperk2 = "2"
	self.specialization_descs[22][1].multiperk3 = "6"
	self.specialization_descs[22][1].multiperk4 = "60"
	self.specialization_descs[22][3].multiperk2 = "60%"
	self.specialization_descs[22][5].multiperk2 = "3"
	self.specialization_descs[22][7].multiperk = "33%"
	self.specialization_descs[22][7].multiperk2 = "50%"
	self.specialization_descs[22][9].multiperk = "20%"
	self.specialization_descs[22][9].multiperk2 = "6"

	-- Wildcard Perkdeck
	self.values.player.passive_xp_multiplier = { 1.1, 1.25, 1.45 }
	self.definitions.passive_player_xp_multiplier_2 = {
		name_id = "menu_player_xp_multiplier",
		category = "feature",
		upgrade = {
			value = 2,
			upgrade = "passive_xp_multiplier",
			category = "player",
		},
	}
	self.definitions.passive_player_xp_multiplier_3 = {
		name_id = "menu_player_xp_multiplier",
		category = "feature",
		upgrade = {
			value = 3,
			upgrade = "passive_xp_multiplier",
			category = "player",
		},
	}
	self.values.player.passive_cash_multiplier = { 1.1, 1.25, 1.45 }
	self.definitions.passive_player_cash_multiplier = {
		name_id = "menu_player_cash_multiplier",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "passive_cash_multiplier",
			category = "player",
		},
	}
	self.definitions.passive_player_cash_multiplier_2 = {
		name_id = "menu_player_cash_multiplier",
		category = "feature",
		upgrade = {
			value = 2,
			upgrade = "passive_cash_multiplier",
			category = "player",
		},
	}
	self.definitions.passive_player_cash_multiplier_3 = {
		name_id = "menu_player_cash_multiplier",
		category = "feature",
		upgrade = {
			value = 3,
			upgrade = "passive_cash_multiplier",
			category = "player",
		},
	}
	self.specialization_descs[23][1].multiperk = "10%"
	self.specialization_descs[23][3].multiperk = "10%"
	self.specialization_descs[23][5].multiperk = "15%"
	self.specialization_descs[23][7].multiperk = "15%"
	self.specialization_descs[23][9].multiperk = "20%"

	-- Burglar perk deck
	self.values.player.corpse_dispose_speed_multiplier[1] = 0.5
	self.values.player.alarm_pager_speed_multiplier[1] = 0.75
	self.values.player.free_camera_rotate = { true }
	self.definitions.player_free_camera_rotate = {
		name_id = "menu_player_free_camera_rotate",
		category = "feature",
		upgrade = {
			value = 1,
			upgrade = "free_camera_rotate",
			category = "player",
		},
	}
	self.specialization_descs[24] = {
		[1] = {
			multiperk = "50%",
		},
		[3] = {
			multiperk = "25%",
		},
		[5] = {
			multiperk = "1",
			multiperk2 = "3",
		},
		[7] = {},
		[9] = {
			multiperk = "1",
			multiperk2 = "25",
		},
	}
	self.specialization_descs[24][1].multiperk = "50%"
	self.specialization_descs[24][3].multiperk = "25%"
	self.specialization_descs[24][5].multiperk = "1"
	self.specialization_descs[24][5].multiperk2 = "3"
	self.specialization_descs[24][9].multiperk = "1"
	self.specialization_descs[24][9].multiperk2 = "25"

	-- Grenade Case
	self.grenade_crate_base = 3
	self.definitions.grenade_case = {
		equipment_id = "grenade_case",
		slot = 1,
		category = "equipment",
		name_id = "menu_equipment_grenade_case",
	}

	-- Team AI Abilities
	self.values.team.crew_inspire[1] = {
		360,
		240,
		120,
	}
	self.values.team.crew_ai_flashbang[1] = {
		360,
		240,
		120,
	}
	self.values.team.crew_ai_counter_strike[1] = {
		360,
		240,
		120,
	}
	self.values.team.crew_ai_counter_tase[1] = {
		180,
		120,
		60,
	}
	self.values.team.crew_ai_fix_drill = { true }
	self.values.team.crew_ai_carry_stacker = { true }
	self.values.team.crew_ai_dominator = { true }

	-- misc
	self.swat_turret_criminal_hurt_drama_mul = 0.25
	self.ecm_feedback_retrigger_interval = 120
	self.values.carry.throw_distance_multiplier[1] = 1.25
	self.values.player.crouch_speed_multiplier[1] = 1.1
	self.values.player.run_speed_multiplier[1] = 1.1
	self.values.player.regain_throwable_from_ammo = {
		{
			required_pickups = 33,
		},
	}
	self.values.temporary.alarm_movement_speed_multiplier = { { 1.25, 30 } }
	self.definitions.temporary_alarm_movement_speed_multiplier = {
		name_id = "menu_temporary_alarm_movement_speed_multiplier",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "alarm_movement_speed_multiplier",
			category = "temporary",
		},
	}
	self.values.temporary.alarm_interaction_speed_multiplier = { { 1.25, 30 } }
	self.definitions.temporary_alarm_interaction_speed_multiplier = {
		name_id = "menu_temporary_alarm_interaction_speed_multiplier",
		category = "temporary",
		upgrade = {
			value = 1,
			upgrade = "alarm_interaction_speed_multiplier",
			category = "temporary",
		},
	}
	self.values.saw.enemy_slicer[1] = 2
	self.values.player.pocket_ecm_jammer_base.affects_comms = false
end

-- Add Team AI ability definitions
Hooks:PostHook(UpgradesTweakData, "_crew_definitions", "eclipse__crew_definitions", function(self)
	self.crew_ability_definitions.crew_ai_fix_drill = {
		name_id = "menu_crew_ai_fix_drill",
		icon = "ability_2",
	}
	self.crew_ability_definitions.crew_ai_carry_stacker = {
		name_id = "menu_crew_ai_carry_stack",
		icon = "ability_3",
	}
	self.crew_ability_definitions.crew_ai_dominator = {
		name_id = "menu_crew_ai_dominator",
		icon = "ability_5",
	}
end)
