-- Move festive heist reskins into separate contracts. Only un-hide them during the Christmas season.
function PerpetualEventManager.tweak_christmas_heists(tweak_data)
	tweak_data.levels.roberts.is_christmas_heist = true
	tweak_data.levels.brb.is_christmas_heist = true

	-- Add festive heist reskins
	local xmn_spawn_chance_mul = tweak_data.narrative.xmn_spawn_chance_mul or 1

	tweak_data.narrative.jobs.hox_xmn.contact = "the_dentist"	
	tweak_data.narrative.jobs.hox_xmn.spawn_chance_multiplier = xmn_spawn_chance_mul
	
	tweak_data.narrative.jobs.tag_xmn.contact = "locke"
	tweak_data.narrative.jobs.tag_xmn.spawn_chance_multiplier = xmn_spawn_chance_mul

--	tweak_data.narrative.jobs.fex_xmn.contact = "vlad"
--	tweak_data.narrative.jobs.fex_xmn.spawn_chance_multiplier = xmn_spawn_chance_mul
end
