local scripted_enemy = Eclipse.scripted_enemy
local preferred = Eclipse.preferred
local so_access = Eclipse.access_filter
local diff_i = Eclipse.utils.difficulty_index()
local normal, hard, eclipse = Eclipse.utils.diff_groups()
local is_pro_job = Eclipse.utils.is_pro_job()
local is_eclipse = Eclipse.utils.is_eclipse()
local is_eclipse_pro = Eclipse.utils.is_eclipse_pro()

local hard_above = diff_i >= 3
local overkill_above = diff_i >= 5

local escape_spooc_chance = math.random() <= 0.45 + (is_pro_job and 0.15 or 0)
local close_shutters_chance = (normal and 10 or hard and 30 or 60) + (is_pro_job and 30 or 0)
local basement_ambush_chance = (normal and 30 or hard and 40 or 60) + (is_pro_job and 20 or 0)
local basement_enemies_amount = 2
local shield_army_chance = (is_eclipse and 30 or 20) + (is_pro_job and 10 or 0)

local smoke_or_flash_chance = math.random() <= 0.5

local random_dozers = {
	scripted_enemy.bulldozer_1,
	scripted_enemy.bulldozer_2,
}
local random_elite_dozers = {
	scripted_enemy.elite_bulldozer_1,
	scripted_enemy.elite_bulldozer_2,
}
local disabled = {
	values = {
		enabled = false,
	},
}
local forced_off = {
	values = {
		forced = false,
	},
}
local filter_easy_above = {
	values = Eclipse.utils.set_diff_groups("easy_above"),
}
local filter_overkill_above = {
	values = Eclipse.utils.set_diff_groups("overkill_above"),
}
local filter_normal_above = {
	values = Eclipse.utils.set_diff_groups("normal_above"),
}
local bags_required = {
	values = {
		counter_target = (is_eclipse and 6 or 4) + (is_pro_job and 2 or 0),
	},
}
local bags_required_objective = {
	values = {
		amount = (is_eclipse and 6 or 4) + (is_pro_job and 2 or 0),
	},
}
local shield_spawn = {
	enemy = is_eclipse_pro and scripted_enemy.elite_shield or scripted_enemy.shield,
}
local bulldozer_spawn = {
	enemy = is_eclipse_pro and random_elite_dozers or random_dozers,
}
local taser_cloaker = {
	enemy = scripted_enemy.cloaker,
}
local cloaker_escape = {
	enemy = scripted_enemy.cloaker,
	values = {
		enabled = hard_above and escape_spooc_chance,
	},
}
local taser_spawn_1 = {
	enemy = scripted_enemy.taser_1,
	spawn_action = "e_sp_kick_enter",
	values = {
		position = Vector3(4819, -1821, -735),
	},
}
local taser_spawn_2 = {
	enemy = scripted_enemy.taser_1,
	spawn_action = "e_sp_kick_enter",
	values = {
		position = Vector3(5358, 588, -733),
	},
}
local white_security = {
	enemy = {
		[scripted_enemy.security_1] = 2,
		[scripted_enemy.security_2] = 2,
		[scripted_enemy.security_3] = 1,
	},
}
local mga_thermite_event = {
	post_mga_event = "mga_thermite",
}
local mga_vault_event = {
	post_mga_event = { "mga_vault_a", "mga_vault_b", "mga_vault_c" },
}
local elevator_spawn = {
	values = {
		interval = 15,
		interval_balance_mul = { 1.25, 1, 0.875, 0.75 },
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local skylight_spawn = {
	values = {
		interval = 15,
		interval_balance_mul = { 1.5, 1.25, 1, 1 },
	},
	groups = preferred.no_cops_agents,
}
local office_spawn = {
	values = {
		interval = 20,
		interval_balance_mul = { 1.25, 1, 0.875, 0.75 },
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local vent_spawn = {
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
}
local so_hunt_fix = {
	so_access_filter = { "swat", "taser" },
}
local smoke_or_flash = {
	values = {
		effect_type = smoke_or_flash_chance and "flash" or "smoke",
	},
}
local shortcut_navlink = {
	values = {
		align_position = false,
	},
	so_access_filter = so_access.acrobatic,
}

return {
	-- FFO
	[101657] = {
		ponr = {
			length = 300,
			length_balance_mul = { 1.5, 1.25, 1.125, 1 },
		},
	},
	-- change alarm sfx
	[103709] = {
		values = {
			sound_event = "art_galley_alarm_on_slow_fade", -- galley, what a typo
		},
	},
	-- Add new reinforce
	[100901] = { -- SWAT incoming
		reinforce = {
			{
				name = "lobby",
				force = 5,
				position = Vector3(-1500, 50, 0),
			},
		},
	},
	-- change the required amount of money bags
	[106692] = bags_required,
	[106946] = bags_required,
	[106947] = bags_required,
	[105019] = bags_required_objective,
	[103032] = bags_required_objective,
	[103033] = bags_required_objective,
	[105719] = disabled,
	[103945] = disabled,
	-- allow Overdrill on overkill above
	[104182] = filter_easy_above,
	[103962] = filter_easy_above,
	-- allow Bo's dozers on Normal+
	[100682] = filter_normal_above,
	-- disable forced manager flee objective
	[100665] = disabled,
	-- fix ai_hunt used by scripted heli enemies not having access
	[106874] = so_hunt_fix,
	[106876] = so_hunt_fix,
	-- Rework the opening vault ambush
	-- add new system for the ambush
	[103705] = {
		on_executed = {
			-- remove vanilla enemy dummies, replace them with mission scripts
			{ id = 100569, remove = true },
			{ id = 400124, delay = 0 },
			{ id = 400125, delay = 0 },
			{ id = 400126, delay = 0 },
			-- two dozers spawn on e/pj when leaving vault
			-- also two hallway escape shields on ovk+ (chance) and guaranteed on e/pj
			{ id = 400050, delay = 15 },
			{ id = 400051, delay = 15 },
			{ id = 400015, delay = 15 },
			{ id = 400016, delay = 15 },
		},
	},
	-- update element toggle to include new ids
	[101367] = {
		values = {
			elements = {
				400124,
				400125,
				400126,
				105114,
				101132,
			},
		},
	},
	-- add spawn lobby ambushes
	[101660] = {
		on_executed = {
			{ id = 400000, delay = 0 },
			{ id = 400001, delay = 1 },
			{ id = 400002, delay = 2 },
			{ id = 400003, delay = 3 },
			{ id = 400004, delay = 4 },
			{ id = 400005, delay = 5 },
			{ id = 400006, delay = 6 },
			{ id = 400007, delay = 7 },
			{ id = 400027, delay = 8 },
			{ id = 400028, delay = 9 },
			{ id = 105913, remove = true },
		},
	},
	-- disable the instance that starts spawning snipers (when the drill jams)
	[104111] = disabled,
	-- stop forcing units with the SO bs, let them do their own thing
	[103855] = disabled,
	[100592] = disabled,
	-- Edit preferreds to make the initial assault have less dense spawns
	[103984] = { -- assault start
		on_executed = {
			{ id = 100043, remove = true }, -- start more preferreds
			{ id = 400123, delay = 0 }, -- start spawning snipers after 90 seconds
		},
	},
	[100359] = { -- end_assault
		on_executed = {
			{ id = 100043, delay = 15, delay_rand = 45 }, -- start more preferreds
		},
	},
	--Let the cops finish their spawn anim before moving into SO spot
	[104029] = forced_off,
	[104071] = forced_off,
	[105734] = forced_off,
	[105736] = forced_off,
	[100226] = forced_off,
	[100077] = forced_off,
	[105732] = forced_off,
	-- fix Bain's *cops near front door* dialogue not playing
	[100619] = {
		values = {
			rules = {
				enemy_names = {
					"units/payday2/characters/ene_nyc_cop_1/ene_nyc_cop_1",
					"units/payday2/characters/ene_nyc_cop_2/ene_nyc_cop_2",
					"units/payday2/characters/ene_nyc_cop_3/ene_nyc_cop_3",
					"units/payday2/characters/ene_nyc_cop_4/ene_nyc_cop_4",
					"units/payday2/characters/ene_nyc_cop_fat_1/ene_nyc_cop_fat_1",
					"units/payday2/characters/ene_nyc_cop_fat_2/ene_nyc_cop_fat_2",
					"units/payday2/characters/ene_nyc_cop_fat_3/ene_nyc_cop_fat_3",
					"units/payday2/characters/ene_nyc_cop_fat_4/ene_nyc_cop_fat_4",
					"units/payday2/characters/ene_nyc_cop_female_1/ene_nyc_cop_female_1",
					"units/payday2/characters/ene_nyc_cop_female_2/ene_nyc_cop_female_2",
				},
			},
		},
	},
	-- startup stuff
	[100326] = {
		on_executed = {
			{ id = 400083, delay = 3 }, -- disable special basement ambushes
			{ id = 400122, delay = 1 }, -- disable not needed collision boxes
		},
	},
	-- enable basement ambushes on loud
	[101300] = {
		on_executed = {
			{ id = 400084, delay = 0 },
			{ id = 400085, delay = 0 },
		},
	},
	-- less predictable ambush pc hack spawn
	[103318] = {
		on_executed = {
			{ id = 102783, delay = 3, delay_rand = 7 },
		},
	},
	[103324] = {
		on_executed = {
			{ id = 103333, delay = 3, delay_rand = 7 },
		},
	},
	-- use either flashes or smoke bombs for opening
	[100627] = smoke_or_flash,
	[100874] = smoke_or_flash,
	[400089] = smoke_or_flash,
	-- always force cloaker and taser to spawn like in PDTH
	[100875] = disabled,
	[102245] = disabled,
	[102271] = disabled,
	[102276] = disabled,
	-- replace SWAT with cloakers that spawn with taser to match with PDTH
	[100617] = taser_cloaker,
	[100618] = taser_cloaker,
	-- change some basement dozers to tasers like in PDTH
	[103163] = taser_spawn_1,
	[103198] = taser_spawn_2,
	-- remove cloakers from basement door suprise
	-- add 1 additonal enemy to random basement ambush
	[100529] = {
		values = {
			amount = basement_enemies_amount,
		},
		on_executed = {
			{ id = 103906, remove = true },
		},
	},
	-- make it trigger from unused area trigger and add chance
	[106042] = {
		on_executed = {
			{ id = 103914, delay = 0 },
		},
	},
	-- restore unused shield army script from pdth
	[105894] = disabled,
	-- enable it only on ovk above
	[105914] = {
		chance = shield_army_chance,
		values = {
			enabled = overkill_above,
		},
	},
	-- add the dialogue when the van is arriving
	[105921] = {
		on_executed = {
			{ id = 100407, delay = 0 },
		},
	},
	-- replace turret with the shield army script
	[105922] = {
		on_executed = {
			{ id = 105924, remove = true },
			{ id = 400059, delay = 0 },
		},
	},
	-- fix the toggle for cloaker vault hallway ambush being set to off for the right side path
	[101188] = {
		values = {
			toggle = "on",
		},
	},
	-- vault ambush
	[100225] = {
		values = {
			amount = is_pro_job and 2 or 1,
		},
	},
	[103998] = filter_overkill_above,
	[100114] = disabled,
	[103377] = disabled,
	[104041] = disabled,
	[104132] = bulldozer_spawn,
	[104170] = bulldozer_spawn,
	[104131] = bulldozer_spawn,
	[104169] = bulldozer_spawn,
	[100763] = bulldozer_spawn,
	-- tweak chances for closing shutters and basement ambush
	[102813] = {
		chance = close_shutters_chance,
	},
	[100528] = {
		chance = basement_ambush_chance,
	},
	-- add ambush to conference room
	-- guaranteed chance
	[103756] = {
		chance = 100,
		on_executed = {
			{ id = 400090, delay = 3, delay_rand = 7 },
		},
	},
	-- spawn two extra dozers on Death Wish as a 193+ throwback
	[100850] = {
		on_executed = {
			{ id = 400012, delay = 20 },
			{ id = 400013, delay = 20 },
			{ id = 101953, delay = 100 },
		},
	},
	-- make this Bo Dozer use custom set up AI_Hunt
	[105119] = {
		on_executed = {
			{ id = 400014, delay = 0 },
		},
	},
	-- one extra Bo Dozer
	[101953] = {
		on_executed = {
			{ id = 400011, delay = 1 },
		},
	},
	-- killing Bo The Manager results of spawning two angry dozers
	[100689] = {
		on_executed = {
			{ id = 100682, delay = 0 },
		},
	},
	-- MORE BANK GUARDS, HUH?! (Spawns extra blockade guards after opening the vault gates on loud)
	-- 2 blockade shields in vault area
	-- trigger the shield army van
	[100635] = {
		on_executed = {
			{ id = 400075, delay = 0 },
			{ id = 400023, delay = 0 },
			{ id = 400024, delay = 0 },
			{ id = 105914, delay = 90, delay_rand = 30 },
		},
	},
	-- rework the escape sequence scripted spawns
	-- remove spawning the standard spawnpoint group and instead spawn 3 tasers+1 heavy swat as a 145+ throwback on hard and above as chance based event (it's guaranteed to spawn on Death Wish)
	-- spawn 2 dozers as a sudden spawn on E/PJ (50% chance)
	[103710] = {
		chance = 100,
		on_executed = {
			{ id = 101400, remove = true },
			{ id = 400017, delay = 0 },
			{ id = 400018, delay = 0 },
			{ id = 400019, delay = 0 },
			{ id = 400020, delay = 0 },
			{ id = 400021, delay = 1, delay_rand = 1 },
			{ id = 400022, delay = 1, delay_rand = 1 },
		},
	},
	-- replace escape spawns with cooler ambushes
	[103595] = disabled,
	[102575] = disabled,
	[103578] = disabled,
	[103669] = disabled,
	[100589] = {
		on_executed = {
			{ id = 400031, delay = 0 },
			{ id = 400033, delay = 0 },
			{ id = 400034, delay = 0 },
			{ id = 400036, delay = 0 },
			{ id = 400038, delay = 0 },
			{ id = 400040, delay = 0 },
			{ id = 400042, delay = 0 },
			{ id = 400043, delay = 0 },
			{ id = 400044, delay = 0 },
			{ id = 400045, delay = 0 },
			{ id = 103395, delay = 0 },
		},
	},
	-- replace shield on the left with cloaker
	[103395] = cloaker_escape,
	-- make the rest of vanilla escape spawns turn into gensec on E/PJ
	-- 2 shields at the bottom of the staircase, replaced one shield with bulldozer
	[103693] = shield_spawn,
	[103697] = bulldozer_spawn,
	-- door knock dozers
	[103162] = bulldozer_spawn,
	[103231] = bulldozer_spawn,
	-- Add new navlinks and tweak existing ones
	[100670] = { -- open_vault_hall_bar_door
		on_executed = {
			{ id = 400132, delay = 0 },
			{ id = 400133, delay = 0 },
			{ id = 400134, delay = 0 },
			{ id = 400135, delay = 0 },
		},
	},
	[100771] = shortcut_navlink,
	[103749] = shortcut_navlink,
	[103964] = shortcut_navlink,
	[104258] = shortcut_navlink,
	[104259] = shortcut_navlink,
	[102123] = shortcut_navlink,
	[102136] = shortcut_navlink,
	[400132] = shortcut_navlink,
	[400133] = shortcut_navlink,
	[400134] = shortcut_navlink,
	[400135] = shortcut_navlink,
	-- Scripted difficulty scaling
	[100662] = { -- gates_opened_loud
		on_executed = {
			{ id = 500001, delay = 0 },
		},
	},
	[101538] = { -- player_in_vault
		on_executed = {
			{ id = 500002, delay = 0 },
		},
	},
	-- Spawn group intervals
	[102154] = elevator_spawn,
	[103109] = elevator_spawn,
	[103135] = elevator_spawn,
	[103129] = elevator_spawn,
	[103121] = elevator_spawn,
	[105112] = skylight_spawn,
	[106890] = skylight_spawn,
	[103953] = office_spawn,
	[103068] = office_spawn,
	[103081] = office_spawn,
	[103011] = office_spawn,
	[103689] = office_spawn,
	[105200] = vent_spawn,
	[105179] = cloaker_spawn,
	[105160] = cloaker_spawn,
	-- Randomise Security spawns
	[100628] = white_security,
	[100671] = white_security,
	[100672] = white_security,
	[100694] = white_security,
	[100743] = white_security,
	[100752] = white_security,
	[100753] = white_security,
	[100787] = white_security,
	[100863] = white_security,
	[100872] = white_security,
	[100920] = white_security,
	[102045] = white_security,
	[102046] = white_security,
	[102053] = white_security,
	[102054] = white_security,
	[102058] = white_security,
	[102059] = white_security,
	[102286] = white_security,
	[102287] = white_security,
	[102288] = white_security,
	[102289] = white_security,
	[102290] = white_security,
	[102291] = white_security,
	[102299] = white_security,
	[102300] = white_security,
	[102810] = white_security,
	[102837] = white_security,
	[102860] = white_security,
	[102881] = white_security,
	[102897] = white_security,
	[102899] = white_security,
	[102903] = white_security,
	[102904] = white_security,
	[105383] = white_security,
	[105493] = white_security,
	[105494] = white_security,
	-- why is there a beat cop instead of security guard in the vault???
	[104001] = white_security,
}
