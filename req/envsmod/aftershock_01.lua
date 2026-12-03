return {
	flashlights_on = false, -- Flashlights
	saturation_value = 0.2,
	color_grading = { -- Randomized color gradings
		"color_xxxgen",
		"color_xgen",
		"color_payday_classic",
		"color_nice",
		"color_force",
		"color_bhd_classic",
		"color_e3nice",
	},
	environment_override = { -- File override
		["environments/pd2_lxa_river/pd2_lxa_river"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/aftershock_1.custom_xml",
	},
	effect_spawner = { -- Fog effects and such
		["effects/envsmod/birds"] = {
			{
				position = Vector3(-4482, -8306, 1833),
				rotation = Rotation(-36, 2, -5),
			},
			{
				position = Vector3(-3475, -1900, 2064),
				rotation = Rotation(-55, 8, -10),
			},
			{
				position = Vector3(8725, 13600, 2738),
				rotation = Rotation(-129, 7, -5),
			},
		},
	},
}
