return {
	flashlights_on = true, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_force_plus",
	},
	environment_override = { -- File override
		--	["environments/pd2_env_mid_day/pd2_env_mid_day"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/watchdogs_1_3_night.custom_xml",
		["environments/pd2_env_night/pd2_env_night"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/watchdogs_night1_4.custom_xml",
	},
	effect_spawner = { -- Fog effects and such
		["effects/envsmod/night_time/fog_very_faint_bright_white"] = {
			{
				position = Vector3(-1869, 321, -19),
				rotation = Rotation(0, 0, -0),
			},
			{
				position = Vector3(-1936, 3661, -19),
				rotation = Rotation(0, 0, -0),
			},
			{
				position = Vector3(-2080, -2027, -19),
				rotation = Rotation(0, 0, -0),
			},
		},
	},
}
