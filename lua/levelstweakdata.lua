local vanilla_outfits = Eclipse.settings.player_styles == 1
local vanilla_outfits = Eclipse.settings.player_styles == 1
local expanded_outfits = Eclipse.settings.player_styles == 2
local no_outfits = Eclipse.settings.player_styles == 3

Hooks:PostHook(LevelsTweakData, "init", "eclipse_init", function(self)
	-- Add flashlights to more heists
	self.welcome_to_the_jungle_1_night.flashlights_on = true
	self.framing_frame_1.flashlights_on = true
	self.election_day_2.flashlights_on = true
	self.watchdogs_1_night.flashlights_on = true
	self.watchdogs_2.flashlights_on = true
	self.firestarter_1.flashlights_on = true
	self.firestarter_2.flashlights_on = true
	self.alex_1.flashlights_on = true
	self.alex_2.flashlights_on = true
	self.alex_3.flashlights_on = true
	self.rat.flashlights_on = true
	self.nightclub.flashlights_on = true
	self.escape_cafe.flashlights_on = true
	self.escape_park.flashlights_on = true
	self.escape_overpass.flashlights_on = true -- it's actually night time
	self.escape_overpass_night.flashlights_on = true
	self.arm_und.flashlights_on = true
	self.kosugi.flashlights_on = true
	self.dark.flashlights_on = true
	self.gallery.flashlights_on = true
	self.hox_3.flashlights_on = true
	self.crojob3_night.flashlights_on = true
	self.short1_stage1.flashlights_on = true
	self.spa.flashlights_on = true
	self.glace.flashlights_on = true -- PDTH vibes
	self.dah.flashlights_on = true -- PDTH vibes
	self.sah.flashlights_on = true
	self.deep.flashlights_on = true

	--  Enable megaphone cop announcemens on specific levels
	self.branchbank.has_megaphone_cop = true
	self.four_stores.has_megaphone_cop = true
	self.mallcrasher.has_megaphone_cop = true
	self.family.has_megaphone_cop = true
	self.firestarter_3.has_megaphone_cop = true
	self.election_day_3.has_megaphone_cop = true
	self.election_day_3_skip1.has_megaphone_cop = true
	self.election_day_3_skip2.has_megaphone_cop = true
	self.roberts.has_megaphone_cop = true
	self.big.has_megaphone_cop = true
	self.red2.has_megaphone_cop = true
	self.man.has_megaphone_cop = true
	self.moon.has_megaphone_cop = true
	self.brb.has_megaphone_cop = true
	self.chas.has_megaphone_cop = true

	-- Set AI group types (factions)
	self.vit.ai_group_type = "america"

	self.pines.ai_group_type = "russia"

	self.haunted.ai_group_type = "zombie"
	self.help.ai_group_type = "zombie"
	self.nail.ai_group_type = "zombie"

	self.dark.ai_group_type = "murkywater"
	self.kosugi.ai_group_type = "murkywater"
	self.shoutout_raid.ai_group_type = "murkywater"
	self.wwh.ai_group_type = "murkywater"

	-- Set Group AI presets that determine spawngroup composition and distribution
	self.jewelry_store.group_ai_preset = "small_urban"
	self.ukrainian_job.group_ai_preset = "small_urban"
	self.branchbank.group_ai_preset = "small_urban"
	self.four_stores.group_ai_preset = "small_urban"
	self.mallcrasher.group_ai_preset = "small_urban"
	self.nightclub.group_ai_preset = "small_urban"
	self.family.group_ai_preset = "small_urban"
	self.gallery.group_ai_preset = "small_urban"
	self.arm_for.group_ai_preset = "heavy_response"
	self.watchdogs_2.group_ai_preset = "heavy_response"
	self.watchdogs_2_day.group_ai_preset = "heavy_response"
	self.firestarter_2.group_ai_preset = "heavy_response"
	self.firestarter_3.group_ai_preset = "heavy_response"
	self.man.group_ai_preset = "heavy_response"
	self.crojob2.group_ai_preset = "heavy_response"
	self.crojob3.group_ai_preset = "heavy_response"
	self.crojob3_night.group_ai_preset = "heavy_response"
	self.rvd2.group_ai_preset = "heavy_response"
	self.vit.group_ai_preset = "heavy_response"
	self.trai.group_ai_preset = "heavy_response"
	self.welcome_to_the_jungle_2.group_ai_preset = "remote"
	self.peta2.group_ai_preset = "remote"
	self.chew.group_ai_preset = "remote"
	self.wwh.group_ai_preset = "remote"
	self.mex.group_ai_preset = "remote"
	self.mex_cooking.group_ai_preset = "remote"
	self.chca.group_ai_preset = "remote"
	self.deep.group_ai_preset = "remote"

	-- Set force presets
	self.chew.force_size_preset = "reduced_t3"
	self.haunted.force_size_preset = "reduced_t3"
	self.hvh.force_size_preset = "reduced_t3"
	self.mia_2.force_size_preset = "reduced_t3"

	self.chill_combat.force_size_preset = "reduced_t2"
	self.bph.force_size_preset = "reduced_t2"
	self.fex.force_size_preset = "reduced_t2"
	self.framing_frame_3.force_size_preset = "reduced_t2"
	self.nmh.force_size_preset = "reduced_t2"
	self.vit.force_size_preset = "reduced_t2"

	self.chca.force_size_preset = "reduced_t1"
	self.des.force_size_preset = "reduced_t1"
	self.flat.force_size_preset = "reduced_t1"
	self.moon.force_size_preset = "reduced_t1"
	self.nail.force_size_preset = "reduced_t1"
	self.pbr2.force_size_preset = "reduced_t1"
	self.roberts.force_size_preset = "reduced_t1"
	self.wwh.force_size_preset = "reduced_t1"

	self.bex.force_size_preset = "increased_t1"
	self.corp.force_size_preset = "increased_t1"
	self.crojob2.force_size_preset = "increased_t1"
	self.friend.force_size_preset = "increased_t1"
	self.kenaz.force_size_preset = "increased_t1"
	self.shoutout_raid.force_size_preset = "increased_t1"
	self.trai.force_size_preset = "increased_t1"

	-- Set difficulty scaling presets
	self.escape_park.difficulty_scaling_preset = "timed"
	self.escape_cafe_day.difficulty_scaling_preset = "timed"
	self.escape_park_day.difficulty_scaling_preset = "timed"
	self.escape_cafe.difficulty_scaling_preset = "timed"
	self.escape_street.difficulty_scaling_preset = "timed"
	self.escape_overpass.difficulty_scaling_preset = "timed"
	self.escape_overpass_night.difficulty_scaling_preset = "timed"

	self.auc.difficulty_scaling_preset = "regroup_random"
	self.big.difficulty_scaling_preset = "regroup_random"
	self.bex.difficulty_scaling_preset = "regroup_random"
	self.chas.difficulty_scaling_preset = "regroup_random"
	self.chca.difficulty_scaling_preset = "regroup_random"
	self.crojob2.difficulty_scaling_preset = "regroup_random"
	self.crojob3.difficulty_scaling_preset = "regroup_random"
	self.crojob3_night.difficulty_scaling_preset = "regroup_random"
	self.dah.difficulty_scaling_preset = "regroup_random"
	self.dinner.difficulty_scaling_preset = "regroup_random"
	self.fex.difficulty_scaling_preset = "regroup_random"
	self.flat.difficulty_scaling_preset = "regroup_random"
	self.friend.difficulty_scaling_preset = "regroup_random"
	self.glace.difficulty_scaling_preset = "regroup_random"
	self.hox_1.difficulty_scaling_preset = "regroup_random"
	self.hox_2.difficulty_scaling_preset = "regroup_random"
	self.jolly.difficulty_scaling_preset = "regroup_random"
	self.mia_1.difficulty_scaling_preset = "regroup_random"
	self.mex.difficulty_scaling_preset = "regroup_random"
	self.mus.difficulty_scaling_preset = "regroup_random"
	self.pal.difficulty_scaling_preset = "regroup_random"
	self.pbr2.difficulty_scaling_preset = "regroup_random"
	self.pent.difficulty_scaling_preset = "regroup_random"
	self.peta.difficulty_scaling_preset = "regroup_random"
	self.peta2.difficulty_scaling_preset = "regroup_random"
	self.ranc.difficulty_scaling_preset = "regroup_random"
	self.red2.difficulty_scaling_preset = "regroup_random"
	self.run.difficulty_scaling_preset = "regroup_random"
	self.sand.difficulty_scaling_preset = "regroup_random"
	self.trai.difficulty_scaling_preset = "regroup_random"

	self.watchdogs_1.difficulty_scaling_preset = "regroup_aggressive"
	self.watchdogs_1_night.difficulty_scaling_preset = "regroup_aggressive"
	self.watchdogs_2.difficulty_scaling_preset = "regroup_aggressive"
	self.watchdogs_2_day.difficulty_scaling_preset = "regroup_aggressive"
	self.firestarter_1.difficulty_scaling_preset = "regroup_aggressive"
	self.firestarter_2.difficulty_scaling_preset = "regroup_aggressive"
	self.firestarter_3.difficulty_scaling_preset = "regroup_aggressive"
	self.hox_3.difficulty_scaling_preset = "regroup_aggressive"
	self.rvd1.difficulty_scaling_preset = "regroup_aggressive"
	self.rvd2.difficulty_scaling_preset = "regroup_aggressive"

	self.arm_for.difficulty_scaling_preset = "regroup_slow"
	self.born.difficulty_scaling_preset = "regroup_slow"

	self.pex.difficulty_scaling_preset = "sustain_aggressive"

	self.man.difficulty_scaling_preset = "sustain_slow"

	self.corp.difficulty_scaling_preset = "scripted"
	self.deep.difficulty_scaling_preset = "scripted"
	self.des.difficulty_scaling_preset = "scripted"
	self.kenaz.difficulty_scaling_preset = "scripted"
	self.mad.difficulty_scaling_preset = "scripted"
	self.pbr.difficulty_scaling_preset = "scripted"
	self.vit.difficulty_scaling_preset = "scripted"

	-- stealth bonus changes
	-- reduce the max possible stealth bonus from 25% to 15% to match with the heat xp bonus (with the exception of The White House)
	-- the stealth bonus is tweaked based on the heist, how many days it has and how risky the job/day is
	-- low risk heists
	self.gallery.ghost_bonus = 0.05 -- to be consistent with Framing Frame Day 1
	self.mallcrasher.ghost_bonus = 0.05 -- it's possible to stealth mallcrasher, i'm serious
	self.nightclub.ghost_bonus = 0.05 -- it's a basic heist (from 10%)
	self.branchbank.ghost_bonus = 0.05 -- same as here (from 10%)
	-- normal risks heists
	self.kosugi.ghost_bonus = 0.1 -- increase the bonus to 10% (from 5%)
	self.dark.ghost_bonus = 0.1 -- decrease the bonus to 10% (from 15%)
	self.hox_3.ghost_bonus = 0.15 -- increase the bonus to 15% (from 10%)
	self.bex.ghost_bonus = 0.1 -- Slik Road, City of Gold and Texas Heat heists all have bonus decreased to 10% (except final heists, Border Crossing and Lost In Transit)
	self.pex.ghost_bonus = 0.1
	self.chas.ghost_bonus = 0.1
	self.sand.ghost_bonus = 0.1
	self.chca.ghost_bonus = 0.1
	self.ranc.ghost_bonus = 0.1
	self.corp.ghost_bonus = 0.1
	-- high risk heists
	self.mex.ghost_bonus = 0.15 -- tedious heist
	self.arm_for.ghost_bonus = 0.15 -- high risk job involing US Army
	self.arena.ghost_bonus = 0.15 -- Alesso Heist is pretty long even on stealth
	self.kenaz.ghost_bonus = 0.15 -- same as GGC
	self.dah.ghost_bonus = 0.15 -- increase to 15% (from 10%)
	self.vit.ghost_bonus = 0.2 -- The Greatest Heist of All
	self.trai.ghost_bonus = 0.15 -- high risk job involing US Army
	self.auc.ghost_bonus = 0.15 -- increase to 15% (from 10%)

	-- multi day heists
	-- Big Oil (5% for Big Oil day 1 from fucking 15%)
	self.welcome_to_the_jungle_1.ghost_bonus = 0.05
	self.welcome_to_the_jungle_1_night.ghost_bonus = 0.05
	-- Framing Frame (5% in day 1, 3% in day 2 and 7% on day 3 to reach the max 15% stealth bonus)
	self.framing_frame_1.ghost_bonus = 0.05
	self.framing_frame_2.ghost_bonus = 0.03
	self.framing_frame_3.ghost_bonus = 0.07
	-- Election Day (3% in day 1 and 7% on day 2 if it's not Plan C)
	self.election_day_1.ghost_bonus = 0.03
	self.election_day_2.ghost_bonus = 0.07
	-- Firestarter (5% for all days, resulting in 15% stealth bonus max)
	self.firestarter_1.ghost_bonus = 0.05
	self.firestarter_2.ghost_bonus = 0.05
	self.firestarter_3.ghost_bonus = 0.05

	-- heists that shouldn't have/don't give stealth bonus (they're not possible to beat)
	self.nmh.ghost_bonus = nil
	self.cage.ghost_bonus = nil -- it doesn't even give 10% stealth bonus upon completeing it

	-- Replace DC beat cops with appropriate ones based on the city

	-- NYPD
	self.red2.ai_unit_group_overrides = {
		cs_cop_1 = {
			america = {
				Idstring("units/payday2/characters/ene_nyc_cop_1/ene_nyc_cop_1"),
			},
		},
		cs_cop_2 = {
			america = {
				Idstring("units/payday2/characters/ene_nyc_cop_2/ene_nyc_cop_2"),
			},
		},
		cs_cop_3 = {
			america = {
				Idstring("units/payday2/characters/ene_nyc_cop_3/ene_nyc_cop_3"),
			},
		},
		cs_cop_4 = {
			america = {
				Idstring("units/payday2/characters/ene_nyc_cop_4/ene_nyc_cop_4"),
			},
		},
		cs_cop_1_2 = {
			america = {
				Idstring("units/payday2/characters/ene_nyc_cop_1/ene_nyc_cop_1"),
				Idstring("units/payday2/characters/ene_nyc_cop_2/ene_nyc_cop_2"),
			},
		},
		cs_cop_1_4 = {
			america = {
				Idstring("units/payday2/characters/ene_nyc_cop_1/ene_nyc_cop_1"),
				Idstring("units/payday2/characters/ene_nyc_cop_4/ene_nyc_cop_4"),
			},
		},
		cs_cop_2_3 = {
			america = {
				Idstring("units/payday2/characters/ene_nyc_cop_2/ene_nyc_cop_2"),
				Idstring("units/payday2/characters/ene_nyc_cop_3/ene_nyc_cop_3"),
			},
		},
		cs_cop_3_4 = {
			america = {
				Idstring("units/payday2/characters/ene_nyc_cop_3/ene_nyc_cop_3"),
				Idstring("units/payday2/characters/ene_nyc_cop_4/ene_nyc_cop_4"),
			},
		},
		cs_cop = {
			america = {
				Idstring("units/payday2/characters/ene_nyc_cop_1/ene_nyc_cop_1"),
				Idstring("units/payday2/characters/ene_nyc_cop_2/ene_nyc_cop_2"),
				Idstring("units/payday2/characters/ene_nyc_cop_3/ene_nyc_cop_3"),
				Idstring("units/payday2/characters/ene_nyc_cop_4/ene_nyc_cop_4"),
			},
		},
	}
	self.run.ai_unit_group_overrides = self.red2.ai_unit_group_overrides
	self.flat.ai_unit_group_overrides = self.red2.ai_unit_group_overrides
	self.glace.ai_unit_group_overrides = self.red2.ai_unit_group_overrides
	self.dah.ai_unit_group_overrides = self.red2.ai_unit_group_overrides
	self.nmh.ai_unit_group_overrides = self.red2.ai_unit_group_overrides
	self.spa.ai_unit_group_overrides = self.red2.ai_unit_group_overrides
	self.brb.ai_unit_group_overrides = self.red2.ai_unit_group_overrides

	-- LAPD
	self.rvd1.ai_unit_group_overrides = {
		cs_cop_1 = {
			america = {
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_1/ene_la_cop_1"),
			},
		},
		cs_cop_2 = {
			america = {
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_2/ene_la_cop_2"),
			},
		},
		cs_cop_3 = {
			america = {
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_3/ene_la_cop_3"),
			},
		},
		cs_cop_4 = {
			america = {
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_4/ene_la_cop_4"),
			},
		},
		cs_cop_1_2 = {
			america = {
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_1/ene_la_cop_1"),
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_2/ene_la_cop_2"),
			},
		},
		cs_cop_1_4 = {
			america = {
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_1/ene_la_cop_1"),
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_4/ene_la_cop_4"),
			},
		},
		cs_cop_2_3 = {
			america = {
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_2/ene_la_cop_2"),
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_3/ene_la_cop_3"),
			},
		},
		cs_cop_3_4 = {
			america = {
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_3/ene_la_cop_3"),
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_4/ene_la_cop_4"),
			},
		},
		cs_cop = {
			america = {
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_1/ene_la_cop_1"),
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_2/ene_la_cop_2"),
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_3/ene_la_cop_3"),
				Idstring("units/pd2_dlc_rvd/characters/ene_la_cop_4/ene_la_cop_4"),
			},
		},
	}
	self.rvd2.ai_unit_group_overrides = self.rvd1.ai_unit_group_overrides
	self.kenaz.ai_unit_group_overrides = self.rvd1.ai_unit_group_overrides
	self.jolly.ai_unit_group_overrides = self.rvd1.ai_unit_group_overrides
	self.pal.ai_unit_group_overrides = self.rvd1.ai_unit_group_overrides
	self.friend.ai_unit_group_overrides = self.rvd1.ai_unit_group_overrides
	self.auc.ai_unit_group_overrides = self.rvd1.ai_unit_group_overrides

	-- SFPD
	self.chas.ai_unit_group_overrides = {
		cs_cop_1 = {
			america = {
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_01/ene_male_chas_police_01"),
			},
		},
		cs_cop_2 = {
			america = {
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_02/ene_male_chas_police_02"),
			},
		},
		cs_cop_3 = {
			america = {
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_03/ene_male_chas_police_03"),
			},
		},
		cs_cop_4 = {
			america = {
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_04/ene_male_chas_police_04"),
			},
		},
		cs_cop_1_2 = {
			america = {
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_01/ene_male_chas_police_01"),
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_02/ene_male_chas_police_02"),
			},
		},
		cs_cop_1_4 = {
			america = {
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_01/ene_male_chas_police_01"),
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_04/ene_male_chas_police_04"),
			},
		},
		cs_cop_2_3 = {
			america = {
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_02/ene_male_chas_police_02"),
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_03/ene_male_chas_police_03"),
			},
		},
		cs_cop_3_4 = {
			america = {
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_03/ene_male_chas_police_03"),
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_04/ene_male_chas_police_04"),
			},
		},
		cs_cop = {
			america = {
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_01/ene_male_chas_police_01"),
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_02/ene_male_chas_police_02"),
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_03/ene_male_chas_police_03"),
				Idstring("units/pd2_dlc_chas/characters/ene_male_chas_police_04/ene_male_chas_police_04"),
			},
		},
	}
	self.sand.ai_unit_group_overrides = self.chas.ai_unit_group_overrides
	self.pent.ai_unit_group_overrides = self.chas.ai_unit_group_overrides

	-- Coast Guard
	self.chca.ai_unit_group_overrides = {
		cs_cop_1 = {
			america = {
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_1/ene_coast_guard_1"),
			},
		},
		cs_cop_2 = {
			america = {
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_2/ene_coast_guard_2"),
			},
		},
		cs_cop_3 = {
			america = {
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_3/ene_coast_guard_3"),
			},
		},
		cs_cop_4 = {
			america = {
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_4/ene_coast_guard_4"),
			},
		},
		cs_cop_1_2 = {
			america = {
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_1/ene_coast_guard_1"),
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_2/ene_coast_guard_2"),
			},
		},
		cs_cop_1_4 = {
			america = {
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_1/ene_coast_guard_1"),
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_4/ene_coast_guard_4"),
			},
		},
		cs_cop_2_3 = {
			america = {
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_2/ene_coast_guard_2"),
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_3/ene_coast_guard_3"),
			},
		},
		cs_cop_3_4 = {
			america = {
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_3/ene_coast_guard_3"),
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_4/ene_coast_guard_4"),
			},
		},
		cs_cop = {
			america = {
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_1/ene_coast_guard_1"),
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_2/ene_coast_guard_2"),
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_3/ene_coast_guard_3"),
				Idstring("units/pd2_dlc_coast_guard/characters/ene_coast_guard_4/ene_coast_guard_4"),
			},
		},
	}

	self.deep.ai_unit_group_overrides = deep_clone(self.chca.ai_unit_group_overrides)

	-- Texas Rangers
	self.ranc.ai_unit_group_overrides = {
		cs_cop_1 = {
			america = {
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_01/ene_male_ranc_ranger_01"),
			},
		},
		cs_cop_2 = {
			america = {
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_02/ene_male_ranc_ranger_02"),
			},
		},
		cs_cop_3 = {
			america = {
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_03/ene_male_ranc_ranger_03"),
			},
		},
		cs_cop_4 = {
			america = {
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_04/ene_male_ranc_ranger_04"),
			},
		},
		cs_cop_1_2 = {
			america = {
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_01/ene_male_ranc_ranger_01"),
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_02/ene_male_ranc_ranger_02"),
			},
		},
		cs_cop_1_4 = {
			america = {
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_01/ene_male_ranc_ranger_01"),
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_04/ene_male_ranc_ranger_04"),
			},
		},
		cs_cop_2_3 = {
			america = {
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_02/ene_male_ranc_ranger_02"),
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_03/ene_male_ranc_ranger_03"),
			},
		},
		cs_cop_3_4 = {
			america = {
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_03/ene_male_ranc_ranger_03"),
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_04/ene_male_ranc_ranger_04"),
			},
		},
		cs_cop = {
			america = {
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_01/ene_male_ranc_ranger_01"),
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_02/ene_male_ranc_ranger_02"),
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_03/ene_male_ranc_ranger_03"),
				Idstring("units/pd2_dlc_ranc/characters/ene_male_ranc_ranger_04/ene_male_ranc_ranger_04"),
			},
		},
	}
	self.dinner.ai_unit_group_overrides = self.ranc.ai_unit_group_overrides
	self.trai.ai_unit_group_overrides = self.ranc.ai_unit_group_overrides
	self.corp.ai_unit_group_overrides = self.ranc.ai_unit_group_overrides

	-- load the missing boat driver lines to Watchdogs day 2
	self.watchdogs_2.package = {
		"packages/narr_watchdogs2",
		"levels/narratives/vlad/cane/world_sounds",
	}
	self.watchdogs_2_day.package = {
		"packages/narr_watchdogs2_day",
		"levels/narratives/vlad/cane/world_sounds",
	}

	-- load the missing Twitch lines to Diamond Store
	self.family.package = {
		"packages/narr_family",
		"levels/narratives/h_alex_must_die/stage_1/world_sounds",
	}

	-- load required gangster vo to heists where it actually needs
	-- for reference: Rats day 1 has regular latin vo,
	-- Rats day 2 has cobra vo,
	-- big oil day 1 has biker vo
	-- and hotline miami day 2 (or 1, doesn't matter) has russian mobster vo
	self.welcome_to_the_jungle_1.package = {
		"packages/narr_jungle1",
		"levels/narratives/h_alex_must_die/stage_2/world_sounds",
	}
	self.welcome_to_the_jungle_1_night.package = {
		"packages/narr_jungle1_night",
		"levels/narratives/h_alex_must_die/stage_2/world_sounds",
	}
	self.alex_3.package = {
		"packages/narr_alex3",
		"levels/narratives/h_alex_must_die/stage_1/world_sounds",
	}
	self.nightclub.package = {
		"packages/vlad_nightclub",
		"levels/narratives/dentist/mia/stage2/world_sounds",
		"levels/narratives/classics/dah/world_sounds",
	}
	self.jolly.package = {
		"packages/jolly",
		"levels/narratives/dentist/mia/stage2/world_sounds",
	}
	self.cane.package = {
		"packages/cane",
		"levels/narratives/e_welcome_to_the_jungle/stage_1/world_sounds",
	}
	self.chew.package = {
		"packages/lvl_chew",
		"levels/narratives/e_welcome_to_the_jungle/stage_1/world_sounds",
	}
	self.short2_stage1.package = {
		"packages/job_short2_stage1",
		"levels/narratives/dentist/mia/stage2/world_sounds",
	}
	self.flat.package = {
		"packages/narr_flat",
		"levels/narratives/h_alex_must_die/stage_2/world_sounds",
	}
	self.friend.package = {
		"packages/lvl_friend",
		"levels/narratives/h_alex_must_die/stage_1/world_sounds",
	}
	self.spa.package = {
		"packages/job_spa",
		"levels/narratives/dentist/mia/stage2/world_sounds",
	}
	self.mex.package = {
		"packages/job_mex",
		"levels/narratives/h_alex_must_die/stage_1/world_sounds",
	}
	self.mex_cooking.package = {
		"packages/job_mex2",
		"levels/narratives/h_alex_must_die/stage_1/world_sounds",
	}
	self.fex.package = {
		"packages/job_fex",
		"levels/narratives/h_alex_must_die/stage_1/world_sounds",
	}
	self.chas.package = {
		"packages/job_chas",
		"levels/narratives/h_alex_must_die/stage_1/world_sounds",
	}
	self.sand.package = {
		"packages/job_sand",
		"levels/narratives/h_alex_must_die/stage_1/world_sounds",
	}
	self.chca.package = {
		"packages/job_chca",
		"levels/narratives/h_alex_must_die/stage_1/world_sounds",
	}
	self.pent.package = {
		"packages/job_pent",
		"levels/narratives/h_alex_must_die/stage_1/world_sounds",
		"levels/narratives/dentist/mia/stage2/world_sounds",
	}

	-- Add custom packages
	local function add_package(level_tweak, package)
		local level_package_new = {}

		if level_tweak.package then
			if type(level_tweak.package) == "string" then
				table.insert(level_package_new, level_tweak.package)
			elseif type(level_tweak.package) == "table" then
				level_package_new = clone(level_tweak.package)
			end
		end

		table.insert(level_package_new, package)

		level_tweak.package = level_package_new
	end

	local bikers_female_package = "packages/custom/bikers_female"
	add_package(self.welcome_to_the_jungle_1, bikers_female_package)
	add_package(self.welcome_to_the_jungle_1_night, bikers_female_package)
	add_package(self.cane, bikers_female_package)
	add_package(self.mex, bikers_female_package)

	local coast_guard_package = "packages/custom/coast_guard"
	add_package(self.chca, coast_guard_package)
	add_package(self.deep, coast_guard_package)

	local deep_security_package = "packages/custom/deep_security"
	add_package(self.ranc, deep_security_package)
	add_package(self.corp, deep_security_package)

	local fbi_office_package = "packages/custom/fbi_office"
	add_package(self.firestarter_2, fbi_office_package)
	add_package(self.watchdogs_1, fbi_office_package)
	add_package(self.watchdogs_1_night, fbi_office_package)
	add_package(self.watchdogs_2, fbi_office_package)
	add_package(self.watchdogs_2_day, fbi_office_package)
	add_package(self.alex_3, fbi_office_package)

	local fbi_security_package = "packages/custom/fbi_security"
	add_package(self.watchdogs_1, fbi_security_package)
	add_package(self.watchdogs_1_night, fbi_security_package)
	add_package(self.watchdogs_2, fbi_security_package)
	add_package(self.watchdogs_2_day, fbi_security_package)
	add_package(self.firestarter_1, fbi_security_package)
	add_package(self.firestarter_2, fbi_security_package)
	add_package(self.firestarter_3, fbi_security_package)
	add_package(self.alex_1, fbi_security_package)
	add_package(self.alex_2, fbi_security_package)
	add_package(self.alex_3, fbi_security_package)
	add_package(self.hox_2, fbi_security_package)
	add_package(self.man, fbi_security_package)

	local gensec_security_package = "packages/custom/gensec_security"
	add_package(self.arena, gensec_security_package)
	add_package(self.big, gensec_security_package)
	add_package(self.dah, gensec_security_package)
	add_package(self.election_day_1, gensec_security_package)
	add_package(self.election_day_2, gensec_security_package)

	local la_cops_package = "packages/custom/la_cops"
	add_package(self.kenaz, la_cops_package)
	add_package(self.pal, la_cops_package)
	add_package(self.friend, la_cops_package)

	local murkywater_package = "packages/custom/murkywater"
	add_package(self.dah, murkywater_package)
	add_package(self.brb, murkywater_package)

	local murkywater_bulldozers_package = "packages/custom/murkywater_bulldozers"
	add_package(self.pbr2, murkywater_bulldozers_package)
	add_package(self.dinner, murkywater_bulldozers_package)

	local nyc_cops_package = "packages/custom/nyc_cops"
	add_package(self.red2, nyc_cops_package)
	add_package(self.run, nyc_cops_package)
	add_package(self.flat, nyc_cops_package)
	add_package(self.glace, nyc_cops_package)
	add_package(self.dah, nyc_cops_package)
	add_package(self.nmh, nyc_cops_package)
	add_package(self.brb, nyc_cops_package)
	add_package(self.spa, nyc_cops_package)

	local nyc_security_package = "packages/custom/nyc_security"
	add_package(self.red2, nyc_security_package)
	add_package(self.glace, nyc_security_package)
	add_package(self.nmh, nyc_security_package)
	add_package(self.dinner, nyc_security_package)
	add_package(self.fish, nyc_security_package)

	local ranc_rangers_package = "packages/custom/ranc_rangers"
	add_package(self.dinner, ranc_rangers_package)
	add_package(self.trai, ranc_rangers_package)

	local security_2_package = "packages/custom/security_2"
	add_package(self.election_day_3, security_2_package)
	add_package(self.election_day_3_skip1, security_2_package)
	add_package(self.election_day_3_skip2, security_2_package)
	add_package(self.brb, security_2_package)
	add_package(self.pent, security_2_package)
	add_package(self.corp, security_2_package)

	local us_army_package = "packages/custom/us_army"
	add_package(self.arm_for, us_army_package)
	add_package(self.roberts, us_army_package)
	add_package(self.crojob2, us_army_package)
	add_package(self.crojob3, us_army_package)
	add_package(self.jolly, us_army_package)
	add_package(self.peta2, us_army_package)
	add_package(self.vit, us_army_package)
	add_package(self.trai, us_army_package)

	-- Add custom environment variants
	local additive_weight_value = 1
	local is_jason = os.date("%A %d") == "Friday 13"
	local is_halloween = os.date("%B") == "October" and (os.date("%d") > "26") and (os.date("%d") < "32")
	if is_jason or is_halloween then
		additive_weight_value = 6942069
	else
		additive_weight_value = 0
	end

	self.branchbank.random_environments = {
		["branchbank01"] = 3,
		["branchbank02"] = 3,
		["branchbank03"] = 3,
		["branchbank04"] = 3,
		["branchbank05"] = 3,
		["branchbank_old"] = 2,
		["branchbank01_night"] = 1,
	}
	self.four_stores.random_environments = {
		["fourstores_01"] = 3,
		["fourstores_02"] = 3,
		["fourstores_03"] = 3,
		["default"] = 2,
	}
	self.jewelry_store.random_environments = {
		["jewelry_01"] = 2,
		["jewelry_02"] = 2,
		["jewelry_03"] = 2,
		["jewelry_04"] = 2,
		["jewelry_05"] = 2,
		["default"] = 1,
	}
	self.nightclub.random_environments = {
		["nightclub_01"] = 2,
		["nightclub_02"] = 3,
		["nightclub_03"] = 2,
		["nightclub_04"] = 2,
		["nightclub_05"] = 3,
		["default"] = 1,
	}
	self.mallcrasher.random_environments = {
		["mallcrasher_01"] = 1,
		["mallcrasher_02"] = 1,
		["mallcrasher_03"] = 1,
	}
	self.gallery.random_environments = {
		["framingframe1_01"] = 1,
		["framingframe1_02"] = 2,
		["framingframe1_03"] = 3,
		["framingframe1_04"] = 2,
		["default"] = 1,
	}
	self.framing_frame_1.random_environments = {
		["framingframe1_01"] = 2,
		["framingframe1_02"] = 3,
		["default"] = 1,
	}
	self.framing_frame_2.random_environments = {
		["framingframe2_01"] = 3,
		["framingframe2_02"] = 3,
		["framingframe2_03"] = 2,
		["default"] = 1,
	}
	self.framing_frame_3.random_environments = {
		["framingframe3_01"] = 3,
		["framingframe3_02"] = 2,
		["framingframe3_03"] = 2,
		["framingframe3_04"] = 1,
		["framingframe3_05"] = 1,
		["default"] = 1,
	}
	self.rat.random_environments = {
		["rats1_01"] = 1,
		["rats1_02"] = 1,
		["rats1_03"] = 1,
		["rats1_04"] = 1,
		["rats1_05"] = 1,
		["rats1_06"] = 1,
		["default"] = 1,
		["rats1_dwpj"] = additive_weight_value,
		["rats1_dwpj_2"] = additive_weight_value,
	}
	self.alex_1.random_environments = {
		["rats1_01"] = 3,
		["rats1_02"] = 3,
		["rats1_03"] = 3,
		["rats1_04"] = 2,
		["default"] = 1,
		["rats1_dwpj"] = additive_weight_value,
		["rats1_dwpj_2"] = additive_weight_value,
	}
	self.alex_2.random_environments = {
		["rats2_01"] = 2,
		["rats2_02"] = 2,
		["rats2_03"] = 2,
		["rats2_04"] = 1,
		["default"] = 1,
	}
	self.alex_3.random_environments = {
		["rats3_01"] = 2,
		["rats3_02"] = 2,
	}
	self.ukrainian_job.random_environments = {
		["jewelry_01"] = 2,
		["jewelry_02"] = 2,
		["jewelry_03"] = 2,
		["jewelry_04"] = 2,
		["jewelry_05"] = 2,
		["default"] = 1,
	}
	self.watchdogs_1.random_environments = {
		["watchdogs1_1"] = 3,
		["watchdogs1_2"] = 3,
		["watchdogs1_3"] = 3,
		["watchdogs1_4"] = 2,
		["watchdogs1_5"] = 2,
	}
	self.watchdogs_1_night.random_environments = {
		["watchdogs_night1_1"] = 2,
		["watchdogs_night1_2"] = 2,
		["watchdogs_night1_3"] = 2,
	}
	self.watchdogs_2.random_environments = {
		["watchdogs2_02_night_prebeta"] = 4,
		["watchdogs2_02_night_thunder"] = 2,
		["watchdogs2_02_night_bhdscanner"] = 2,
		["watchdogs2_02_night_matrix"] = 1,
	}
	self.watchdogs_2_day.random_environments = {
		["watchdogs2_01_day"] = 3,
		["watchdogs2_02_day"] = 3,
	}
	self.run.random_environments = {
		["heat_street_1"] = 3,
		["heat_street_1_night"] = 1,
		["heat_street_2"] = 1,
		["heat_street_3"] = 1,
		["heat_street_4"] = 2,
		["heat_street_5"] = 2,
	}
	self.des.random_environments = {
		["des_cg"] = 69,
	}
	self.nmh.random_environments = {
		["no_mercy"] = 69,
	}
	self.dah.random_environments = {
		["diamond_heist"] = 69,
	}
	self.red2.random_environments = {
		["first_world_bank_1"] = 3,
		["first_world_bank_1_night"] = 1,
		["first_world_bank_dwpj_bastard"] = additive_weight_value,
		["first_world_bank_dwpj_matrix"] = additive_weight_value,
	}
	self.man.random_environments = {
		["undercover"] = 1,
		["undercover_2"] = 4,
		["undercover_3_thunder"] = 2,
		["undercover_dwpj_heavenhell"] = additive_weight_value,
	}
	self.mia_1.random_environments = {
		["hotlinemiami_1"] = 3,
		["hotlinemiami_2"] = 2,
		["hotlinemiami_3"] = 2,
		["hotlinemiami_4"] = 2,
		["hotlinemiami_5_dwpj"] = additive_weight_value,
		["default"] = 1,
	}
	self.mia_2.random_environments = {
		["commissar"] = 2,
		["commissar_2"] = 2,
		["commissar_2_alt"] = 1,
		["commissar_3"] = 2,
		["commissar_4"] = 3,
		["commissar_5"] = 4,
	}
	self.born.random_environments = {
		["bikerheist_1_01"] = 3,
		["bikerheist_1_02"] = 2,
		["bikerheist_1_03"] = 3,
		["bikerheist_1_04"] = 2,
		["default"] = 1,
	}
	self.chew.random_environments = {
		["bikerheist_2_01"] = 1,
		["bikerheist_2_02"] = 1,
	}
	self.big.random_environments = {
		["bigbank_01"] = 3,
		["bigbank_02"] = 2,
		["bigbank_03"] = 2,
		["bigbank_04"] = 1,
	}
	self.mad.random_environments = {
		["mad"] = 3,
		["mad_night"] = 2,
		["mad_2"] = 1,
	}
	self.pex.random_environments = {
		["pex_01"] = 3,
		["pex_02"] = 3,
		["pex_03"] = 3,
		["default"] = 1,
	}
	self.mex.random_environments = {
		["crossing_01"] = 2,
		["default"] = 2,
	}
	self.bex.random_environments = {
		["sanmartin_01"] = 3,
		["sanmartin_02"] = 2,
		["default"] = 1,
	}
	self.pal.random_environments = {
		["counterfeit_1"] = 3,
		["counterfeit_2"] = 2,
		["counterfeit_3"] = 1,
		["counterfeit_4"] = 2,
		["counterfeit_5"] = 2,
	}
	self.moon.random_environments = {
		["stealingxmas_1"] = 3,
		["stealingxmas_2"] = 2,
		["default"] = 1,
	}
	self.pines.random_environments = {
		["whitexmas_6"] = 3,
		["whitexmas_5"] = 3,
		["whitexmas_4"] = 3,
		["whitexmas_3"] = 1,
		["whitexmas_2"] = 1,
		["whitexmas_1"] = 2,
		["default"] = 1,
	}
	self.crojob3.random_environments = {
		["croatian_forest_1"] = 2,
		["default"] = 1,
		["croatian_forest_2"] = 1,
		["croatian_forest_3"] = 3,
		["croatian_forest_4"] = 2,
	}
	self.crojob2.random_environments = {
		["croatian_dockyard_1"] = 3,
		["croatian_dockyard_2"] = 2,
		["croatian_dockyard_4"] = 2,
		["default"] = 1,
	}
	self.arm_cro.random_environments = {
		["arm_cro_1"] = 3,
		["arm_cro_2"] = 3,
		["arm_cro_3"] = 2,
		["default"] = 2,
		["arm_cro_1_night"] = 1,
		["arm_cro_2_night"] = 1,
	}
	self.arm_par.random_environments = {
		["arm_par_1"] = 3,
		["arm_par_2"] = 3,
		["arm_par_night"] = 1,
		["default"] = 1,
	}
	self.arm_fac.random_environments = {
		["arm_fac_3"] = 3,
		["arm_fac_2"] = 2,
		["arm_fac_1"] = 2,
		["arm_fac_4"] = 3,
		["default"] = 1,
	}
	self.arm_hcm.random_environments = {
		["arm_hcm_1"] = 2,
		["arm_hcm_2"] = 2,
		["arm_hcm_3"] = 2,
		["default"] = 1,
	}
	self.arm_und.random_environments = {
		["arm_und_1"] = 4,
		["arm_und_2"] = 3,
		["arm_und_3"] = 4,
		["arm_und_4"] = 3,
		["arm_und_5"] = 2,
		["arm_und_6"] = 1,
		["arm_und_7"] = 2,
		["default"] = 1,
	}
	self.arm_for.random_environments = {
		["arm_for_1"] = 2,
		["arm_for_2"] = 2,
		["arm_for_3"] = 3,
		["arm_for_4"] = 3,
		["default"] = 1,
	}
	self.firestarter_1.random_environments = {
		["firestarter1_1"] = 2,
		["firestarter1_2"] = 3,
		["firestarter1_3"] = 2,
		["firestarter1_4"] = 3,
		["firestarter1_5"] = 2,
		["firestarter1_6"] = 3,
		["firestarter1_7"] = 2,
	}
	self.firestarter_2.random_environments = {
		["firestarter2_1"] = 2,
		["firestarter2_2"] = 1,
		["firestarter2_3"] = 2,
		["firestarter2_4"] = 2,
		["firestarter2_5"] = 1,
	}
	self.firestarter_3.random_environments = {
		["firestarter3_1"] = 3,
		["firestarter3_2"] = 2,
		["firestarter3_3"] = 2,
	}
	self.brb.random_environments = {
		["brb_1"] = 3,
		["brb_2"] = 3,
		["brb_3"] = 3,
	}
	self.hox_1.random_environments = {
		["hox_1_1"] = 3,
		["hox_1_2"] = 2,
		["default"] = 1,
	}
	self.hox_2.random_environments = {
		["hox_2_cg"] = 69,
	}
	self.flat.random_environments = {
		["flat_1"] = 4,
		["flat_2"] = 3,
		["flat_3"] = 2,
		["flat_4"] = 3,
		["default"] = 1,
	}
	self.dinner.random_environments = {
		["slaughterhouse_1"] = 4,
		["default"] = 1,
	}
	self.friend.random_environments = {
		["scarface_1"] = 4,
		["scarface_2"] = 2,
		["scarface_3"] = 1,
		["scarface_4"] = 3,
	}
	self.nail.random_environments = {
		["lab_rats_01"] = 3,
		["lab_rats_02"] = 2,
		["lab_rats_03"] = 1,
	}
	self.help.random_environments = {
		["prison_01"] = 4,
		["prison_02"] = 3,
		["prison_03"] = 2,
	}
	self.haunted.random_environments = {
		["horrorhouse_01"] = 4,
		["horrorhouse_02"] = 1,
		["horrorhouse_03"] = 3,
		["horrorhouse_04"] = 2,
		["horrorhouse_05"] = 2,
	}
	self.pbr2.random_environments = {
		["birth_of_sky"] = 1,
		["birth_of_sky_2"] = 1,
	}
	self.roberts.random_environments = {
		["roberts_1"] = 2,
		["roberts_2"] = 2,
		["roberts_3"] = 2,
	}
	self.arena.random_environments = {
		["arena_cg"] = 69,
	}
	self.glace.random_environments = {
		["glace_1"] = 4,
	}
	self.mus.random_environments = {
		["dadiamond_cg"] = 69,
	}
	self.chas.random_environments = {
		["chas_blue"] = 1,
		["chas_cg"] = 2,
		["chas_sunset"] = 3,
	}
	self.sand.random_environments = {
		["sand_rain"] = 1,
	}
	self.chca.random_environments = {
		["chca_1"] = 1,
		["chca_2"] = 1,
		["chca_3"] = 1,
		["chca_4"] = 1,
	}
	self.spa.random_environments = {
		["spa_01"] = 2,
		["spa_01_alt"] = 1,
		["spa_02"] = 2,
		["spa_02_alt"] = 1,
		["spa_dwpj"] = additive_weight_value,
	}
	self.fish.random_environments = {
		["fish_4"] = 3,
		["fish_2"] = 3,
		["fish_3"] = 2,
		["fish_1"] = 2,
		["default"] = 1,
	}
	self.election_day_1.random_environments = {
		["election_day_1_blue"] = 1,
		["election_day_1_blue_cloudy"] = 2,
		["election_day_1_sunset"] = 2,
		["election_day_1_sunset_alt"] = 1,
		["election_day_1_sunset_alt_2"] = 1,
	}
	self.election_day_2.random_environments = {
		["election_day_2_1"] = 1,
	}
	self.election_day_3.random_environments = {
		["breakingballot_01"] = 2,
		["breakingballot_02"] = 1,
		["breakingballot_03"] = 1,
	}
	self.election_day_3_skip1.random_environments = self.election_day_3.random_environments
	self.election_day_3_skip2.random_environments = self.election_day_3.random_environments
	self.jolly.random_environments = {
		["aftershock_01"] = 2,
		["aftershock_02"] = 1,
		["aftershock_03"] = 2,
	}
	self.peta.random_environments = {
		["peta_01"] = 2,
	}
	self.kosugi.random_environments = {
		["shadowraid_01"] = 3,
		["shadowraid_02"] = 2,
		["shadowraid_03"] = 1,
		["shadowraid_04"] = 3,
		["shadowraid_05"] = 2,
	}
	self.welcome_to_the_jungle_1_night.random_environments = {
		["big_oil_1_1"] = 3,
		["big_oil_1_6"] = 2,
		["big_oil_1_7"] = 1,
		["big_oil_1_8"] = 2,
	}
	self.welcome_to_the_jungle_2.random_environments = {
		["big_oil_2_cg"] = 1,
		["big_oil_2_plus"] = 4,
		["big_oil_2_sunset"] = 3,
		["big_oil_2_night"] = 2,
		["big_oil_2_cold_evening"] = 1,
	}
	self.shoutout_raid.random_environments = {
		["meltdown_01"] = 3,
		["meltdown_02"] = 2,
		["meltdown_03"] = 1,
	}
	self.rvd1.random_environments = {
		["reservoir_1_1"] = 1,
		["reservoir_1_2"] = 2,
		["reservoir_1_3"] = 1,
	}
	self.rvd2.random_environments = {
		["reservoir_2_1"] = 1,
		["reservoir_2_2"] = 2,
	}
	self.pbr.random_environments = {
		["pbr_cg"] = 1,
	}
	self.wwh.random_environments = {
		["wwh_cg"] = 1,
		["wwh_alt"] = 3,
		["wwh_sun"] = 2,
		["wwh_evening"] = 1,
	}
	self.escape_park.random_environments = {
		["escape_park_1"] = 3,
		["escape_park_2"] = 1,
		["escape_park_3"] = 1,
		["escape_park_4"] = 2,
	}
	self.escape_park_day.random_environments = {
		["escape_park_day_1"] = 2,
		["escape_park_day_2"] = 1,
		["escape_park_day_3"] = 1,
		["escape_park_day_4"] = 3,
	}
	self.escape_overpass.random_environments = {
		["escape_overpass_day"] = 2,
		["escape_overpass_day_2"] = 2,
	}
	self.escape_overpass_night.random_environments = {
		["escape_overpass_1"] = 4,
		["escape_overpass_2"] = 3,
	}
	self.escape_cafe_day.random_environments = {
		["escape_cafe_day_1"] = 1,
		["escape_cafe_day_2"] = 1,
	}
	self.escape_garage.random_environments = {
		["escape_garage_01"] = 1,
		["escape_garage_02"] = 1,
	}
	self.escape_street.random_environments = {
		["escape_street_1"] = 1,
		["escape_street_2"] = 1,
	}
	self.family.random_environments = {
		["family_1"] = 1,
		["family_2"] = 1,
	}
	self.safehouse.random_environments = {
		["safehouse_old_01"] = 1,
		["safehouse_old_02"] = 1,
		["safehouse_old_03"] = 1,
	}
	self.chill.random_environments = {
		["safehouse_new_01"] = 1,
		["safehouse_new_02"] = 1,
		["safehouse_new_03"] = 1,
	}
	self.chill_combat.random_environments = self.chill.random_environments
	self.dark.random_environments = {
		["dark_03"] = 2,
		["dark_02"] = 1,
		["dark_01"] = 2,
	}
	self.sah.random_environments = {
		["sah_cg"] = 69,
	}
	self.bph.random_environments = {
		["bph_01"] = 3,
		["bph_dwpj"] = additive_weight_value,
	}
	self.auc.random_environments = {
		["auc_01"] = 2,
		["auc_02"] = 3,
		["auc_03"] = 2,
		["auc_04"] = 2,
		["auc_05"] = 1,
	}
	self.vit.random_environments = {
		["vit_cg"] = 1,
		["vit_dawn"] = 2,
	}
	self.pent.random_environments = {
		["pent_1"] = 3,
		["pent_2"] = 1,
		["pent_3"] = 2,
	}

	-- Turn festive Hoxton Breakout, Breakin' Feds and Buluc's Mansion into separate levels
	self.hox_1_xmn = deep_clone(self.hox_1)
	self.hox_1_xmn.world_name = "narratives/dentist/hox/stage_1_xmn"
	self.hox_1_xmn.load_screen = "guis/dlcs/xmn/textures/loading/job_hox_1_xmn_df"
	self.hox_1_xmn.random_environments = {
		["hox_1_xmn_1"] = 2,
		["hox_1_xmn_2"] = 3,
		["hox_1_xmn_3"] = 1,
	}
	self.hox_1_xmn.is_christmas_heist = true
	table.insert(self._level_index, "hox_1_xmn")

	self.hox_2_xmn = deep_clone(self.hox_2)
	self.hox_2_xmn.world_name = "narratives/dentist/hox/stage_2_xmn"
	self.hox_2_xmn.load_screen = "guis/dlcs/xmn/textures/loading/job_hox_2_xmn_df"
	self.hox_2_xmn.random_environments = {
		["hox_2_xmn_1"] = 1,
		["hox_2_xmn_2"] = 2,
	}
	self.hox_2_xmn.is_christmas_heist = true
	table.insert(self._level_index, "hox_2_xmn")

	self.tag_xmn = deep_clone(self.tag)
	self.tag_xmn.world_name = "narratives/locke/tag_xmn"
	self.tag_xmn.load_screen = "guis/dlcs/xmn/textures/loading/job_tag_xmn_df"
	self.tag_xmn.is_christmas_heist = true
	self.tag_xmn.random_environments = nil
	table.insert(self._level_index, "tag_xmn")

	self.fex_xmn = deep_clone(self.fex)
	self.fex_xmn.world_name = "narratives/vlad/fex_xmas"
	self.fex_xmn.load_screen = "guis/dlcs/fex/textures/loading/job_fex_01_df"
	self.fex_xmn.is_christmas_heist = true
	self.fex_xmn.random_environments = {
		["fex_1_xmn"] = 1,
		["fex_2_xmn"] = 1,
	}
	table.insert(self._level_index, "fex_xmn")

	for _, level_data in pairs(self) do
		if level_data.world_name then
			level_data.player_style = nil

			if not level_data.env_params then
				level_data.env_params = {}
			end
		end
	end

	if not no_outfits then
		if expanded_outfits or vanilla_outfits then -- Vanilla setting, the same as Vanilla, also on for the Expanded setting
			self.glace.player_style = "raincoat"
			self.dah.player_style = "sneak_suit"
			self.wwh.player_style = "winter_suit"
			self.sah.player_style = "tux"
			self.bph.player_style = "sneak_suit"
			self.vit.player_style = "murky_suit"
			self.pal.player_style = "poolrepair"
			self.dinner.player_style = "slaughterhouse"
		end

		if expanded_outfits then -- Expanded setting, fitting default outfits for more heists
			-- Tactical BDU
			self.firestarter_1.player_style = "sneak_suit"
			self.firestarter_2.player_style = "sneak_suit"
			self.framing_frame_1.player_style = "sneak_suit"
			self.framing_frame_2.player_style = "sneak_suit"
			self.framing_frame_3.player_style = "sneak_suit"
			self.election_day_1.player_style = "sneak_suit"
			self.election_day_2.player_style = "sneak_suit"
			self.gallery.player_style = "sneak_suit"
			self.kosugi.player_style = "sneak_suit"
			self.tag.player_style = "sneak_suit"
			self.tag_xmn.player_style = "sneak_suit"
			self.dark.player_style = "sneak_suit"
			self.mus.player_style = "sneak_suit"
			self.hox_3.player_style = "sneak_suit"
			self.bph.player_style = "sneak_suit"
			self.pex.player_style = "sneak_suit"
			self.sand.player_style = "sneak_suit"
			self.corp.player_style = "sneak_suit"
			self.skm_mus.player_style = "sneak_suit"

			-- Winter Camo Parka
			self.mad.player_style = "winter_suit"

			-- Tuxedo
			self.kenaz.player_style = "tux"
			self.fish.player_style = "tux"
			self.sah.player_style = "tux"
			self.chca.player_style = "tux"
			self.fex.player_style = "tux"
			self.fex_xmn.player_style = "tux"
			self.skm_cas.player_style = "tux"

			-- Murkywater Uniform
			self.pbr2.player_style = "murky_suit"
			self.vit.player_style = "murky_suit"

			-- Legacy Tactical
			self.arm_for.player_style = "slaughterhouse"
			self.alex_1.player_style = "slaughterhouse"
			self.alex_2.player_style = "slaughterhouse"
			self.alex_3.player_style = "slaughterhouse"
			self.rat.player_style = "slaughterhouse"
			self.welcome_to_the_jungle_1.player_style = "slaughterhouse"
			self.welcome_to_the_jungle_1_night.player_style = "slaughterhouse"
			self.welcome_to_the_jungle_2.player_style = "slaughterhouse"
			self.watchdogs_1.player_style = "slaughterhouse"
			self.watchdogs_1_night.player_style = "slaughterhouse"
			self.watchdogs_2.player_style = "slaughterhouse"
			self.watchdogs_2_day.player_style = "slaughterhouse"
			self.mia_1.player_style = "slaughterhouse"
			self.mia_2.player_style = "slaughterhouse"
			self.crojob2.player_style = "slaughterhouse"
			self.crojob3.player_style = "slaughterhouse"
			self.crojob3_night.player_style = "slaughterhouse"
			self.shoutout_raid.player_style = "slaughterhouse"
			self.man.player_style = "slaughterhouse"
			self.spa.player_style = "slaughterhouse"
			self.pbr.player_style = "slaughterhouse"
			self.des.player_style = "slaughterhouse"
			self.mex.player_style = "slaughterhouse"
			self.mex_cooking.player_style = "slaughterhouse"
			self.ranc.player_style = "slaughterhouse"
			self.trai.player_style = "slaughterhouse"
			self.deep.player_style = "slaughterhouse"
			self.skm_watchdogs_stage2.player_style = "slaughterhouse"
		end
	end
end)
