return {
	flashlights_on = false, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_payday",
		"color_nice",
		"color_bhd",
		"color_xgen",
		"color_xxxgen",
		"color_matrix_classic",
		"color_payday_classic",
		"color_plus",
		"color_force",
		"color_e3nice",
	},
	environment_override = { -- File override
		["environments/pd2_env_hox1_01/pd2_env_hox1_01"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox1_csgo.custom_xml",
		["environments/pd2_env_hox1_02/pd2_env_hox1_02"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox1_csgo_garage.custom_xml",
	},
	effect_spawner = { -- Fog effects and such
		["effects/envsmod/birds"] = {
			{
				position = Vector3(-6711, -4369, 1448),
				rotation = Rotation(-63, 4, -63),
			},
			{
				position = Vector3(7590, -12012, 1377),
				rotation = Rotation(127, 13, -7),
			},
			{
				position = Vector3(8613, 8151, 937),
				rotation = Rotation(141, 14, -18),
			},
		},
	},
}
