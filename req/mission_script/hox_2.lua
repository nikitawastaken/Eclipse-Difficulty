local scripted_enemy = Eclipse.scripted_enemy
local preferred = Eclipse.preferred
local normal, hard, eclipse = Eclipse.utils.diff_groups()
local diff_i = Eclipse.utils.difficulty_index()
local is_pro_job = Eclipse.utils.is_pro_job()
local is_eclipse = Eclipse.utils.is_eclipse()
local defend_so = {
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
local agent_griffin = "units/payday2/characters/ene_fbi_boss_female_1/ene_fbi_boss_female_1"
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
local fbi_agent = {
	enemy = fbi_agents,
}
local regular_dozers = {
	scripted_enemy.bulldozer_1,
	scripted_enemy.bulldozer_2,
}
local eclipse_dozers = {
	scripted_enemy.elite_bulldozer_1,
	scripted_enemy.elite_bulldozer_2,
}
local exit_dozer = {
	enemy = is_eclipse and eclipse_dozers or regular_dozers,
}
local Riker_keycard = math.random() <= 0.5
local exit_dozer_chance = (is_pro_job and 1.5 or 1) * (diff_i * 10)
local light_harasser = scripted_enemy.swat_1
local heavy_harasser = is_eclipse and { [scripted_enemy.heavy_swat_1] = 5, [scripted_enemy.elite_sniper] = 1 } or scripted_enemy.heavy_swat_1
local harasser = {
	enemy = diff_i < 5 and light_harasser or heavy_harasser,
}
local harasser_so_interrupt = {
	values = {
		interruptible = true,
		interrupt_dis = 7,
	},
}
local boss_so_interrupt = {
	values = {
		interruptible = true,
		interrupt_dmg = 0.1,
		interrupt_dis = 3,
	},
}
local left_side_lower_spawn = {
	values = {
		interval = 10,
	},
}
local right_side_upper_spawn = {
	values = {
		interval = 15,
	},
	groups = preferred.no_shields,
}
local archives_spawn = {
	values = {
		interval = 20,
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local atrium_skylight_spawn = {
	values = {
		interval = 20,
	},
	groups = preferred.no_cops_agents,
}
local atrium_elevator_spawn = {
	values = {
		interval = 20,
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local atrium_upper_spawn = {
	values = {
		interval = 25,
	},
	groups = preferred.no_shields,
}
local left_side_upper_spawn = {
	values = {
		interval = 25,
	},
	groups = preferred.no_shields_bulldozers,
}
local offices_upper_spawn = {
	values = {
		interval = 35,
	},
	groups = preferred.no_shields_bulldozers,
}
local cloaker_spawn = {
	values = {
		interval = 90,
	},
	groups = preferred.only_cloakers_single,
}
return {
	-- add ponr state
	[102221] = {
		set_ponr_state = true,
	},
	[101871] = {
		values = {
			enabled = false,
		},
	},
	[101890] = {
		values = {
			on_executed = {
				{ delay = 0, id = 101891 },
				{ delay = 0, id = 102016 },
				{ delay = 0, id = 102218 },
				{ delay = 0, id = 101374 },
				{ delay = 0, id = 102239 },
				{ delay = 12, id = 102354 },
				{ delay = 0, id = 100087 },
			},
		},
	},
	-- change alarm sfx to day 1 one that got replaced
	[102199] = {
		values = {
			sound_event = "hitec_lotec_alarm_slow_fade",
		},
	},
	-- Combine some navigation areas
	[100017] = {
		ai_area = {
			{ 3, 17 },
			{ 11, 18 },
			{ 12, 16 },
			{ 40, 42 },
			{ 41, 102 },
			{ 56, 101 },
			{ 57, 100 },
			{ 58, 110 },
			{ 68, 69 },
			{ 70, 71 },
			{ 78, 99 },
			{ 79, 106 },
		},
	},
	-- potential cloaker ambush at the start of the heist
	[100107] = {
		on_executed = {
			{ id = 400047, delay = 0 },
		},
	},
	-- add unused snipers to atrium section
	[102235] = {
		values = {
			amount = 1 + (is_pro_job and 1 or 0),
			amount_random = normal and 0 or hard and 1 or 2,
		},
		on_executed = {
			{ id = 100372, delay = 0 },
			{ id = 100371, delay = 0 },
			{ id = 100370, delay = 0 },
			{ id = 100373, delay = 0 },
		},
	},
	-- spawn ambush units at the end of the heist
	[102020] = {
		on_executed = {
			{ id = 400064, delay = 0 },
		},
	},
	-- Set ambush units to stay in place (except cloaker and dozers)
	[400050] = defend_so,
	[400051] = defend_so,
	[400052] = defend_so,
	[400053] = defend_so,
	[400055] = defend_so,
	[400056] = defend_so,
	[400065] = defend_so,
	-- begin the cloaker hunt at the start of the first assault
	[100842] = {
		on_executed = {
			{ id = 400100, delay = 0 },
		},
	},
	-- Add upstairs hide SOs when upstairs is opened
	[100083] = {
		on_executed = {
			{ id = 400108, delay = 0 },
		},
	},
	[100047] = {
		values = {
			elements = {
				103273,
				103274,
				400082,
			},
		},
	},
	-- Tweak keycard spawns
	[101218] = { -- Extra keycard, now also spawns on Normal aka Hard
		values = {
			difficulty_hard = true,
		},
	},
	[102220] = {
		values = {
			difficulty_hard = false,
		},
	},
	-- No extra checkpoint keycard on Pro Job
	[103764] = is_pro_job and {
		on_executed = {
			{ id = 101469, remove = true },
		},
	} or nil,
	-- Lower upstairs keycard chance, you're getting a good camping spot anyway
	[101628] = {
		values = {
			chance = 30,
		},
	},
	-- Worse keycard RNG on Death Wish
	[101746] = {
		values = {
			chance = is_eclipse and 25 or 50,
		},
	},
	-- Add new reinforce
	[100109] = { -- Atrium, always active
		reinforce = {
			{
				name = "atrium_lower",
				force = 3,
				position = Vector3(-200, 4200, -500),
			},
			{
				name = "archives_counter",
				force = 2,
				position = Vector3(1025, 4250, -500),
			},
		},
	},
	[100732] = { -- Activate operations room reinforce when the players are doing objectives
		reinforce = {
			{
				name = "operations_room",
				force = 4,
				position = Vector3(-200, 300, 0),
			},
		},
	},
	[100733] = {
		reinforce = {
			{ name = "operations_room" },
		},
	},
	-- Randomise initial FBI agent amounts
	[101195] = {
		values = {
			amount = 4,
			amount_random = diff_i,
		},
	},
	-- Force Riker and Griffin spawns
	[101198] = {
		values = {
			participate_to_group_ai = false,
			force_pickup = Riker_keycard and "keycard" or "none",
		},
		on_executed = {
			{ id = 400109, delay = 0 },
		},
	},
	[101207] = {
		enemy = agent_griffin,
		values = {
			participate_to_group_ai = false,
		},
		on_executed = {
			{ id = 400110, delay = 0 },
		},
	},
	[101210] = {
		on_executed = {
			{ id = 101198, delay = 0 },
			{ id = 101207, delay = 0 },
		},
	},
	[101212] = {
		on_executed = {
			{ id = 101198, remove = true },
			{ id = 101207, remove = true },
		},
	},
	-- Disable their sniper objective on damage/low distance
	[400109] = boss_so_interrupt,
	[400110] = boss_so_interrupt,
	-- Exit Bulldozer
	[102218] = {
		values = {
			chance = exit_dozer_chance,
		},
	},
	[102214] = exit_dozer,
	-- Make the harasser SOs interruptible
	[100887] = harasser_so_interrupt,
	[100348] = harasser_so_interrupt,
	[100909] = harasser_so_interrupt,
	[100925] = harasser_so_interrupt,
	[100941] = harasser_so_interrupt,
	[100957] = harasser_so_interrupt,
	[100972] = harasser_so_interrupt,
	[100988] = harasser_so_interrupt,
	[101004] = harasser_so_interrupt,
	[101020] = harasser_so_interrupt,
	[101036] = harasser_so_interrupt,
	[101052] = harasser_so_interrupt,
	[101068] = harasser_so_interrupt,
	[101084] = harasser_so_interrupt,
	[101100] = harasser_so_interrupt,
	[101116] = harasser_so_interrupt,
	[101132] = harasser_so_interrupt,
	[101148] = harasser_so_interrupt,
	[101164] = harasser_so_interrupt,
	[101180] = harasser_so_interrupt,
	-- Scripted difficulty scaling
	[102119] = { -- so_002 (Second hack start)
		on_executed = {
			{ id = 500001, delay = 0 },
		},
	},
	[102121] = { -- so_004 (Fourth hack start)
		on_executed = {
			{ id = 500002, delay = 0 },
		},
	},
	-- Spawn group intervals
	-- Hox d2 originally had pretty well thought out spawn group intervals, but as we know those got "simplified". My goal was to bring some of that back in a more streamlined way.
	-- Most notably upper floor spawns are now much slower and inaccessible to Shield groups (they are not very acrobatic).
	-- Side building spawn groups (including the ones which can be blocked off by keycards) are slower now as well as they are quite close to the operations room.
	-- Skylight rappels have less harsh restrictions but they are quite slow.
	[100140] = left_side_lower_spawn,
	[101662] = left_side_lower_spawn,
	[101672] = right_side_upper_spawn,
	[101677] = right_side_upper_spawn,
	[101687] = archives_spawn,
	[101682] = archives_spawn,
	[100128] = atrium_skylight_spawn,
	[100130] = atrium_skylight_spawn,
	[100007] = left_side_upper_spawn,
	[101667] = left_side_upper_spawn,
	[100131] = atrium_upper_spawn,
	[101441] = atrium_upper_spawn,
	[100694] = offices_upper_spawn,
	[100139] = offices_upper_spawn,
	[101688] = atrium_elevator_spawn,
	[400091] = cloaker_spawn,
	[400092] = cloaker_spawn,
	[400093] = cloaker_spawn,
	[400094] = cloaker_spawn,
	[400095] = cloaker_spawn,
	[400096] = cloaker_spawn,
	[400097] = cloaker_spawn,
	[400098] = cloaker_spawn,
	[400099] = cloaker_spawn,
	-- Holy FBI agents, Batman...
	[101490] = fbi_agent,
	[101492] = fbi_agent,
	[101493] = fbi_agent,
	[101494] = fbi_agent,
	[101495] = fbi_agent,
	[101496] = fbi_agent,
	[101497] = fbi_agent,
	[101498] = fbi_agent,
	[101499] = fbi_agent,
	[101500] = fbi_agent,
	[101501] = fbi_agent,
	[101502] = fbi_agent,
	[101503] = fbi_agent,
	[101504] = fbi_agent,
	[101505] = fbi_agent,
	[101506] = fbi_agent,
	[101214] = fbi_agent,
	[101215] = fbi_agent,
	[101199] = fbi_agent,
	[101200] = fbi_agent,
	[101201] = fbi_agent,
	[101202] = fbi_agent,
	[101203] = fbi_agent,
	[101204] = fbi_agent,
	[101205] = fbi_agent,
	[101206] = fbi_agent,
	[101208] = fbi_agent,
	-- Holy harassers, Batman...
	[100803] = harasser,
	[100332] = harasser,
	[100906] = harasser,
	[100922] = harasser,
	[100938] = harasser,
	[100954] = harasser,
	[100969] = harasser,
	[100985] = harasser,
	[101001] = harasser,
	[101017] = harasser,
	[101033] = harasser,
	[101049] = harasser,
	[101065] = harasser,
	[101081] = harasser,
	[101097] = harasser,
	[101113] = harasser,
	[101129] = harasser,
	[101145] = harasser,
	[101161] = harasser,
	[101177] = harasser,
	[100884] = harasser,
	[100334] = harasser,
	[100907] = harasser,
	[100923] = harasser,
	[100939] = harasser,
	[100955] = harasser,
	[100970] = harasser,
	[100986] = harasser,
	[101002] = harasser,
	[101018] = harasser,
	[101034] = harasser,
	[101050] = harasser,
	[101066] = harasser,
	[101082] = harasser,
	[101098] = harasser,
	[101114] = harasser,
	[101130] = harasser,
	[101146] = harasser,
	[101162] = harasser,
	[101178] = harasser,
	[100885] = harasser,
	[100336] = harasser,
	[100908] = harasser,
	[100924] = harasser,
	[100940] = harasser,
	[100956] = harasser,
	[100971] = harasser,
	[100987] = harasser,
	[101003] = harasser,
	[101019] = harasser,
	[101035] = harasser,
	[101051] = harasser,
	[101067] = harasser,
	[101083] = harasser,
	[101099] = harasser,
	[101115] = harasser,
	[101131] = harasser,
	[101147] = harasser,
	[101163] = harasser,
	[101179] = harasser,
}
