return {
	flashlights_on = true, -- Flashlights
	saturation_value = 0.2,
	color_grading = { -- Randomized color gradings
		"color_heat",
		"color_nice",
		"color_bhd",
		"color_xgen",
		"color_xxxgen",
		"color_matrix_classic",
		"color_payday_classic",
		"color_plus",
		"color_force",
		"color_force_plus",
	},
	environment_override = { -- File override
		["environments/pd2_glace/glace_inside"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/glace_2_indoors.custom_xml",
		["environments/pd2_glace/glace_outside"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/glace_2.custom_xml",
	},
}
