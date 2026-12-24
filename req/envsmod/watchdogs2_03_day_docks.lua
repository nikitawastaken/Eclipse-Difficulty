return {
	flashlights_on = false, -- Flashlights
	saturation_value = -0.2,
	color_grading = { -- Randomized color gradings
		"color_heat",
		"color_bhd",
		"color_xgen",
		"color_xxxgen",
		"color_payday_classic",
		"color_matrix_classic",
		"color_force",
		"color_force_plus",
	},
	environment_override = { -- File override
		["environments/pd2_env_wd2_evening/pd2_env_wd2_evening"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/watchdogs_docks.custom_xml",
	},
}
