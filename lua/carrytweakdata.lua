Hooks:PostHook(CarryTweakData, "init", "eclipse_init", function(self)
	-- Heavy bags no longer reduce jump height
	for _, bag_type in pairs(self.types) do
		bag_type.move_speed_modifier = math.min(bag_type.move_speed_modifier + 0.15, 1)
		bag_type.jump_modifier = math.min(bag_type.jump_modifier + 0.25, 1)
	end

	-- Bag value fixes
	self.diamonds_dah.bag_value = "diamonds_dah"
	self.goat.bag_value = "goat"
	self.yayo.bag_value = "coke_pure"
	self.chas_artifact.bag_value = "chas_artifact"
	self.chas_teaset.bag_value = "chas_teaset"
	self.trai_printing_plates.bag_value = "trai_printing_plates"
	self.black_tablet.bag_value = "black_tablet"

	-- Change the weight of specific loot types
	self.ranc_weapon.type = "medium"

	-- Bag visual tweaks
	self.circuit.unit = "units/payday2/pickups/gen_pku_toolbag_large/gen_pku_toolbag_large"
	self.circuit.visual_unit_name = "units/payday2/characters/npc_acc_tools_bag_large_1/npc_acc_tools_bag_large_1"
	self.samurai_suit.unit = "units/payday2/pickups/gen_pku_cage_bag/gen_pku_cage_bag"
	self.samurai_suit.visual_unit_name = "units/payday2/characters/npc_acc_cage_bag_1/npc_acc_cage_bag_1"
	self.prototype.unit = "units/payday2/pickups/gen_pku_toolbag/gen_pku_toolbag"
	self.prototype.visual_unit_name = "units/payday2/characters/npc_acc_tools_bag_1/npc_acc_tools_bag_1"
	self.master_server.unit = "units/payday2/pickups/gen_pku_toolbag/gen_pku_toolbag"
	self.master_server.visual_unit_name = "units/payday2/characters/npc_acc_tools_bag_1/npc_acc_tools_bag_1"
	self.lost_artifact.unit = "units/payday2/pickups/gen_pku_cage_bag/gen_pku_cage_bag"
	self.lost_artifact.visual_unit_name = "units/payday2/characters/npc_acc_cage_bag_1/npc_acc_cage_bag_1"
	self.cro_loot1.unit = "units/pd2_dlc1/pickups/gen_pku_explosivesbag/gen_pku_explosivesbag"
	self.cro_loot1.visual_unit_name = "units/payday2/characters/npc_acc_explosives_bag_1/npc_acc_explosives_bag_1"
	self.cro_loot2.unit = "units/pd2_dlc1/pickups/gen_pku_explosivesbag/gen_pku_explosivesbag"
	self.cro_loot2.visual_unit_name = "units/payday2/characters/npc_acc_explosives_bag_1/npc_acc_explosives_bag_1"
	self.mad_master_server_value_1.unit = "units/payday2/pickups/gen_pku_cage_bag/gen_pku_cage_bag"
	self.mad_master_server_value_1.visual_unit_name = "units/payday2/characters/npc_acc_cage_bag_1/npc_acc_cage_bag_1"
	self.mad_master_server_value_2.unit = "units/payday2/pickups/gen_pku_cage_bag/gen_pku_cage_bag"
	self.mad_master_server_value_2.visual_unit_name = "units/payday2/characters/npc_acc_cage_bag_1/npc_acc_cage_bag_1"
	self.mad_master_server_value_3.unit = "units/payday2/pickups/gen_pku_toolbag_large/gen_pku_toolbag_large"
	self.mad_master_server_value_3.visual_unit_name = "units/payday2/characters/npc_acc_tools_bag_large_1/npc_acc_tools_bag_large_1"
	self.mad_master_server_value_4.unit = "units/payday2/pickups/gen_pku_toolbag_large/gen_pku_toolbag_large"
	self.mad_master_server_value_4.visual_unit_name = "units/payday2/characters/npc_acc_tools_bag_large_1/npc_acc_tools_bag_large_1"
	self.bike_part_light.unit = "units/payday2/pickups/gen_pku_toolbag/gen_pku_toolbag"
	self.bike_part_light.visual_unit_name = "units/payday2/characters/npc_acc_tools_bag_1/npc_acc_tools_bag_1"
	self.bike_part_heavy.unit = "units/payday2/pickups/gen_pku_toolbag_large/gen_pku_toolbag_large"
	self.bike_part_heavy.visual_unit_name = "units/payday2/characters/npc_acc_tools_bag_large_1/npc_acc_tools_bag_large_1"
end)
