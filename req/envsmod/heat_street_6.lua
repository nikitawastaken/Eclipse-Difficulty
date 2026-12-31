return {
	flashlights_on = false, -- Flashlights
	saturation_value = -0.2, -- set this to 0.2 if it looks bad
	color_grading = { -- Randomized color gradings
		"color_payday",
		"color_matrix_classic",
		"color_xgen",
		"color_nice_classic",
		"color_payday_classic",
		"color_plus",
		"color_force",
		"color_force_plus",
	},
	environment_override = { -- File override
		["environments/pd2_run/run_inside"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/heat_street_froggy.custom_xml",
		["environments/pd2_run/run_outside"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/heat_street_froggy.custom_xml",
	},
}
