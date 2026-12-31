return {
	flashlights_on = true, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_nice",
		"color_xgen",
		"color_xxxgen",
		"color_matrix_classic",
		"color_bhd_classic",
		"color_heat_classic",
		"color_payday_classic",
		"color_pinky",
	},
	environment_override = { -- File override
		["environments/pd2_hlm1/pd2_hlm1"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hotlinemiami_1_blueevening.custom_xml",
	},
	effect_spawner = { -- Fog effects and such
		["effects/envsmod/birds"] = {
			{
				position = Vector3(4655, -7360, 1860),
				rotation = Rotation(26, 3, -7),
			},
		},
		["effects/envsmod/night_time/fog_very_faint_blue"] = {
			{
				position = Vector3(3817, -2321, 0),
				rotation = Rotation(0, 0, 0),
			},
			{
				position = Vector3(1705, -2860, 0),
				rotation = Rotation(0, 0, 0),
			},
		},
	},
}
