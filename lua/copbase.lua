Month = os.date("%m")
Day = os.date("%d")

local mat_vars = Eclipse:require("unit_material_vars")
local mat_var_paths = table.list_to_set(mat_vars)
local weighted_selector = Eclipse.utils.weighted_selector
local disable_christmas = Eclipse.settings.disable_christmas

-- Handle material swaps
for path in pairs(mat_var_paths) do
	local normal_id = Idstring(path)
	local contour_id = Idstring(path .. "_contour")

	CopBase._material_translation_map[tostring(normal_id:key())] = contour_id
	CopBase._material_translation_map[tostring(contour_id:key())] = normal_id
end

Hooks:PostHook(CopBase, "init", "eclipse_init", function(self)
	-- Dynamically load throwable if we have one
	local throwable = self._char_tweak.throwable
	if not throwable then
		return
	end

	local tweak_entry = tweak_data.blackmarket.projectiles[throwable]
	local unit_name = Idstring(Network:is_client() and tweak_entry.local_unit or tweak_entry.unit)
	local sprint_unit_name = tweak_entry.sprint_unit and Idstring(tweak_entry.sprint_unit)

	if not PackageManager:has(IDS_UNIT, unit_name) then
		Eclipse:log_console("Loading projectile unit", throwable)
		managers.dyn_resource:load(IDS_UNIT, unit_name, managers.dyn_resource.DYN_RESOURCES_PACKAGE)
	end

	if sprint_unit_name and not PackageManager:has(IDS_UNIT, sprint_unit_name) then
		Eclipse:log_console("Loading projectile sprint unit", throwable)
		managers.dyn_resource:load(IDS_UNIT, sprint_unit_name, managers.dyn_resource.DYN_RESOURCES_PACKAGE)
	end
end)

function CopBase:save(save_data)
	local my_save_data = {}

	if self._unit:interaction() then
		---Skip the vanilla checks, do our own
		---Can cause compatibility issues if someone checks for
		---trades using this method, but unlikely
		if self._unit:interaction().tweak_data == "hostage_trade" then
			my_save_data._is_hostage_trade = true
		elseif self._unit:interaction().tweak_data == "hostage_trade_resources" or self._unit:interaction().tweak_data == "hostage_trade_resources_delay" then
			my_save_data._is_resource_trade = true
		end
	elseif self._unit:interaction() and self._unit:interaction().tweak_data == "hostage_convert" then
		my_save_data.is_hostage_convert = true
	end

	local buffs = {}

	for name, buff_list in pairs(self._buffs) do
		buffs[name] = {
			_total = buff_list._total,
		}
	end

	if next(buffs) then
		my_save_data.buffs = buffs
	end

	if self._tweak_table ~= self._original_tweak_table then
		my_save_data.tweak_name_swap = self._tweak_table
	end

	if self._stats_name ~= self._original_stats_name then
		my_save_data.stats_name_swap = self._stats_name
	end

	if next(my_save_data) then
		save_data.base = my_save_data
	end
end

Hooks:PostHook(CopBase, "load", "eclipse_copbase_load", function(self, load_data)
	local my_load_data = load_data.base
	if not my_load_data then
		return
	end
	if my_load_data._is_hostage_trade then
		CopLogicTrade.hostage_trade(self._unit, true, false, false, true)
	elseif my_load_data._is_resource_trade then
		CopLogicTrade.hostage_trade(self._unit, true, false, false, false)
	end
end)

local unit_sequence_mapping_clean = Eclipse:require("unit_sequences")
local unit_sequence_mapping = {}

-- Handle unit sequences for gear and such
for name, sequence in pairs(unit_sequence_mapping_clean) do
	local normal_id = Idstring(name):key()
	local husk_id = Idstring(name .. "_husk"):key()

	unit_sequence_mapping[normal_id] = sequence
	unit_sequence_mapping[husk_id] = sequence
end

CopBase.unit_sequence_mapping = deep_clone(unit_sequence_mapping)
CopBase.unit_weapon_mapping = Eclipse:require("unit_weapons")

