Hooks:PostHook(EquipmentsTweakData, "init", "eclipse_init", function(self)
	self.first_aid_kit.quantity = { 8 }
	self.trip_mine.quantity = { 6, 4 }
	self.specials.cable_tie.quantity = 4
	self.ecm_jammer.quantity = { 2 }
	self.ecm_jammer.deploy_time = 1

	self.grenade_case = {
		deploy_time = 2,
		use_function_name = "use_grenade_case",
		dummy_unit = "units/payday2/equipment/gen_equipment_grenade_case/gen_equipment_grenade_case_dummy_unit",
		text_id = "menu_equipment_grenade_case",
		icon = "equipment_grenade_case",
		description_id = "des_grenade_case",
		visual_object = "g_toolbag",
		quantity = {
			1,
		},
	}
	self.max_amount.grenade_crate = 2
	self.max_amount.grenade_case = 2
	self.class_name_to_deployable_id.GrenadeCrateBase = "grenade_case"

	self.armor_kit.action_timer = 5
	self.armor_kit.deploy_time = 5
	self.armor_kit.sound_done = "bar_armor_finished"
	self.armor_kit.sound_interupt = "bar_armor_cancel"
	self.armor_kit.sound_start = "Play_suit_up_mono_01"

	self.max_amount.ecm_jammer = 4
end)
