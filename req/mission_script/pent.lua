local scripted_enemy = Eclipse.scripted_enemy
local preferred = Eclipse.preferred
local disabled = {
	values = {
		enabled = false,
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
local sniper_trigger_times = {
	values = {
		trigger_times = 0,
	},
}
local pent_spawn = {
	values = {
		interval = 15,
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local roof_lower_spawn = {
	values = {
		interval = 15,
	},
	groups = preferred.no_cops_agents_bulldozers,
}
local roof_upper_spawn = {
	values = {
		interval = 20,
	},
	groups = preferred.no_cops_agents_shields,
}
local garage_window_spawn = {
	values = {
		interval = 20,
	},
	groups = preferred.no_shields_bulldozers,
}
local lobby_balcony_spawn = {
	values = {
		interval = 30,
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local vent_spawn = {
	values = {
		interval = 45,
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local cloaker_spawn = {
	values = {
		interval = 90,
	},
}
return {
	-- change alarm sfx
	[100695] = {
		values = {
			sound_event = "hitec_lotec_alarm_slow_fade",
		},
	},
	[100109] = { -- police
		reinforce = {
			{
				name = "lobby",
				force = 3,
				position = Vector3(200, 4200, -75),
			},
			{
				name = "garage",
				force = 3,
				position = Vector3(-600, -1400, -425),
			},
		},
		paused_difficulty_addends = { -- limit difficulty addends
			on_entered_regroup = 1,
		},
	},
	[102487] = { -- players_uppstairs
		reinforce = {
			{ name = "lobby" },
			{ name = "garage" },
		},
		force_end_assault = true,
	},
	-- Yufu spawned
	[100765] = {
		add_drama = {
			amount = 1,
			balance_mul = { 1, 1, 1, 1 },
			team_ai_balance_mul_weight = 1,
			ignore_gain_mul = true,
		},
		forced_difficulty = {
			amount = 0.1,
			time = { 30, 45 },
			delay = 0,
		},
	},
	[101607] = { -- Yufu is dead
		ponr = {
			length = 210,
			length_balance_mul = { 1.25, 1.125, 1, 0.875 },
		},
		on_executed = {
			{ id = 400002, delay = 0 },
		},
		forced_difficulty = false, -- disable forced difficulty
	},
	[103595] = { -- forced_open_door
		reinforce = {
			{
				name = "main_room",
				force = 3,
				position = Vector3(300, -1600, 12100),
			},
		},
		on_executed = {
			{ id = 400001, delay = 0 },
		},
		paused_difficulty_addends = { -- remove difficulty addend limits
			on_entered_regroup = false,
		},
	},
	[100503] = {
		reinforce = {
			{ name = "main_room" },
			{
				name = "helipad",
				force = 3,
				position = Vector3(1600, -1600, 13100),
			},
		},
	},
	-- Replace regular security with green security
	[100670] = green_security,
	[100671] = green_security,
	[100672] = green_security,
	[100673] = green_security,
	[100674] = green_security,
	[100675] = green_security,
	[100676] = green_security,
	[100677] = green_security,
	[100678] = green_security,
	[100679] = green_security,
	[101750] = green_security,
	[101948] = green_security,
	--Fixed snipers being able to spawn only once
	[100368] = sniper_trigger_times,
	[100369] = sniper_trigger_times,
	[100370] = sniper_trigger_times,
	[100371] = sniper_trigger_times,
	[100372] = sniper_trigger_times,
	-- Spawn group intervals
	[102137] = pent_spawn,
	[102138] = pent_spawn,
	[102113] = pent_spawn,
	[102114] = pent_spawn,
	[100131] = pent_spawn,
	[100694] = pent_spawn,
	[100133] = pent_spawn,
	[102115] = roof_lower_spawn,
	[102159] = roof_lower_spawn,
	[103355] = garage_window_spawn,
	[101629] = roof_upper_spawn,
	[101630] = roof_upper_spawn,
	[102724] = roof_upper_spawn,
	[103357] = lobby_balcony_spawn,
	[103381] = lobby_balcony_spawn,
	[100007] = vent_spawn,
	[100848] = cloaker_spawn,
	[100852] = cloaker_spawn,
	[100856] = cloaker_spawn,
	[100860] = cloaker_spawn,
	[100864] = cloaker_spawn,
	[100868] = cloaker_spawn,
	[100873] = cloaker_spawn,
	[101869] = cloaker_spawn,
	[104393] = cloaker_spawn,
}
