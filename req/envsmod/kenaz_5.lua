return {
	flashlights_on = false, -- Flashlights
	saturation_value = 0.2,
	color_grading = { -- Randomized color gradings
		"color_pinky",
		"color_tequila_sunrise",
		"color_force_plus",
		"color_xgen_classic",
		"color_xxxgen",
		"color_xgen",
		"color_bhd",
		"color_nice",
		"color_plus",
		"color_force",
		"color_payday_classic",
		"color_nice_classic",
	},
	environment_override = {
		["environments/casino/env_casino_01"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/casino_sunset.custom_xml",
	},
}