function CopBase:_run_unit_sequences()
	local name = self._unit:name():key()

	local unit_sequence = self.unit_sequence_mapping[name]

	-- Run the initial sequence to enable pouches, helmets etc.
	if unit_sequence then
		self._block_seq_manager_material_load = true

		local sequence_name = unit_sequence and unit_sequence.name
		local sequence_head = unit_sequence and unit_sequence.head

		if self._unit:damage() then
			if self._unit:damage():has_sequence(sequence_name) then
				self._unit:damage():run_sequence_simple(sequence_name)
			end
		end

		local light_sequence = "enable_light"

		-- Enable a flashlight if the level has flashlights enabled
		if managers.game_play_central and managers.game_play_central:flashlights_on() then
			if self._unit:damage():has_sequence(light_sequence) then
				self._unit:damage():run_sequence_simple(light_sequence)
			end
		end

		local spawn_manager_ext = self._unit:spawn_manager()

		local damage_ext = self._unit:character_damage()
		local head = damage_ext._head

		local head_material = sequence_head and sequence_head.material
		local head_sequences = sequence_head and sequence_head.run_sequence

		-- If the unit had a head defined in its .unit file, spawn and parent it
		if spawn_manager_ext then
			if head then
				managers.dyn_resource:load(IDS_UNIT, Idstring(head), managers.dyn_resource.DYN_RESOURCES_PACKAGE, nil)

				spawn_manager_ext:spawn_and_link_unit("_char_joint_names", "cop_head", head)

				self._head_unit = spawn_manager_ext:get_unit("cop_head")
			end
		end
		-- If the head's sequence manager supports the parent unit, run its initial sequence
		if alive(self._head_unit) then
			self._head_unit:set_enabled(self._unit:enabled())

			if self._head_unit:damage() then
				if head_material then
					if type(head_material) == "table" then
						head_material = table.random(head_material)
					end

					local head_material_name = "head_material_var" .. head_material

					if self._head_unit:damage():has_sequence(head_material_name) then
						self._head_unit:damage():run_sequence_simple(head_material_name)
					end
				end

				if Day == "01" and Month == "04" or managers.mutators:modify_value("CopBase:Jerome", false) then -- Don't look :jerome:
					if self._head_unit:damage():has_sequence("set_jerome_mode") then
						self._head_unit:damage():run_sequence_simple("set_jerome_mode")
					end
				end

				for _, sequence in pairs(head_sequences) do
					if self._head_unit:damage():has_sequence(sequence) then
						self._head_unit:damage():run_sequence_simple(sequence)
					end
				end
			end
		end
	end
end

