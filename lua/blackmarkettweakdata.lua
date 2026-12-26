function BlackMarketTweakData:_init_deployables(tweak_data)
	self.deployables = {
		doctor_bag = {},
	}
	self.deployables.doctor_bag.name_id = "bm_equipment_doctor_bag"
	self.deployables.ammo_bag = {
		name_id = "bm_equipment_ammo_bag",
	}
	self.deployables.ecm_jammer = {
		name_id = "bm_equipment_ecm_jammer",
	}
	self.deployables.sentry_gun = {
		name_id = "bm_equipment_sentry_gun",
	}
	-- Remove silent sentry guns
	-- self.deployables.sentry_gun_silent = {
	-- 	name_id = "bm_equipment_sentry_gun_silent"
	-- }
	self.deployables.trip_mine = {
		name_id = "bm_equipment_trip_mine",
	}
	self.deployables.armor_kit = {
		name_id = "bm_equipment_armor_kit",
	}
	self.deployables.first_aid_kit = {
		name_id = "bm_equipment_first_aid_kit",
	}
	self.deployables.bodybags_bag = {
		name_id = "bm_equipment_bodybags_bag",
	}
	-- Remove ordnance bag in favor of the grenade case deployable
	-- self.deployables.grenade_crate = {
	-- 	name_id = "bm_equipment_grenade_crate",
	-- 	dlc = "mxm",
	-- 	texture_bundle_folder = "mxm",
	-- }

	-- The grenade case as a deployable
	self.deployables.grenade_case = {
		name_id = "bm_equipment_grenade_case",
	}

	self:_add_desc_from_name_macro(self.deployables)
end

-- Fix some items being shown as 'unavailable' because they have no unlock assigned
function BlackMarketTweakData:_init_weapon_mods(tweak_data)
	if self.weapon_skins then
		tweak_data.weapon.factory:create_bonuses(tweak_data, self.weapon_skins)
	end

	self.weapon_charms = tweak_data.weapon.factory:create_charms(tweak_data)
	self.weapon_mods = {}

	local steelsight_parts = {}

	for id, data in pairs(tweak_data.weapon.factory.parts) do
		if is_nextgen_console then
			data.is_a_unlockable = nil
		end

		self.weapon_mods[id] = {
			max_in_inventory = data.is_a_unlockable and 1 or 2,
			pc = data.pc,
			pcs = data.pcs,
			dlc = data.dlc,
			dlcs = data.dlcs,
			unlock_dlc = data.unlock_dlc,
			name_id = data.name_id,
			desc_id = data.desc_id,
			infamous = data.infamous,
			value = data.stats and data.stats.value or 1,
			weight = data.weight,
			texture_bundle_folder = data.texture_bundle_folder,
			is_a_unlockable = nil,
			unatainable = data.unatainable,
			inaccessible = data.inaccessible,
			sort_number = data.sort_number,
		}

		if data.steelsight_parent then
			steelsight_parts[id] = data.steelsight_parent
		end
	end

	self:_add_desc_from_name_macro(self.weapon_mods)

	for id, data in pairs(self.weapon_skins) do
		for part_id, parent_id in pairs(steelsight_parts) do
			if data.parts and data.parts[parent_id] then
				data.parts[part_id] = data.parts[parent_id]
			end
		end

		if data.types and data.types.sight and not data.types.sight_swap then
			data.types.sight_swap = data.types.sight
		end
	end

	local template_color_skin = self.weapon_color_templates.color_skin

	if template_color_skin and template_color_skin.types.sight and not template_color_skin.types.sight_swap then
		template_color_skin.types.sight_swap = template_color_skin.types.sight
	end

	for weapon_id, data in pairs(template_color_skin.weapons) do
		for part_id, parent_id in pairs(steelsight_parts) do
			if data.parts and data.parts[parent_id] then
				data.parts[part_id] = data.parts[parent_id]
			end
		end

		if data.types and data.types.sight and not data.types.sight_swap then
			data.types.sight_swap = data.types.sight
		end
	end
end
