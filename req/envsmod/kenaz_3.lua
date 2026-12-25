return {
	flashlights_on = false, -- Flashlights
	saturation_value = 0.2,
	color_grading = { -- Randomized color gradings
		"color_force_plus",
		"color_tequila_sunrise",
		"color_xgen_classic",
		"color_xxxgen",
		"color_xgen",
	},
	environment_override = {
		["environments/casino/env_casino_01"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/casino_orange.custom_xml",
	},
}
