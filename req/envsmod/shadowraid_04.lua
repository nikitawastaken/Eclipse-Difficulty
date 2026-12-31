return {
	flashlights_on = true, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_payday",
		"color_heat",
		"color_nice",
		"color_xgen",
		"color_xxxgen",
		"color_matrix_classic",
		"color_bhd_classic",
		"color_heat_classic",
		"color_payday_classic",
	},
	environment_override = { -- File override
		["environments/pd2_kosugi/pd2_kosugi"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/shadow_raid_cloudy.custom_xml",
	},
	effect_spawner = { -- Fog effects and such
		["effects/envsmod/night_time/fog_very_faint_blue"] = {
			{
				position = Vector3(5379, -3333, 1008),
				rotation = Rotation(0, 0, -0),
			},
			{
				position = Vector3(1265, -1936, 1008),
				rotation = Rotation(0, 0, -0),
			},
			{
				position = Vector3(1188, -440, 1008),
				rotation = Rotation(0, 0, -0),
			},
			{
				position = Vector3(-4400, -440, 1008),
				rotation = Rotation(0, 0, -0),
			},
			{
				position = Vector3(3806, 3454, 1032),
				rotation = Rotation(0, 0, -0),
			},
		},
	},
}
