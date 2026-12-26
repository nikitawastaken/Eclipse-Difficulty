local preferred = Eclipse.preferred
local is_pro_job = Eclipse.utils.is_pro_job()
local normal, hard, eclipse = Eclipse.utils.diff_groups()
local reinforce_amount = {
	values = {
		amount = 3,
	},
}
local standard_spawn = {
	values = {
		interval = 15,
	},
}
local window_spawn = {
	values = {
		interval = 15,
	},
	groups = preferred.no_cops_agents_shields_bulldozers,
}
local cloaker_group = {
	values = {
		interval = 90,
	},
}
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
local fbi_with_keycard = {
	enemy = fbi_agents,
	values = {
		force_pickup = "keycard",
	},
}
local fbi_no_keycard = {
	enemy = fbi_agents,
}
local disabled = {
	values = {
		enabled = false,
	},
}
local loot_weapons_chance = {
	chance = 20 + (is_pro_job and 5 or 0),
}
local loot_coke_chance = {
	chance = 30 + (is_pro_job and 5 or 0),
}
local loot_gold_chance = {
	chance = 10 + (is_pro_job and 10 or 0),
}
local loot_money_train_chance = {
	chance = 40 + (is_pro_job and 10 or 0),
}
local fbi_boss_chance = {
	chance = 30,
}
return {
	[107143] = {
		ponr = {
			length = 90,
			length_balance_mul = { 2.5, 1.5, 1, 1 },
		},
	},
	-- change alarm sfx
	[101818] = {
		values = {
			sound_event = "hitec_lotec_alarm_slow_fade",
		},
	},
	[102375] = {
		ai_area = { -- Combine some navigation areas
			{ 6, 53, 56, 69, 70 },
			{ 9, 74, 75, 76 },
			{ 10, 71, 72, 73 },
			{ 11, 50 },
		},
		flee_point = { -- Additional flee points
			{ name = "side", position = Vector3(-3900, -50, 1) },
			{ name = "street", position = Vector3(4600, 4600, 1) },
		},
	},
	-- Slightly reduce and randomise preferred delays
	[102078] = {
		on_executed = {
			{ id = 102079, delay = 20, delay_rand = normal and 30 or 20 }, -- Vanilla: 45 + 0
		},
	},
	[102079] = {
		on_executed = {
			{ id = 100971, delay = 20, delay_rand = normal and 30 or 20 }, -- Vanilla: 45 + 0
		},
	},
	-- disable the goat
	[100797] = disabled,
	-- tweak the confiscated loot chance
	[102728] = loot_coke_chance,
	[102731] = loot_money_train_chance,
	[102743] = loot_weapons_chance,
	[102747] = loot_gold_chance,
	-- Increase reinforce
	[101871] = reinforce_amount,
	[105167] = reinforce_amount,
	-- increase the chance of fbi boss spawning in his office
	[102547] = fbi_boss_chance,
	-- replace fbi agents with office and give one of them a keycard
	[103085] = fbi_with_keycard,
	[103092] = fbi_with_keycard,
	[103097] = fbi_with_keycard,
	[103086] = fbi_no_keycard,
	[103091] = fbi_no_keycard,
	[103096] = fbi_no_keycard,
	-- Spwnn group delays
	[101385] = standard_spawn,
	[105699] = standard_spawn,
	[105705] = standard_spawn,
	[100960] = standard_spawn,
	[100963] = standard_spawn,
	[100961] = window_spawn,
	[100962] = window_spawn,
	[103968] = cloaker_group,
	[103969] = cloaker_group,
	[103971] = cloaker_group,
	[103972] = cloaker_group,
	[103973] = cloaker_group,
	[103974] = cloaker_group,
	[103975] = cloaker_group,
	-- Ammo asset
	[107375] = {
		values = {
			position = Vector3(-2732, 854, -3),
			rotation = Rotation(158, 0, 0),
		},
	},
}
