return {
	flashlights_on = false, -- Flashlights
	saturation_value = -0.2,
	color_grading = { -- Randomized color gradings
		"color_heat",
		"color_nice",
		"color_bhd",
		"color_xgen",
		"color_xxxgen",
		"color_matrix_classic",
		"color_heat_classic",
		"color_bhd_classic",
		"color_nice_classic",
		"color_xgen_classic",
		"color_payday_classic",
		"color_force",
		"color_pinky",
		"color_force_plus",
	},
	environment_override = { -- File override
		["environments/pd2_env_pex/garage/pd2_env_garage_pex"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pex_blue_evening_garage.custom_xml",
		["environments/pd2_env_pex/int/pd2_env_int_pex"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pex_blue_evening_int.custom_xml",
		["environments/pd2_env_pex/ext/pd2_env_ext_pex"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pex_blue_evening.custom_xml",
	},
}
