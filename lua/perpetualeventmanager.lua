-- Fix Breakin' Feds using Hoxton Breakout narratives during the December event
-- To be removed once Sidetrack add a fix
function PerpetualEventManager.tweak_christmas_heists(tweak_data)
	tweak_data.levels.roberts.is_christmas_heist = true
	tweak_data.levels.hox_1_xmas.is_christmas_heist = true
	tweak_data.levels.hox_2_xmas.is_christmas_heist = true
	tweak_data.narrative.jobs.hox_xmas.contact = tweak_data.narrative.jobs.hox.contact
	tweak_data.narrative.jobs.hox_xmas.variation = true
	tweak_data.narrative.jobs.hox_wrapper.variation_wrapper = {
		{
			id = "hox_xmas",
			name_id = "heist_variation_xmas",
		},
		{
			id = "hox",
			name_id = "heist_variation_regular",
		},
	}
	tweak_data.levels.brb.is_christmas_heist = true
	tweak_data.levels.tag_xmas.is_christmas_heist = true
	tweak_data.narrative.jobs.tag_xmas.contact = tweak_data.narrative.jobs.tag.contact
	tweak_data.narrative.jobs.tag_xmas.variation = true
	tweak_data.narrative.jobs.tag_wrapper.variation_wrapper = {
		{
			id = "tag_xmas",
			name_id = "heist_variation_xmas",
		},
		{
			id = "tag",
			name_id = "heist_variation_regular",
		},
	}
	tweak_data.levels.fex_xmas.is_christmas_heist = true
	tweak_data.narrative.jobs.fex_xmas.contact = tweak_data.narrative.jobs.fex.contact
	tweak_data.narrative.jobs.fex_xmas.variation = true
	tweak_data.narrative.jobs.fex_wrapper.variation_wrapper = {
		{
			id = "fex_xmas",
			name_id = "heist_variation_xmas",
		},
		{
			id = "fex",
			name_id = "heist_variation_regular",
		},
	}
end
