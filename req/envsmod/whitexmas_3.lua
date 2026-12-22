return {
	flashlights_on = true, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_payday",
		"color_xxxgen",
		"color_xgen",
		"color_bhd",
		"color_bhd_classic",
		"color_heat_classic",
		"color_tequila_sunrise",
		"color_pinky",
		"color_force_plus",
	},
	environment_override = {
		["environments/pd2_env_pines/pd2_env_pines"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/whitexmas_pinkevening.custom_xml",
	},
}
