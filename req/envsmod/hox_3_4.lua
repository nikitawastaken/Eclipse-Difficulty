return {
	flashlights_on = true, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_xxxgen",
	},
	environment_override = { -- File override
		["environments/pd2_mcmansion_indoor_dark/pd2_mcmansion_indoor_dark"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox_3_green.custom_xml",
		["environments/pd2_mcmansion_indoor_basement/pd2_mcmansion_indoor_basement"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox_3_green.custom_xml",
		["environments/pd2_mcmansion_night/pd2_mcmansion_night"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox_3_green.custom_xml",
	},
}
