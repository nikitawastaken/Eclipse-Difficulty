return {
	flashlights_on = false, -- Flashlights
	color_grading = { -- Randomized color gradings
		"color_nice",
		"color_xgen",
		"color_xxxgen",
		"color_nice_classic",
		"color_plus",
		"color_force",
		"color_e3nice",
		"color_force_plus",
		"color_pinky",
	},
	environment_override = { -- File override
		["environments/pd2_friend/pd2_friend"] = tostring(Eclipse.mod_path) .. "assets/environments/custom/scarface_sunset_orange.custom_xml",
	},
}
