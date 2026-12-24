return {
	flashlights_on = false, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_payday",
		"color_nice",
		"color_bhd",
		"color_xgen",
		"color_xxxgen",
		"color_matrix_classic",
		"color_nice_classic",
		"color_payday_classic",
		"color_plus",
		"color_force",
		"color_e3nice",
		"color_pinky",
	},
	environment_override = { -- File override
		["environments/pd2_mcmansion_indoor_dark/pd2_mcmansion_indoor_dark"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox_3_blue_evening_int.custom_xml",
		["environments/pd2_mcmansion_indoor_basement/pd2_mcmansion_indoor_basement"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox_3_blue_evening_int.custom_xml",
		["environments/pd2_mcmansion_night/pd2_mcmansion_night"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox_3_blue_evening_ext.custom_xml",
	},
}
