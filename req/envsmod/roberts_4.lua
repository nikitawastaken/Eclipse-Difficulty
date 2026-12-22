return {
	flashlights_on = false, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_bhd",
		"color_nice",
		"color_xgen",
		"color_xxxgen",
		"color_matrix_classic",
		"color_bhd_classic",
		"color_plus",
		"color_e3nice",
	},
	environment_override = { -- File override
		["environments/env_csgo_de_bank/env_csgo_de_bank"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/roberts_nice_evening.custom_xml",
	},
}
