return {
	flashlights_on = true, -- Flashlights
	saturation_value = 0.2,
	color_grading = { -- Randomized color gradings
		"color_xxxgen",
		"color_bhd",
		"color_plus",
		"color_payday_classic",
		"color_payday",
		"color_force_plus",
	},
	environment_override = { -- File override
		["environments/pd2_env_midday/pd2_env_midday"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/arm_hcm_1.custom_xml",
	},
}
