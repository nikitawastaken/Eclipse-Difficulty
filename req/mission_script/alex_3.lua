local scripted_enemy = Eclipse.scripted_enemy
local preferred = Eclipse.preferred
local mendoza = {
	enemy = {
		Idstring("units/payday2/characters/ene_gang_mexican_1/ene_gang_mexican_1"),
		Idstring("units/payday2/characters/ene_gang_mexican_2/ene_gang_mexican_2"),
		Idstring("units/payday2/characters/ene_gang_mexican_3/ene_gang_mexican_3"),
		Idstring("units/payday2/characters/ene_gang_mexican_4/ene_gang_mexican_4"),
	},
	values = {
		team = "law1",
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
local fbi_light = {
	enemy = {
		[scripted_enemy.fbi_2] = 2,
		[scripted_enemy.fbi_1] = 1,
	},
}
local fbi_medium = {
	enemy = {
		[scripted_enemy.ready_team_1] = 2,
		[scripted_enemy.fbi_3] = 1,
	},
}
local fbi_heavy = { enemy = scripted_enemy.ready_team_1 }
local fbi_office = {
	enemy = fbi_agents,
}
local bridge_spawn = {
	values = {
		interval = 20,
		interval_balance_mul = { 1.1, 1, 0.9, 0.8 },
	},
}
local cloaker_spawn = {
	values = {
		interval = 30,
	},
}
return {
	[101284] = { -- activateEscape
		ponr = {
			length = 210,
			length_balance_mul = { 1.5, 1.25, 1.125, 1 },
		},
	},
	-- Infinite assault trigger
	[101122] = { -- 75 (difficulty element)
		hunt = true,
	},
	-- Scripted FBI guys
	-- "Office" FBI (ene_fbi_1 and 2 in vanilla)
	[100865] = fbi_office,
	[100866] = fbi_office,
	[101112] = fbi_office,
	[101118] = fbi_office,
	[101126] = fbi_office,
	[101134] = fbi_office,
	-- "Light" FBI (ene_fbi_3 in vanilla)
	[101091] = fbi_light,
	[101092] = fbi_light,
	[101093] = fbi_light,
	[101111] = fbi_light,
	[101113] = fbi_light,
	[101115] = fbi_light,
	[101117] = fbi_light,
	[101119] = fbi_light,
	[101123] = fbi_light,
	[101125] = fbi_light,
	[101127] = fbi_light,
	[101131] = fbi_light,
	[101133] = fbi_light,
	[101135] = fbi_light,
	[101139] = fbi_light,
	-- "Medium" FBI (ene_fbi_swat_1 in vanilla)
	[101109] = fbi_medium,
	[101121] = fbi_medium,
	[101129] = fbi_medium,
	[101137] = fbi_medium,
	-- "Heavy" FBI (ene_fbi_heavy_1 in vanilla)
	[101110] = fbi_heavy,
	[101120] = fbi_heavy,
	[101128] = fbi_heavy,
	[101136] = fbi_heavy,
	-- Scripted Mendozas
	-- Set gangsters to law team (they are not supposed to shoot the cops)
	[100506] = mendoza,
	[100507] = mendoza,
	[100508] = mendoza,
	[100509] = mendoza,
	[100510] = mendoza,
	[100511] = mendoza,
	[101124] = mendoza,
	[101130] = mendoza,
	[101132] = mendoza,
	[101138] = mendoza,
	[101140] = mendoza,
	[101177] = mendoza,
	[101178] = mendoza,
	[101179] = mendoza,
	[101180] = mendoza,
	[101181] = mendoza,
	[101182] = mendoza,
	[101183] = mendoza,
	[101184] = mendoza,
	[100788] = mendoza,
	[100789] = mendoza,
	[100790] = mendoza,
	[100791] = mendoza,
	[100792] = mendoza,
	[100793] = mendoza,
	[100794] = mendoza,
	[100795] = mendoza,
	[100796] = mendoza,
	[100797] = mendoza,
	-- Spawn Group delays
	[101145] = bridge_spawn,
	[101156] = bridge_spawn,
	[101162] = bridge_spawn,
	[101173] = bridge_spawn,
	[100973] = cloaker_spawn,
	[100976] = cloaker_spawn,
	[100977] = cloaker_spawn,
	[100978] = cloaker_spawn,
}
