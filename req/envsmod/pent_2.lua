return {
	saturation_value = -0.1,
	color_grading = { -- Randomized color gradings
		"color_nice",
		"color_heat",
		"color_bhd",
		"color_xgen",
		"color_xxxgen",
		"color_matrix_classic",
		"color_bhd_classic",
		"color_payday_classic",
		"color_plus",
		"color_force",
		"color_force_plus",
	},
	environment_override = { -- File override
		["environments/pd2_env_pent/ext/pd2_env_pent_ext"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_blue_pent_ext.custom_xml",
		["environments/pd2_env_pent/int/pd2_env_pent_penthouse_int"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_blue_pent_int.custom_xml",
		["environments/pd2_env_pent/int/pd2_env_pent_elevatorshaft_int"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_blue_elevator.custom_xml",
		["environments/pd2_env_pent/int/pd2_env_pent_lobby_int"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_blue_ground_int.custom_xml",
		["environments/pd2_env_pent/int/pd2_env_pent_garage_int"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_orange_int_garage.custom_xml",
		["environments/pd2_env_pent/ext/pd2_env_pent_ext_groundfloor"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_blue_ground_ext.custom_xml",
	},
}
