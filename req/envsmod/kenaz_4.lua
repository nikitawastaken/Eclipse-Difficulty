return {
	flashlights_on = true, -- Flashlights
	saturation_value = 0.2,
	color_grading = { -- Randomized color gradings
		"color_pinky",
		"color_xgen_classic",
		"color_xxxgen",
		"color_xgen",
		"color_bhd",
		"color_nice",
		"color_plus",
	},
	environment_override = {
		["environments/casino/env_casino_01"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/casino_pink.custom_xml",
	},
}
