return {
	flashlights_on = true, -- Flashlights
	saturation_value = 0.2,
	color_grading = { -- Randomized color gradings
		"color_nice",
		"color_xgen",
		"color_xxxgen",
		"color_matrix_classic",
		"color_payday_classic",
		"color_plus",
	},
	environment_override = { -- File override
		["environments/pd2_env_xmn_hox2_entrance/pd2_env_xmn_hox2_entrance"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox2_2_xmn.custom_xml",
		["environments/pd2_env_xmn_hox2_entrance_bridge/pd2_env_xmn_hox2_entrance_bridge"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox2_2_xmn.custom_xml",
		["environments/pd2_env_xmn_hox2_parking_garage/pd2_env_xmn_hox2_parking_garage"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox2_2_xmn.custom_xml",
		["environments/pd2_env_xmn_hox2/pd2_env_xmn_hox2"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/hox2_2_xmn.custom_xml",
	},
}
