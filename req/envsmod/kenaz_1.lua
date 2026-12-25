return {
	flashlights_on = true, -- Flashlights
	saturation_value = -0.2,
	color_grading = { -- Randomized color gradings
		"color_force_plus",
	},
	environment_override = {
		["environments/casino/env_casino_01"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/casino_night.custom_xml",
	},
}
