return {
	saturation_value = 0.2,
	color_grading = { -- Randomized color gradings
		"color_payday",
		"color_heat",
		"color_nice",
		"color_bhd",
		"color_xgen",
		"color_xxxgen",
		"color_nice_classic",
		"color_payday_classic",
		"color_plus",
		"color_force",
		"color_e3nice",
	},
	environment_override = { -- File override
		["environments/pd2_env_villa_vivaldi/pd2_env_villa_vivaldi"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/big_oil_2_cold_evening.custom_xml",
	},
}
