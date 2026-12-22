return {
	flashlights_on = false, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_payday",
		"color_heat",
		"color_nice",
		"color_bhd",
		"color_xgen",
		"color_heat_classic",
		"color_nice_classic",
		"color_matrix_classic",
		"color_payday_classic",
		"color_plus",
		"color_force",
		"color_pinky",
	},
	environment_override = { -- File override
		["environments/pd2_env_rat_night/pd2_env_rat_night"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/rats_1_5.custom_xml",
	},
	effect_spawner = { -- Fog effects and such
		["effects/envsmod/birds"] = {
			{
				position = Vector3(-3775, -1350, 1820),
				rotation = Rotation(29, 39, -61),
			},
		},
	},
}
