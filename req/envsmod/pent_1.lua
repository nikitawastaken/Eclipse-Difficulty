return {
	saturation_value = -0.1,
	color_grading = { -- Randomized color gradings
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
		["environments/pd2_env_pent/ext/pd2_env_pent_ext"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_orange_outside_penthouseroof.custom_xml",
		["environments/pd2_env_pent/int/pd2_env_pent_penthouse_int"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_orange_int_penthouse.custom_xml",
		["environments/pd2_env_pent/int/pd2_env_pent_elevatorshaft_int"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_orange_int_elevator.custom_xml",
		["environments/pd2_env_pent/int/pd2_env_pent_lobby_int"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_orange_int_groundlobby.custom_xml",
		["environments/pd2_env_pent/int/pd2_env_pent_garage_int"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_blue_garage_int.custom_xml",
		["environments/pd2_env_pent/ext/pd2_env_pent_ext_groundfloor"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pent_orange_outside_ground.custom_xml",
	},
}
