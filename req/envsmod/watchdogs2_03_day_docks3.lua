return {
	flashlights_on = false, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_nice",
		"color_xgen",
		"color_payday",
		"color_payday_classic",
		"color_plus",
		"color_force",
	},
	environment_override = { -- File override
		["environments/pd2_env_wd2_evening/pd2_env_wd2_evening"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/watchdogs_docks_evening.custom_xml",
	},
}