CopBase.cloaker_light_RGB = {
	[Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_spooc_asval_smg/ene_akan_fbi_spooc_asval_smg"):key()] = { 200, 1, 1 },
	[Idstring("units/pd2_dlc_mad/characters/ene_akan_fbi_spooc_asval_smg/ene_akan_fbi_spooc_asval_smg_husk"):key()] = { 200, 1, 1 },
	[Idstring("units/pd2_dlc_hvh/characters/ene_spook_hvh_1/ene_spook_hvh_1"):key()] = { 355, 1, 1 },
	[Idstring("units/pd2_dlc_hvh/characters/ene_spook_hvh_1/ene_spook_hvh_1_husk"):key()] = { 355, 1, 1 },
}

function CopBase:_set_cloaker_light_color()
	local lights = self._unit:get_objects_by_type(Idstring("light"))
	local new_RGB = self.cloaker_light_RGB[self._unit:name():key()]
	if new_RGB then
		for k, v in pairs(lights) do
			v:set_color(Color(hsv_to_rgb(unpack(new_RGB))))
		end
	end
end

-- Check for weapon changes and run unit sequences
Hooks:PreHook(CopBase, "post_init", "eclipse_post_init", function(self)
	self:_run_unit_sequences()

	-- Always glow cloakers (like in PDTH)
	self:set_cloaker_goggles_on(true)

	self:_set_cloaker_light_color()

	if Network:is_client() then
		return
	end

	local unit_weapon = self.unit_weapon_mapping[self._unit:name():key()]
	local mapping_type = type(unit_weapon)

	if mapping_type == "table" then
		local selector = weighted_selector(unit_weapon)
		self._default_weapon_id = selector:select() or self._default_weapon_id
	elseif mapping_type == "string" then
		self._default_weapon_id = unit_weapon
	end
end)

for k, v in pairs(tweak_data.blackmarket.melee_weapons) do
	tweak_data.weapon.npc_melee[k] = {
		unit_name = v.third_unit and Idstring(v.third_unit),
		sound_miss = v.sounds and v.sounds.hit_air,
		sound_hit = v.sounds and v.sounds.hit_body,
		damage = tweak_data.weapon.npc_melee.knife_1.damage,
		animation_param = v.anim_global_param,
		player_blood_effect = true,
		tase_data = v.tase_data and {
			tase_strength = "light",
			electrocution_time_mul = 0.5,
		} or nil,
	}
end

-- Properly load and unload player melee weapons for use by NPCs
function CopBase:melee_weapon()
	if not self._melee_weapon then
		self._melee_weapon = self._char_tweak.melee_weapon or "weapon"
		self._melee_weapon_data = tweak_data.weapon.npc_melee[self._melee_weapon]
		if self._melee_weapon_data and self._melee_weapon_data.unit_name and DB:has(IDS_UNIT, self._melee_weapon_data.unit_name) then
			managers.dyn_resource:load(IDS_UNIT, self._melee_weapon_data.unit_name, managers.dyn_resource.DYN_RESOURCES_PACKAGE)
		else
			self._melee_weapon_data = nil
		end
	end
	return self._melee_weapon
end

Hooks:PostHook(CopBase, "pre_destroy", "melee_unload", function(self)
	if self._melee_weapon_data then
		managers.dyn_resource:unload(IDS_UNIT, self._melee_weapon_data.unit_name, managers.dyn_resource.DYN_RESOURCES_PACKAGE)
	end
end)

-- Add an option to disable enemy Santa hats and jingle bells
local _chk_spawn_gear_original = CopBase._chk_spawn_gear
function CopBase:_chk_spawn_gear()
	if disable_christmas then
		return
	end

	return _chk_spawn_gear_original(self)
end

function CopBase:set_cloaker_goggles_on(state)
	if not self:has_tag("spooc") then
		return
	end

	local sequence = state and "turn_on_spook_lights" or "kill_spook_lights"
	local damage_ext = self._unit:damage()
	if damage_ext and damage_ext:has_sequence(sequence) then
		damage_ext:run_sequence_simple(sequence)
	end

	if Network:is_server() then
		self._unit:network():send("sync_set_cloaker_goggles_on", state or false)
		-- managers.network:session():send_to_peers_synched("sync_set_cloaker_goggles_on", self._unit, state)
	end
end

-- No idea if play() needs source_name or sync arguments here
function CopBase:set_cloaker_noise_on(state)
	if not self:has_tag("spooc") then
		return
	end

	local char_tweak = self._char_tweak
	if not char_tweak or not char_tweak.spawn_sound_event or not char_tweak.die_sound_event then
		return
	end

	local sound_ext = self._unit:sound()
	if not sound_ext then
		return
	end

	local sound_event = state and char_tweak.spawn_sound_event or char_tweak.die_sound_event
	sound_ext:play(sound_event)
end

ContourSwapBase = class()
ContourSwapBase.swap_material_config = CopBase.swap_material_config
ContourSwapBase.on_material_applied = CopBase.on_material_applied
ContourSwapBase.is_in_original_material = CopBase.is_in_original_material
ContourSwapBase.set_material_state = CopBase.set_material_state
ContourSwapBase._material_translation_map = {}

function ContourSwapBase:init(unit)
	UnitBase.init(self, unit, false)

	self._unit = unit
	self._is_in_original_material = true
end

for path in pairs(mat_var_paths) do
	local normal_id = Idstring(path)
	local contour_id = Idstring(path .. "_contour")

	ContourSwapBase._material_translation_map[tostring(normal_id:key())] = contour_id
	ContourSwapBase._material_translation_map[tostring(contour_id:key())] = normal_id
end
