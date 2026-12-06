return {
	flashlights_on = true, -- Flashlights
	saturation_value = 0.2,
	color_grading = { -- Randomized color gradings
		"color_nice",
		"color_xgen",
		"color_xxxgen",
		"color_nice_classic",
		"color_xgen_classic",
		"color_plus",
		"color_force",
		"color_force_plus",
	},
	environment_override = { -- File override
		["environments/pd2_env_fex/int/pd2_env_fex_int"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox1_1_xmn_garage.custom_xml",
		["environments/pd2_env_fex/ext/pd2_env_fex_ext"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox1_1_xmn_ext.custom_xml",
	},
}
