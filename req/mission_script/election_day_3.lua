local scripted_enemy = Eclipse.scripted_enemy
local preferred = Eclipse.preferred
local is_eclipse = Eclipse.utils.is_eclipse()
local is_pro_job = Eclipse.utils.is_pro_job()
local is_eclipse_pro = Eclipse.utils.is_eclipse_pro()
local outside_cop = {
	enemy = {
		[scripted_enemy.cop_1] = 3,
		[scripted_enemy.cop_2] = 1,
		[scripted_enemy.cop_4] = 1,
	},
}
local inside_cop = {
	enemy = {
		[scripted_enemy.cop_3] = 2,
		[scripted_enemy.cop_2] = 1,
		[scripted_enemy.cop_1] = 1,
	},
}
local random_dozers = {
	scripted_enemy.bulldozer_1,
	scripted_enemy.bulldozer_2,
}
local random_elite_dozers = {
	scripted_enemy.elite_bulldozer_1,
	scripted_enemy.elite_bulldozer_1,
}
local elevator_dozer = { enemy = is_eclipse_pro and random_elite_dozers or random_dozers }
local low_harasser = {
	enemy = {
		[scripted_enemy.cop_1] = 3,
		[scripted_enemy.cop_3] = 2,
		[scripted_enemy.cop_2] = 1,
	},
}
local med_harasser = { enemy = scripted_enemy.swat_1 }
local high_harasser = { enemy = is_eclipse and { [scripted_enemy.heavy_swat_1] = 5, [scripted_enemy.elite_sniper] = 1 } or scripted_enemy.heavy_swat_1 }
local low_escape = {
	enemy = {
		[scripted_enemy.swat_1] = 4,
		[scripted_enemy.swat_2] = 2,
		[scripted_enemy.cop_3] = 3,
		[scripted_enemy.cop_4] = 3,
	},
}
local med_escape = {
	enemy = {
		[scripted_enemy.swat_1] = 3,
		[scripted_enemy.swat_2] = 2,
	},
}
local high_escape = {
	enemy = {
		[scripted_enemy.swat_1] = 3,
		[scripted_enemy.swat_2] = 2,
		[scripted_enemy.heavy_swat_1] = 4,
		[scripted_enemy.heavy_swat_2] = 3,
	},
}
local green_security = {
	enemy = {
		[scripted_enemy.green_security_1] = 2,
		[scripted_enemy.green_security_2] = 2,
		[scripted_enemy.green_security_3] = 2,
		[scripted_enemy.green_security_4] = 1,
		[scripted_enemy.green_security_5] = 2,
	},
}
local green_security_cam = {
	enemy = scripted_enemy.green_security_4,
}
local disabled = {
	values = {
		enabled = false,
	},
}
local atrium_spawn = {
	values = {
		interval = 10,
	},
}
local window_spawn = {
	values = {
		interval = 15,
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local elevator_spawn = {
	values = {
		interval = 30,
	},
}
local cloaker_spawn = {
	values = {
		interval = 90,
	},
}
local no_align_pos = {
	values = {
		align_position = false,
	},
}
local computer_hack_time_rand = 60 + (is_pro_job and 30 or 0)

return {
	[104782] = {
		ponr = {
			length = 600,
			length_balance_mul = { 1.5, 1.25, 1.125, 1 },
		},
	},
	-- Combine some navigation areas
	[100063] = {
		ai_area = {
			{ 52, 54, 55, 56, 57, 58, 59, 69 },
			{ 35, 36 },
			{ 33, 34 },
			{ 11, 26 },
			{ 132, 133 },
			{ 42, 124, 125, 126 },
			{ 32, 120 },
		},
	},
	-- Add new reinforce
	[102733] = { -- bring_in_preferreds
		reinforce = {
			{
				name = "atrium01",
				force = 3,
				position = Vector3(-450, 100, 0),
			},
			{
				name = "atrium02",
				force = 3,
				position = Vector3(-450, -3500, 0),
			},
		},
	},
	-- Disable drill reinforce
	[100676] = disabled,
	[101138] = disabled,
	-- Add new navlinks
	[101003] = { -- set_all_navlinks
		on_executed = {
			{ id = 400078, delay = 0 },
			{ id = 400079, delay = 0 },
			{ id = 400080, delay = 0 },
			{ id = 400081, delay = 0 },
		},
	},
	-- disable 'align_position' for select navlinks
	[101648] = no_align_pos,
	[101649] = no_align_pos,
	[101650] = no_align_pos,
	[101651] = no_align_pos,
	-- Increase the hack duration
	[103568] = { -- backup_started_link
		on_executed = {
			{ id = 103575, delay = 90, delay_rand = computer_hack_time_rand }, -- hacking_timer_link
		},
	},
	-- Prevent sniper respawn delays becoming ridiculously small as more assaults pass
	[100082] = {
		on_executed = {
			{ id = 100321, remove = true },
		},
	},
	[100446] = {
		on_executed = {
			{ id = 100321, delay = 0 },
		},
	},
	-- Elevator Dozer
	[103222] = elevator_dozer,
	[103241] = elevator_dozer,
	[103254] = elevator_dozer,
	-- Disable the group inside the elevator that drops off the Thermal Drill
	[103175] = {
		on_executed = {
			{ id = 400061, delay = 0 },
		},
	},
	[103238] = {
		on_executed = {
			{ id = 400062, delay = 0 },
		},
	},
	[103251] = {
		on_executed = {
			{ id = 400063, delay = 0 },
		},
	},
	[103272] = {
		on_executed = {
			{ id = 400064, delay = 0 },
		},
	},
	--[[ Add elevator groups when the drill is placed
		[103528] = { -- drill_placed1
			on_executed = {
				{ id = 400077, delay = 0 },
			},
		},
		[103529] = { -- drill_placed2
			on_executed = {
				{ id = 400077, delay = 0 },
			},
		},
	]]
	-- Spawn group intervals
	[100439] = atrium_spawn,
	[100431] = atrium_spawn,
	[103702] = window_spawn,
	[100438] = window_spawn,
	[400034] = elevator_spawn,
	[400042] = elevator_spawn,
	[400050] = elevator_spawn,
	[400058] = elevator_spawn,
	[102792] = cloaker_spawn,
	[103435] = cloaker_spawn,
	[103437] = cloaker_spawn,
	-- Replace regular security with green security
	[103517] = green_security,
	[103956] = green_security,
	[103957] = green_security,
	[103959] = green_security,
	[102643] = green_security,
	[102668] = green_security,
	[102694] = green_security,
	[102695] = green_security,
	[103620] = green_security,
	[103621] = green_security,
	[103512] = green_security,
	[100386] = green_security,
	[104279] = green_security_cam,
	[103540] = green_security,
	[103553] = green_security,
	[103626] = green_security,
	[103630] = green_security,
	[103640] = green_security,
	-- Scripted Beat Cops
	[103944] = outside_cop,
	[102662] = outside_cop,
	[102663] = outside_cop,
	[102666] = outside_cop,
	[102667] = outside_cop,
	[102669] = outside_cop,
	[102670] = outside_cop,
	[102953] = outside_cop,
	[102954] = outside_cop,
	[103952] = inside_cop,
	[103953] = inside_cop,
	-- Sophisticated harasser setup, bravo Overkill!
	-- SO FUCKING MANY
	-- "Supressers"
	[100119] = low_harasser,
	[100128] = med_harasser,
	[100131] = med_harasser,
	[100189] = med_harasser,
	[100199] = med_harasser,
	[100208] = high_harasser,
	[100132] = low_harasser,
	[100164] = med_harasser,
	[100176] = med_harasser,
	[100190] = med_harasser,
	[100201] = med_harasser,
	[100209] = high_harasser,
	[100145] = low_harasser,
	[100170] = med_harasser,
	[100177] = med_harasser,
	[100191] = med_harasser,
	[100203] = med_harasser,
	[100210] = high_harasser,
	[100150] = low_harasser,
	[100171] = med_harasser,
	[100179] = med_harasser,
	[100192] = med_harasser,
	[100204] = med_harasser,
	[100211] = high_harasser,
	[100152] = low_harasser,
	[100174] = med_harasser,
	[100181] = med_harasser,
	[100193] = med_harasser,
	[100206] = med_harasser,
	[100212] = high_harasser,
	[100154] = low_harasser,
	[100175] = med_harasser,
	[100182] = med_harasser,
	[100197] = med_harasser,
	[100207] = med_harasser,
	[100213] = high_harasser,
	-- Escape enemies
	[100141] = low_escape,
	[100267] = low_escape,
	[100268] = low_escape,
	[100268] = low_escape,
	[100271] = low_escape,
	[100272] = low_escape,
	[100273] = low_escape,
	[100274] = low_escape,
	[100293] = med_escape,
	[100294] = med_escape,
	[100295] = med_escape,
	[100298] = med_escape,
	[100299] = med_escape,
	[100300] = med_escape,
	[100301] = med_escape,
	[100302] = med_escape,
	[100304] = high_escape,
	[100305] = high_escape,
	[100306] = high_escape,
	[100307] = high_escape,
	[100308] = high_escape,
	[100309] = high_escape,
	[100310] = high_escape,
	[100311] = high_escape,
	-- Escape enmies "other side"
	[103307] = low_escape,
	[103310] = low_escape,
	[103313] = low_escape,
	[103316] = low_escape,
	[103319] = low_escape,
	[103322] = low_escape,
	[103325] = low_escape,
	[103328] = low_escape,
	[103338] = med_escape,
	[103337] = med_escape,
	[103336] = med_escape,
	[103335] = med_escape,
	[103334] = med_escape,
	[103333] = med_escape,
	[103332] = med_escape,
	[103331] = med_escape,
	[103346] = high_escape,
	[103345] = high_escape,
	[103344] = high_escape,
	[103344] = high_escape,
	[103342] = high_escape,
	[103341] = high_escape,
	[103340] = high_escape,
	[103339] = high_escape,
}
