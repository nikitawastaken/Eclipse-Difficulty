return {
	flashlights_on = false, -- Flashlights
	saturation_value = -0.2,
	color_grading = { -- Randomized color gradings
		"color_nice",
		"color_bhd",
		"color_xgen",
		"color_payday",
		"color_bhd_classic",
		"color_payday_classic",
		"color_plus",
		"color_force",
	},
	environment_override = { -- File override
		["environments/pd2_env_wd2_evening/pd2_env_wd2_evening"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/watchdogs_docks2.custom_xml",
	},
}
