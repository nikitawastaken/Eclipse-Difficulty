return {
	flashlights_on = true, -- Flashlights
	saturation_value = -0.2,
	color_grading = { -- Randomized color gradings
		"color_payday_classic",
		"color_bhd_classic",
		"color_bhd",
		"color_force_plus",
	},
	environment_override = {
		["environments/pd2_env_pines/pd2_env_pines"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/pines_thunder.custom_xml",
	},
}
