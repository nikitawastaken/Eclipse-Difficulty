return {
	flashlights_on = true, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_nice",
		"color_xgen",
		"color_bhd",
		"color_xxxgen",
		"color_payday",
		"color_bhd_classic",
		"color_nice_classic",
		"color_payday_classic",
	},
	environment_override = { -- File override
		["environments/pd2_peta2_new_try/pd2_peta2_new_try"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/peta2_4.custom_xml",
		["environments/pd2_peta2_new_try_outside/pd2_peta2_new_try_outside"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/peta2_4.custom_xml",
	},
}
