return {
	flashlights_on = true, -- Flashlights
	saturation_value = 0.2,
	color_grading = { -- Randomized color gradings
		"color_heat",
		"color_nice",
		"color_bhd",
		"color_xgen",
		"color_xxxgen",
		"color_bhd_classic",
		"color_heat_classic",
		"color_payday_classic",
		"color_plus",
		"color_force",
		"color_force_plus",
	},
	environment_override = { -- File override
		["environments/pd2_env_xmn_int_parking_garage/pd2_env_xmn_parking_garage"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox1_1_xmn_garage.custom_xml",
		["environments/pd2_env_xmn_exterior/pd2_env_xmn_exterior"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox1_1_xmn_ext.custom_xml",
		["environments/pd2_env_xmn_int_bridge_ext/pd2_env_xmn_int_bridge_ext"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox1_1_xmn_int.custom_xml",
	},
}
