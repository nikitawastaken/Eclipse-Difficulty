local level_id = Eclipse.utils.clean_level_id()
local mvec3_distances_by_axis = Eclipse.utils.mvec3_distances_by_axis
local get_random_table_value_float = Eclipse.utils.get_random_table_value_float

GroupAIStateBase.MEGAPHONE_EVENTS = {
	"mga_deploy_snipers",
	"mga_killed_civ_1st",
	"mga_killed_civ_2nd",
	"mga_hostage_assault_delay",
	"mga_generic_a",
	"mga_generic_b",
	"mga_generic_c",
	"mga_robbers_clever",
	"mga_leave",
}
table.list_append(GroupAIStateBase.EVENT_SYNC, GroupAIStateBase.MEGAPHONE_EVENTS)

function GroupAIStateBase:_get_scripted_tier()
	local scripted_tiers = self._tweak_data and self._tweak_data.scripted_tiers
	if not scripted_tiers then
		return "CS"
	end

	local diff = self._difficulty_value or 0
	local curve_point = tweak_data.group_ai.difficulty_curve_points[1] or 0.5
	local index = diff >= 1 and 3 or diff >= curve_point and 2 or 1
	local tier = scripted_tiers[index]

	return tier or "CS"
end

-- add diff when killing civilians, and track accumulated penalty through mission script diff changes
-- scale scripted spawn tier with current diff value
function GroupAIStateBase:update_scripted_spawn_tiers()
	local tier = self:_get_scripted_tier()
	if not tier or self._last_scripted_tier == tier then
		return
	end

	for _, script in pairs(managers.mission._scripts) do
		for _, element in pairs(script._elements) do
			self._last_scripted_tier = tier

			if getmetatable(element) == ElementSpawnEnemyDummy then
				local mapped_unit = element:get_replacement_enemy_name(tier)

				if mapped_unit then
					element:replace_enemy_name(mapped_unit)
				end
			end
		end
	end
end

Hooks:PostHook(GroupAIStateBase, "_calculate_difficulty_ratio", "eclipse__calculate_difficulty_ratio", GroupAIStateBase.update_scripted_spawn_tiers)

-- Scale gained drama with player count
function GroupAIStateBase:criminal_hurt_drama(unit, attacker, dmg_percent)
	self._drama_data.drama_gain_team_ai_mul = tweak_data.drama.drama_gain_team_ai_mul
	self._drama_data.drama_gain_balance_mul = tweak_data.drama.drama_gain_balance_mul

	local drama_data = self._drama_data
	local drama_team_ai_mul = self:is_unit_team_AI(unit) and drama_data.drama_gain_team_ai_mul or 1
	local drama_gain_balance_mul = self:_get_balancing_multiplier(drama_data.drama_gain_balance_mul, tweak_data.group_ai.team_ai_balance_mul_weights.drama)
	local drama_amount = drama_data.actions.criminal_hurt * dmg_percent * drama_team_ai_mul * drama_gain_balance_mul

	if alive(attacker) then
		local dis_lerp = math.min(1, mvector3.distance(attacker:movement():m_pos(), unit:movement():m_pos()) / drama_data.max_dis)
		dis_lerp = math.lerp(1, drama_data.dis_mul, dis_lerp)
		drama_amount = drama_amount * dis_lerp
	end

	self:_add_drama(drama_amount)
end

-- Code from Dr. Newbie
local _old_update_point_of_no_return = GroupAIStateBase._update_point_of_no_return
function GroupAIStateBase:_update_point_of_no_return(t, dt)
	local get_mission_script_element = function(id)
		for _, script in pairs(managers.mission:scripts()) do
			if script:element(id) then
				return script:element(id)
			end
		end
	end

	if self._point_of_no_return_id == -1 or not get_mission_script_element(self._point_of_no_return_id) then
		self._point_of_no_return_timer = self._point_of_no_return_timer - dt
		if self._point_of_no_return_timer <= 0 then
			if Network:is_server() then
				managers.groupai:set_state("ponr")
				managers.network:session():send_to_peers("sync_assault_ponr")
				self:set_difficulty(1)
			end
			self:remove_point_of_no_return_timer(-1)
		else
			managers.hud:feed_point_of_no_return_timer(self._point_of_no_return_timer)
		end
	else
		_old_update_point_of_no_return(self, t, dt)
	end
end
-- End code from Dr. Newbie

function GroupAIStateBase:chk_allow_drop_in()
	if not self._allow_dropin then
		return false
	end

	return true
end

-- Set up needed variables
Hooks:PostHook(GroupAIStateBase, "init", "eclipse_init", function(self)
	self._stealth_strikes = 0
	-- Used to count answered pagers to trigger appropriate pager operator voice lines.
	self._nr_pager_answers = 0
	-- Used to register strikes in stealth.
	self._stealth_civilian_kills = 0

	self._next_police_upd_task = 0
	self._next_group_spawn_t = {}

	self._marking_sentries = {}

	-- Trigger conditions and cooldowns for megaphone cop voice lines.
	self._mga_civilian_kills = 0
	self._mga_said_hostage_kill_t = self._mga_said_hostage_kill_t or self._t
	self._mga_said_deploy_snipers_t = self._mga_said_deploy_snipers_t or self._t

	self._silent_alarm_delay = self._silent_alarm_delay or 0

	self._difficulty_value = 0
	self._difficulty_scaling = deep_clone(tweak_data.group_ai.difficulty_scaling)
	self._difficulty_addends = {}
	self._paused_difficulty_addends = {}
	self._difficulty_update_dt = 0
	self:_calculate_difficulty_ratio()
end)

function GroupAIStateBase:_finalize_difficulty_addend_data(data)
	local category
	if type(data) == "table" then
		category = data.category or "generic"
	else
		category = data
		data = self._difficulty_scaling.addends[data]
		if type(data) ~= "table" then
			return
		end
	end

	local amount = math.round(get_random_table_value_float(data.amount or 0), 0.005)
	if amount == 0 then
		return
	end

	local team_ai_weights = tweak_data.group_ai.team_ai_balance_mul_weights
	local delay = get_random_table_value_float(data.delay or 0)
	local delay_mul = data.delay_mul or self._difficulty_scaling.addend_delay_multipliers[category]
	local delay_balance_mul = data.delay_balance_mul or self._difficulty_scaling.addend_delay_balance_muls[category]
	local final_delay = delay * (delay_mul or 1) * (delay_balance_mul and self:_get_balancing_multiplier(delay_balance_mul, team_ai_weights.difficulty_addend_delay) or 1)
	local time = get_random_table_value_float(data.time or 0)
	local time_mul = data.time_mul or self._difficulty_scaling.addend_time_multipliers[category]
	local time_balance_mul = data.time_balance_mul or self._difficulty_scaling.addend_time_balance_muls[category]
	local final_time = time * (time_mul or 1) * (time_balance_mul and self:_get_balancing_multiplier(time_balance_mul, team_ai_weights.difficulty_addend_time) or 1)
	local finalized = {
		amount = amount,
		delay = final_delay,
		time = final_time,
		category = category,
	}
	return finalized
end

-- Add a difficulty addend to the stack
function GroupAIStateBase:add_difficulty_addend(data)
	data = self:_finalize_difficulty_addend_data(data)
	if not data then
		return
	end
	-- Add the preplanning asset's delay_weapons_hot_t delay to the addend's base delay
	if data.category == "on_enemy_weapons_hot" and self._has_silent_alarm then
		data.delay = data.delay + self._silent_alarm_delay
	end
	if self._difficulty_scaling.paused_addends[data.category] then
		local paused = self._paused_difficulty_addends[data.category] or {}
		self._paused_difficulty_addends[data.category] = paused
		if #paused < (tonumber(self._difficulty_scaling.paused_addends[data.category]) or 1) then
			table.insert(paused, data)
		end
	else
		table.insert(self._difficulty_addends, data)
	end
end

-- Set whether an addend category is allowed to be added to the stack
function GroupAIStateBase:set_difficulty_addend_category_allowed(category, allowed)
	self._difficulty_scaling.allowed_addends[category] = allowed and true or false
end

-- Set whether an addend category is paused and will be added to a separate table, only getting added to the stack when unpaused
function GroupAIStateBase:set_difficulty_addend_category_paused(category, cache_limit)
	if cache_limit then
		self._difficulty_scaling.paused_addends[category] = tonumber(cache_limit) or 1
	else
		self._difficulty_scaling.paused_addends[category] = false
	end
end

-- If the category is currently allowed, add an addend to the stack
function GroupAIStateBase:add_difficulty_addend_by_category(category)
	if self._difficulty_scaling.allowed_addends[category] then
		self:add_difficulty_addend(category)
	end
end

function GroupAIStateBase:_finalize_difficulty_step_data(data)
	local finalized = self:_finalize_difficulty_addend_data(data)
	if finalized then
		finalized.category = "step"
	end
	return finalized
end

-- Add a new timed difficulty step
-- It does not go into the stack immediately, unless the last timed step has completed and this step is next
function GroupAIStateBase:add_difficulty_step(data, goes_first)
	if goes_first then
		table.insert(self._difficulty_scaling.steps, 1, data)
	else
		table.insert(self._difficulty_scaling.steps, data)
	end
end

function GroupAIStateBase:_add_difficulty_step_addend(data)
	data = self:_finalize_difficulty_step_data(data)
	if not data then
		return
	end
	table.insert(self._difficulty_addends, data)
end

function GroupAIStateBase:_finalize_forced_difficulty_data(data)
	local finalized = self:_finalize_difficulty_addend_data(data)
	if finalized then
		finalized.category = "forced_difficulty"
	end
	return finalized
end

function GroupAIStateBase:set_forced_difficulty(data)
	if data then
		self._forced_difficulty = self:_finalize_forced_difficulty_data(data)
	elseif self._forced_difficulty then
		self._forced_difficulty.recovering = true
	end
end

-- 32 or even 16 would probably be more than enough, but there should be some room for tiny addends
local MAX_DIFFICULTY_ADDENDS = 64
function GroupAIStateBase:_update_difficulty_value(t, dt)
	-- No need to update every frame
	self._difficulty_update_dt = self._difficulty_update_dt + dt
	if self._difficulty_update_dt < 1.5 then
		return
	end
	local cached_dt = self._difficulty_update_dt
	self._difficulty_update_dt = 0

	-- No difficulty updates during stealth
	if not self:enemy_weapons_hot() then
		return
	end

	-- When a paused addend category becomes unpaused, add all of its cached addends to the stack
	for category, addends in pairs(self._paused_difficulty_addends) do
		if not self._difficulty_scaling.paused_addends[category] then
			self._paused_difficulty_addends[category] = nil
			while addends[1] do
				table.insert(self._difficulty_addends, table.remove(addends, 1))
			end
		end
	end

	-- Don't want addends to pile up endlessly if someone leaves the game running for 3 days
	-- Unlikely to be a concern, but remove oldest rather than newest addends
	if #self._difficulty_addends > MAX_DIFFICULTY_ADDENDS then
		for _ = 1, #self._difficulty_addends - MAX_DIFFICULTY_ADDENDS do
			table.remove(self._difficulty_addends, 1)
		end
	end

	local new_diff_value, steps_complete, target_diff = self:_get_new_difficulty_value(t, cached_dt)

	-- If all existing timed steps are complete, add the next one if it exists
	if steps_complete and self._difficulty_scaling.steps[1] then
		self:_add_difficulty_step_addend(self._difficulty_scaling.steps[1])
		table.remove(self._difficulty_scaling.steps, 1)
	end

	self._difficulty_value = new_diff_value
	self._target_difficulty = target_diff -- For diff debug mod to display the target, nothing else
	self:_calculate_difficulty_ratio()
end

Hooks:PostHook(GroupAIStateBase, "update", "eclipse_diff_rework_update", GroupAIStateBase._update_difficulty_value)

function GroupAIStateBase:_get_new_difficulty_value(t, dt)
	local new_diff_value = 0
	local target_diff = 0
	local steps_complete = true
	for _, data in ipairs(self._difficulty_addends) do
		if data.complete then
			if data.category == "step" then
				steps_complete = true
			end
			new_diff_value = new_diff_value + data.amount
			target_diff = target_diff + data.amount
		elseif data.delay then
			if data.category == "step" then
				steps_complete = false
			end
			data.delay = data.delay - dt
			if data.delay <= 0 then
				data.delay = nil
				data.start_t = t
				data.end_t = t + data.time
			end
		else
			if data.category == "step" then
				steps_complete = false
			end
			if data.end_t <= t then
				data.complete = true
				new_diff_value = new_diff_value + data.amount
			else
				new_diff_value = new_diff_value + math.map_range_clamped(t, data.start_t, data.end_t, math.min_max(0, data.amount))
			end
			target_diff = target_diff + data.amount
		end
	end
	new_diff_value = math.clamp(new_diff_value, 0, 1)
	target_diff = math.clamp(target_diff, 0, 1)
	return self:_apply_forced_difficulty(new_diff_value, t, dt), steps_complete, target_diff
end

function GroupAIStateBase:_apply_forced_difficulty(new_diff_value, t, dt)
	if not self._forced_difficulty then
		return new_diff_value
	end
	local forced_diff_value
	if self._forced_difficulty.recovering then
		self._forced_difficulty.recovery_start_t = self._forced_difficulty.recovery_start_t or t
		self._forced_difficulty.end_t = self._forced_difficulty.end_t or t + (self._forced_difficulty.time or 0)
		if self._forced_difficulty.end_t <= t then
			self._forced_difficulty = nil
			return new_diff_value
		end
		forced_diff_value = math.map_range_clamped(t, self._forced_difficulty.recovery_start_t, self._forced_difficulty.end_t, math.min_max(self._forced_difficulty.amount, new_diff_value))
	elseif self._forced_difficulty.delay then
		self._forced_difficulty.delay = self._forced_difficulty.delay - dt
		if self._forced_difficulty.delay <= 0 then
			self._forced_difficulty.delay = nil
		end
	else
		forced_diff_value = self._forced_difficulty.amount
	end
	return forced_diff_value or new_diff_value
end

-- Dummied out
function GroupAIStateBase:set_difficulty(value) end

-- TODO: update mission script patches to the new difficulty system
function GroupAIStateBase:add_difficulty(value)
	self:add_difficulty_addend({
		amount = value,
		time = value * 240,
	})
end

-- Set Silent Alarm asset's delay and type
function GroupAIStateBase:_set_silent_alarm(value, delay_type)
	self._has_silent_alarm = value
	self._silent_alarm_delay = tweak_data.preplanning.types[delay_type] and tweak_data.preplanning.types[delay_type].delay_weapons_hot_t or 0
end

Hooks:PreHook(GroupAIStateBase, "on_enemy_weapons_hot", "eclipse_on_enemy_weapons_hot", function(self)
	if self._ai_enabled and not self._enemy_weapons_hot then
		self:add_difficulty_addend_by_category("on_enemy_weapons_hot")
	end
end)

-- Add the marksman enemy to special unit types
Hooks:PostHook(GroupAIStateBase, "_init_misc_data", "eclipse_init_misc_data", function(self)
	self._special_unit_types = {
		shield = true,
		medic = true,
		taser = true,
		tank = true,
		spooc = true,
		marksman = true,
	}
end)

Hooks:PostHook(GroupAIStateBase, "on_simulation_started", "eclipse_on_simulation_started", function(self)
	self._special_unit_types = {
		shield = true,
		medic = true,
		taser = true,
		tank = true,
		spooc = true,
		marksman = true,
	}
	if managers.mutators:modify_value("GroupAIStateBase:MaxDiff", false) then
		self._difficulty_scaling.allowed_addends.on_enemy_weapons_hot = true
		self._difficulty_scaling.addends.on_enemy_weapons_hot = {
			amount = 1,
			delay = 0,
			time = 0,
		}
	end
end)

-- Add some drama when spawning a special unit
Hooks:PostHook(GroupAIStateBase, "register_special_unit", "eclipse_register_special_unit", function(self, u_key, category_name)
	local balance_mul = 1
	if tweak_data.drama.special_spawn_drama_add[category_name] then
		if tweak_data.drama.special_spawn_drama_add_balance_mul[category_name] then
			balance_mul = self:_get_balancing_multiplier(tweak_data.drama.special_spawn_drama_add_balance_mul[category_name], tweak_data.group_ai.team_ai_balance_mul_weights.drama)
		end

		self:_add_drama(tweak_data.drama.special_spawn_drama_add[category_name] * balance_mul)
	end
end)

-- Add megaphone cop lines to specific heists (from Restoration Mod)
function GroupAIStateBase:_post_megaphone_event(event)
	local level_tweak = tweak_data.levels[level_id]

	if not level_tweak then
		return
	end

	if not level_tweak.has_megaphone_cop then
		return
	end

	if not self:enemy_weapons_hot() then
		return
	end

	local pos = level_tweak.megaphone_pos or Vector3(0, 0, 0)
	local sound_source = SoundDevice:create_source("megaphone")

	local mga_voice_line = event
	if type(mga_voice_line) == "table" then
		mga_voice_line = table.random(mga_voice_line)
	end

	sound_source:set_position(pos)
	sound_source:post_event(mga_voice_line)

	--	if Network:is_server() then
	--		local event_id = self:get_sync_event_id(mga_voice_line)
	--		if event_id then
	--			managers.network:session():send_to_peers_synched("group_ai_event", event_id, 0)
	--		end
	--	end
end

local sync_event_orig = GroupAIStateBase.sync_event
function GroupAIStateBase:sync_event(event_id, ...)
	local event_name = self.EVENT_SYNC[event_id]
	if table.contains(self.MEGAPHONE_EVENTS, event_name) then
		self:_post_megaphone_event(event_name)
		return
	end
	return sync_event_orig(self, event_id, ...)
end

function GroupAIStateBase:megaphone_announce_snipers()
	if self._t >= self._mga_said_deploy_snipers_t then
		self:_post_megaphone_event("mga_deploy_snipers")

		-- Put the "deploy Snipers" line on a cooldown
		self._mga_said_deploy_snipers_t = self._t + 120
	end
end

-- Killing hostages in Pro Jobs increases diff
Hooks:PostHook(GroupAIStateBase, "hostage_killed", "eclipse_hostage_killed", function(self, killer_unit)
	if not alive(killer_unit) then
		return
	end

	if killer_unit:base() and killer_unit:base().thrower_unit then
		killer_unit = killer_unit:base():thrower_unit()
		if not alive(killer_unit) then
			return
		end
	end

	local criminal = self._criminals[killer_unit:key()]
	if not criminal then
		return
	end

	-- Count civilian kills to register 'civilian_kill' strikes in stealth.
	if self:whisper_mode() then
		self._stealth_civilian_kills = self._stealth_civilian_kills + 1

		if self._stealth_civilian_kills == tweak_data.player.stealth_strikes.strike_civilian_kills then
			self._stealth_civilian_kills = 0 -- reset the counter

			self:register_strike(tweak_data.player.stealth_strikes.reason_addends.civilian_kill, "civ_too_many_killed")
		end
	end

	-- Count civilian kills to trigger megaphone cop lines on specific heists.
	if not self._hunt_mode and self._assault_number and self._assault_number >= 1 then
		self._mga_civilian_kills = self._mga_civilian_kills + 1 -- have to track separately to self._hostages_killed because some may be killed before going loud

		local mga_killed_civ_line = self._mga_civilian_kills == 1 and "mga_killed_civ_1st" or self._mga_civilian_kills < 4 and "mga_killed_civ_2nd" or nil

		if self._t >= self._mga_said_hostage_kill_t and mga_killed_civ_line then
			self:_post_megaphone_event(mga_killed_civ_line)

			-- Put the "civilian killed" line on a cooldown
			self._mga_said_hostage_kill_t = self._t + 5
		end
	end

	local time_modifier = 1
	self._killed_hostage_times = self._killed_hostage_times or {}
	for i, time in table.reverse_ipairs(self._killed_hostage_times) do
		if self._t - time > 15 then
			table.remove(self._killed_hostage_times, i)
		end
	end
	local time_modifier = 1 + (#self._killed_hostage_times * 0.07)
	table.insert(self._killed_hostage_times, self._t)

	if self._difficulty_scaling.allowed_addends.on_hostage_killed then
		local on_hostage_killed = deep_clone(self._difficulty_scaling.addends.on_hostage_killed)
		on_hostage_killed.time_mul = self._difficulty_scaling.addend_time_multipliers.on_hostage_killed
		on_hostage_killed.time_balance_mul = self._difficulty_scaling.addend_time_balance_muls.on_hostage_killed
		if type(on_hostage_killed.time) == "table" then
			for i, time in ipairs(on_hostage_killed.time) do
				on_hostage_killed.time[i] = math.pow(time, time_modifier)
			end
		elseif on_hostage_killed.time then
			on_hostage_killed.time = math.pow(on_hostage_killed.time, time_modifier)
		end
		self:add_difficulty_addend(on_hostage_killed)
	end
end)

-- Limit the number of dominated cops to 4 in all cases
function GroupAIStateBase:has_room_for_police_hostage()
	return self._police_hostage_headcount + table.size(self._converted_police) < 4
end

-- Delay spawn points when enemies die close to them
Hooks:PostHook(GroupAIStateBase, "on_enemy_unregistered", "sh_on_enemy_unregistered", function(self, unit)
	if Network:is_client() or not unit:character_damage():dead() then
		return
	end

	local e_data = self._police[unit:key()]
	if not e_data.group or not e_data.group.has_spawned or not e_data.spawn_group then
		return
	end

	local dis = mvector3.distance(e_data.spawn_group.pos, e_data.m_pos)
	local max_dis = tweak_data.group_ai.spawn_kill_max_dis
	if dis > max_dis then
		return
	end

	local delay_t = self._t + math.map_range(dis, 0, max_dis, tweak_data.group_ai.spawn_kill_cooldown, 0)
	e_data.spawn_group.delay_t = math.max(e_data.spawn_group.delay_t, delay_t)
end)

-- Fix this function doing nothing
function GroupAIStateBase:_merge_coarse_path_by_area(coarse_path)
	local i_nav_seg = #coarse_path
	local area, last_area
	while i_nav_seg > 0 and #coarse_path > 2 do
		area = self:get_area_from_nav_seg_id(coarse_path[i_nav_seg][1])
		if last_area and last_area == area then
			table.remove(coarse_path, i_nav_seg)
		else
			last_area = area
		end
		i_nav_seg = i_nav_seg - 1
	end
end

-- Ignore disabled criminals for area safety checks
function GroupAIStateBase:is_area_safe(area)
	for _, u_data in pairs(self._criminals) do
		if u_data.status ~= "disabled" and u_data.status ~= "dead" and area.nav_segs[u_data.tracker:nav_segment()] then
			return
		end
	end
	return true
end

function GroupAIStateBase:is_area_safe_assault(area)
	for _, u_data in pairs(self._char_criminals) do
		if u_data.status ~= "disabled" and u_data.status ~= "dead" and area.nav_segs[u_data.tracker:nav_segment()] then
			return
		end
	end
	return true
end

function GroupAIStateBase:is_nav_seg_safe(nav_seg)
	for _, u_data in pairs(self._criminals) do
		if u_data.status ~= "disabled" and u_data.status ~= "dead" and u_data.tracker:nav_segment() == nav_seg then
			return
		end
	end
	return true
end

function GroupAIStateBase:is_nav_seg_area_safe(skip_areas, nav_seg)
	for _, area in pairs(skip_areas) do
		if area.nav_segs[nav_seg] then
			return true
		end
	end
	return self:is_area_safe(self:get_area_from_nav_seg_id(nav_seg))
end

-- Don't count recon as assault force and vice versa
function GroupAIStateBase:_count_police_force(task_name)
	local amount = 0
	local objective_type = task_name .. "_area"
	for _, group in pairs(self._groups) do
		if group.objective.type == objective_type then
			amount = amount + (group.has_spawned and group.size or group.initial_size)
		end
	end
	return amount
end

-- Set accurate criminal position
Hooks:PostHook(GroupAIStateBase, "criminal_spotted", "sh_criminal_spotted", function(self, unit)
	local u_sighting = self._criminals[unit:key()]
	mvector3.set(u_sighting.pos, u_sighting.m_det_pos)
end)

-- Check for criminals around the unit
function GroupAIStateBase:is_a_criminal_within(mvec_pos, radius)
	local units = World:find_units_quick("sphere", mvec_pos, radius, managers.slot:get_mask("criminals"))

	return units and #units > 1
end

-- Do not update detected position and time on nav segment change
-- Log time when criminals enter an area to use for the teargas check
Hooks:OverrideFunction(GroupAIStateBase, "on_criminal_nav_seg_change", function(self, unit, nav_seg_id)
	local u_key = unit:key()
	local u_sighting = self._criminals[u_key]
	if not u_sighting then
		return
	end

	u_sighting.seg = nav_seg_id

	local prev_area = u_sighting.area
	local area = self:get_area_from_nav_seg_id(nav_seg_id)
	if prev_area ~= area then
		if prev_area and not u_sighting.ai then
			if table.count(prev_area.criminal.units, function(c_data)
				return not c_data.ai
			end) <= 1 then
				prev_area.criminal_left_t = self._t
				prev_area.old_criminal_entered_t = prev_area.criminal_entered_t
				prev_area.criminal_entered_t = nil
			end

			if not area.criminal_entered_t then
				if area.criminal_left_t and area.old_criminal_entered_t then
					area.criminal_entered_t = math.lerp(area.old_criminal_entered_t, self._t, math.min((self._t - area.criminal_left_t) / 20, 1))
				else
					area.criminal_entered_t = self._t
				end
			end
		end

		if prev_area then
			prev_area.criminal.units[u_key] = nil
		end

		u_sighting.area = area
		area.criminal.units[u_key] = u_sighting
	end

	if area.is_safe then
		area.is_safe = nil
		self:_on_area_safety_status(area, {
			reason = "criminal",
			record = u_sighting,
		})
	end
end)

-- Make jokers follow their actual owner instead of the closest player
local _determine_objective_for_criminal_AI_original = GroupAIStateBase._determine_objective_for_criminal_AI
function GroupAIStateBase:_determine_objective_for_criminal_AI(unit, ...)
	local logic_data = unit:brain()._logic_data
	if logic_data.is_converted and alive(logic_data.minion_owner) then
		return {
			type = "follow",
			scan = true,
			follow_unit = logic_data.minion_owner,
		}
	end

	local brain = unit:brain()
	local movement = unit:movement()
	if movement._should_stay and movement._should_stay_pos then
		return {
			type = "defend_area",
			scan = true,
			pos = movement._should_stay_pos,
			nav_seg = managers.navigation:get_nav_seg_from_pos(movement._should_stay_pos),
		}
	elseif alive(brain._logic_data._latest_follow_unit) then
		return {
			type = "follow",
			scan = true,
			is_default = true,
			follow_unit = brain._logic_data._latest_follow_unit,
		}
	end

	local objective = self:_determine_spawn_objective_for_criminal_AI()
	if objective then
		return objective
	end

	return _determine_objective_for_criminal_AI_original(self, unit, ...)
end

GroupAIStateBase.dynamic_SO_adjustment_funcs = {}

function GroupAIStateBase.dynamic_SO_adjustment_funcs.carrysteal(self, objective_data)
	objective_data.interval = 4
	objective_data.search_dis_sq = 4000000
	objective_data.objective.interrupt_dis = 800
	objective_data.objective.interrupt_health = 0.8
	objective_data.objective.pose = nil
end

function GroupAIStateBase.dynamic_SO_adjustment_funcs.rescue(self, objective_data)
	self.dynamic_SO_adjustment_funcs.carrysteal(self, objective_data)
end

function GroupAIStateBase.dynamic_SO_adjustment_funcs.drill_sabotage(self, objective_data)
	objective_data.access = managers.navigation:convert_access_filter_to_number({ "swat" })
end

-- Adjust objective data for various dynamic SOs and increase team AI revive distance
Hooks:PreHook(GroupAIStateBase, "add_special_objective", "eclipse_add_special_objective", function(self, id, objective_data)
	if type(id) ~= "string" then
		return
	end

	for func_id, func in pairs(self.dynamic_SO_adjustment_funcs) do
		if id:match("^" .. tostring(func_id)) then
			func(self, objective_data)
			break
		end
	end

	if type(id) ~= "string" then
		return
	end

	local player_assist = id:match("^Playerrevive") or id:match("^PlayerHusk_revive")
	local bot_assist = id:match("^TeamAIrevive") or id:match("^TeamAIDamage_assistance")
	if not player_assist and not bot_assist then
		return
	end

	if bot_assist then
		objective_data.search_dis_sq = (Eclipse.settings.team_ai.revive_distance * 100) ^ 2
	end

	if objective_data.interval then
		objective_data.interval = math.min(4, objective_data.interval)
	end
end)

-- Additional handling for interval balance multipliers to work
-- GroupAI keeps its own record of the interval rather than asking the spawn group element each time
Hooks:PostHook(GroupAIStateBase, "create_spawn_group", "eclipse_create_spawn_group", function(self, id, spawn_group)
	local new_spawn_group_data = Hooks:GetReturn()
	if new_spawn_group_data then
		new_spawn_group_data.interval = nil
		setmetatable(new_spawn_group_data, {
			__index = function(t, k)
				if k == "interval" then
					return spawn_group:value("interval")
				end
			end,
		})
	end
end)

-- Setup sentry marking via host
function GroupAIStateBase:register_marking_sentry(unit)
	if unit:base().sentry_gun and unit:base():has_marking() then
		self._marking_sentries[unit:key()] = unit
	end
end

-- Remove sentries from marking table on destruction
-- Have to work around this bc sh framework :weirdge:
function GroupAIStateBase:unregister_marking_sentry(unit)
	if unit:base().sentry_gun and unit:base():has_marking() then
		self._marking_sentries[unit:key()] = nil
	end
end

-- Do sentry marking if you are the host
Hooks:PostHook(GroupAIStateBase, "update", "eclipse_update", function(self, t, dt)
	if Network:is_server() then
		for _, sentry in pairs(self._marking_sentries) do
			sentry:base():_update_omniscience(t, dt)
		end
	end
end)

-- Disable drama zones to prevent skipping of anticipation, build and regroup phases
-- The zones are only used for that, which makes the phases inconsistent for no real reason
function GroupAIStateBase:_add_drama(amount, ignore_gain_mul)
	local drama_gain_mul = self._tweak_data and self:_get_difficulty_dependent_value(self._tweak_data.drama_gain_mul) or 1
	if amount > 0 and not ignore_gain_mul then
		amount = amount * drama_gain_mul
	end
	self._drama_data.amount = math.clamp(self._drama_data.amount + amount, 0, 1)
	self._drama_data.zone = nil
end

-- Support for variable drama decay rate
Hooks:OverrideFunction(GroupAIStateBase, "_claculate_drama_value", function(self)
	self._drama_data.drama_decay_rate_balance_mul = tweak_data.drama.drama_decay_rate_balance_mul
	local drama_data = self._drama_data
	local dt = self._t - drama_data.last_calculate_t
	local dt_mod = (self._get_drama_weight_mul and self:_get_drama_weight_mul("decay_rate") or 1)
		* self:_get_balancing_multiplier(self._drama_data.drama_decay_rate_balance_mul, tweak_data.group_ai.team_ai_balance_mul_weights.drama)
	local adj = -dt / drama_data.decay_period * dt_mod
	drama_data.last_calculate_t = self._t

	self:_add_drama(adj)
end)

-- Set a minimum gunshot and bullet impact alert range in loud
Hooks:PreHook(GroupAIStateBase, "propagate_alert", "sh_propagate_alert", function(self, alert_data)
	if alert_data[1] == "bullet" and alert_data[3] and self:enemy_weapons_hot() then
		alert_data[3] = math.max(alert_data[3], 1500)
	end
end)

-- Spawn events are probably not used anywhere, but for the sake of correctness, fix this function
-- All the functions that call this expect it to return true when it's used
function GroupAIStateBase:_try_use_task_spawn_event(t, target_area, task_type, target_pos, force)
	target_pos = target_pos or target_area.pos

	local max_dis_sq = 3000 ^ 2
	for _, event_data in pairs(self._spawn_events) do
		if (event_data.task_type == task_type or event_data.task_type == "any") and mvector3.distance_sq(target_pos, event_data.pos) < max_dis_sq then
			if force or math.random() < event_data.chance then
				self._anticipated_police_force = self._anticipated_police_force + event_data.amount
				self._police_force = self._police_force + event_data.amount
				self:_use_spawn_event(event_data)
				return true
			else
				event_data.chance = math.min(1, event_data.chance + event_data.chance_inc)
			end
		end
	end
end

-- Make this function properly set rescue state again for checking if recon tasks are allowed
Hooks:OverrideFunction(GroupAIStateBase, "_set_rescue_state", function(self, state)
	self._rescue_allowed = state
end)

-- Add dyanmic reinforce spots to player deployables
function GroupAIStateBase:register_deployable(deployable_unit, deployable_area, deployable_name)
	local deployable_u_key = deployable_unit:key()

	for area_id, area in pairs(self._area_data) do
		if area.deployable and area.deployable[deployable_u_key] then
			debug_pause_unit(deployable_unit, "[GroupAIStateBase:register_deployable] deployable registered twice")
		end
	end

	if not deployable_area.deployable then
		deployable_area.deployable = {}
	end

	deployable_area.deployable[deployable_u_key] = deployable_name

	if not tweak_data.group_ai.use_deployable_reenforce then
		return
	end

	if tweak_data.group_ai.deployable_reenforce and tweak_data.group_ai.deployable_reenforce[deployable_name] then
		managers.groupai:state():set_area_min_police_force("deployable" .. tostring(deployable_area), 1, deployable_area.pos)
	end
end

function GroupAIStateBase:unregister_deployable(deployable_u_key)
	for area_id, area in pairs(self._area_data) do
		if area.deployable and area.deployable[deployable_u_key] then
			area.deployable[deployable_u_key] = nil

			if not next(area.deployable) then
				area.deployable = nil
				managers.groupai:state():set_area_min_police_force("deployable" .. tostring(area), nil)
			end

			break
		end
	end
end

-- Disable AI trades when all players are in custody, if you fucked up - you fucked up.
function GroupAIStateBase:is_ai_trade_possible()
	return false
end

local upd_team_AI_distance_original = GroupAIStateBase.upd_team_AI_distance
function GroupAIStateBase:upd_team_AI_distance(...)
	if not Eclipse.settings.hold_position and Network:is_server() then
		return upd_team_AI_distance_original(self, ...)
	end
end

-- Disable HopHUD's civilian alert icons
if HopHUD and HopHUD.settings and HopHUD.settings.civilian_icons then
	HopHUD.settings.civilian_icons = false
end

-- HopHUD subdued civilians icon port (into a skill)
-- Thanks Hoppip :)
Hooks:PreHook(GroupAIStateBase, "_upd_criminal_suspicion_progress", "eclipse__upd_criminal_suspicion_progress", function(self)
	if not managers.player:has_category_upgrade("player", "civilian_subdued_indicator") then
		return
	end

	if self._ai_enabled then
		for obs_key, obs_susp_data in pairs(self._suspicion_hud_data or {}) do
			local unit = obs_susp_data.u_observer
			if managers.enemy:is_civilian(unit) then
				local waypoint = managers.hud._hud.waypoints["susp1" .. tostring(obs_key)]
				if waypoint and obs_susp_data.status ~= "called" then
					if unit:anim_data().drop then
						if not obs_susp_data._subdued_civ then
							obs_susp_data._alerted_civ = nil
							obs_susp_data._subdued_civ = true
							waypoint.bitmap:set_image("guis/textures/pd2/wp_checkmark")
							managers.hud:change_waypoint_arrow_color(obs_susp_data.icon_id, tweak_data.hud.suspicion_color)
							waypoint.bitmap:set_color(tweak_data.hud.suspicion_color)
						end
					elseif obs_susp_data.alerted then
						if not obs_susp_data._alerted_civ then
							obs_susp_data._subdued_civ = nil
							obs_susp_data._alerted_civ = true
							managers.hud:change_waypoint_icon(obs_susp_data.icon_id, "wp_detected")
							managers.hud:change_waypoint_arrow_color(obs_susp_data.icon_id, tweak_data.hud.detected_color)
							waypoint.bitmap:set_color(tweak_data.hud.detected_color)
						end
					end
				end
			end
		end
	end
end)

-- Overhaul hiding Cloaker task
-- Make it less prone to spamming Cloakers (tweakdata delay is applied on spawn, not when junk groups are found)
-- Add a tweakdata limit on the number of hiding Cloaker groups
-- Reduced hide durations - see elementspecialobjectivegroup
-- Cloakers coming out of hiding will eventually get a new hide SO or switch to assaulting
-- Spawn noise being used is now a tweakdata flag
-- Idle noise and goggles being on while hiding are now tweakdata flags
local junk_reason_group_nil = "group_nil"
local junk_reason_group_mismatch = "groups_mismatched"
local junk_reason_group_empty = "group_empty"
local junk_reason_no_objective = "no_objective"
local junk_reason_mismatched_objective = "mismatched_objective"
local _process_recurring_grp_SO_original = GroupAIStateBase._process_recurring_grp_SO
function GroupAIStateBase:_process_recurring_grp_SO(recurring_id, data, ...)
	if recurring_id ~= "recurring_cloaker_spawn" then
		return _process_recurring_grp_SO_original(self, recurring_id, data, ...)
	end

	local hiding_cloaker_tweak = self._tweak_data.cloaker
	if not hiding_cloaker_tweak or not tweak_data.group_ai.use_reworked_cloaker_task then
		if _process_recurring_grp_SO_original(self, recurring_id, data, ...) then
			managers.network:session():send_to_peers_synched("group_ai_event", self:get_sync_event_id("cloaker_spawned"), 0)
			managers.hud:post_event("cloaker_spawn")
			return true
		end
		return
	end

	data.interval = hiding_cloaker_tweak.interval or data.interval

	if data.groups then
		local junk_groups = self:_evaluate_hiding_cloaker_groups(data, hiding_cloaker_tweak)
		if junk_groups then
			self:_handle_junk_hiding_cloaker_groups(junk_groups, data, hiding_cloaker_tweak)
		end
	end

	return self:_try_spawn_hiding_cloaker(data, hiding_cloaker_tweak)
end

-- Prioritize hide SOs near criminals rather than picking at complete random
function GroupAIStateBase:_get_hiding_cloaker_SO(data, group, hiding_cloaker_tweak)
	if not data.followups or #data.followups == 0 then
		return
	end

	local repeat_hiding_spots = hiding_cloaker_tweak.repeat_hiding_spots or {
		avoid = true,
		min_elements = 3,
		min_distance = 1500,
	}
	local last_element = group and group.last_element
	if not repeat_hiding_spots.avoid or #data.followups < repeat_hiding_spots.min_elements then
		last_element = nil
	end
	local last_element_pos = last_element and last_element:value("position")

	local SO_weighting = hiding_cloaker_tweak.SO_weighting
		or {
			near_distance = 1000,
			far_distance = 3000,
			far_chance_mul = 0.1,
			too_far_distance = 5000,
			too_close_distance = 1000,
			z_near_distance = 300,
			z_far_distance = 1200,
			z_far_chance_mul = 0.25,
		}
	local element_weights = {}
	local total_w = 0
	local criminal_pos = self:_get_units_center_pos(self:all_char_criminals())
	local pos_is_zero = not criminal_pos or mvector3.is_zero(criminal_pos)

	local function should_continue(element, element_pos, so_grp)
		if not element then
			Eclipse:warn_console("Nil element in _get_hiding_cloaker_SO()! SO group ID: " .. (so_grp and so_grp:id() or "missing"))
			return true
		elseif not element_pos then
			Eclipse:warn_console("Nil element pos in _get_hiding_cloaker_SO()! Element ID: " .. (element:id() or "missing") .. " SO group ID: " .. (so_grp and so_grp:id() or "missing"))
			return true
		elseif last_element and last_element == element then
			return true
		elseif last_element_pos and mvector3.distance(element_pos, last_element_pos) < repeat_hiding_spots.min_distance then
			return true
		elseif not data.groups then
			return false
		end

		for _, grp in pairs(data.groups) do
			if grp ~= group and grp.last_element == element then
				return true
			end
		end
	end

	local function collect_element_weights(skip_ignore_distances)
		for _, followup_data in ipairs(data.followups) do
			local element, element_w, so_grp = unpack(followup_data)
			local element_pos = element and element:value("position")
			if should_continue(element, element_pos, so_grp) then
				goto __continue
			end

			if pos_is_zero then
				table.insert(element_weights, { element, element_w })
				total_w = total_w + element_w
			else
				local weighting = self:_get_hiding_cloaker_SO_weighting(element, SO_weighting)
				local x_dis, y_dis, z_dis = mvec3_distances_by_axis(element_pos, criminal_pos)
				local element_dis = x_dis + y_dis + z_dis
				if skip_ignore_distances or weighting.too_far_distance > element_dis and weighting.too_close_distance < element_dis then
					element_w = math.map_range_clamped(x_dis + y_dis, weighting.near_distance, weighting.far_distance, element_w, element_w * weighting.far_chance_mul)
					element_w = math.map_range_clamped(z_dis, weighting.z_near_distance, weighting.z_far_distance, element_w, element_w * weighting.z_far_chance_mul)
					table.insert(element_weights, { element, element_w })
					total_w = total_w + element_w
				end
			end

			::__continue::
		end
	end

	collect_element_weights()
	if #element_weights == 0 then
		last_element, last_element_pos = nil
		collect_element_weights(true)
	end

	local rand_w = total_w * math.random()
	for _, weight_data in ipairs(element_weights) do
		rand_w = rand_w - weight_data[2]
		if rand_w <= 0 then
			return weight_data[1]
		end
	end
end

-- Gets weighting values specific to the hide SO
-- Values missing from the element SO weighting are filled in from default SO weighting
function GroupAIStateBase:_get_hiding_cloaker_SO_weighting(element, default_SO_weighting)
	local element_SO_weighting = element:value("hiding_cloaker_SO_weighting")
	if not element_SO_weighting then
		return default_SO_weighting
	end
	local weighting = table.map_append({}, default_SO_weighting, element_SO_weighting)
	return weighting
end

function GroupAIStateBase:_evaluate_hiding_cloaker_groups(data, hiding_cloaker_tweak)
	local junk_groups = nil
	local hide_retry_delay = hiding_cloaker_tweak.hide_retry_delay or { 10, 20 }

	for group_id, group in pairs(data.groups) do
		if not group.objective.hide_retry_delay then
			group.objective.hide_retry_delay = math.lerp(hide_retry_delay[1], hide_retry_delay[2], math.random())
		end

		if group.has_spawned then
			local junk_reason = nil
			if not self._groups[group_id] then
				junk_reason = junk_reason_group_nil
			elseif self._groups[group_id] ~= group then
				junk_reason = junk_reason_group_mismatch
			end

			if not junk_reason then
				junk_reason = junk_reason_group_empty
				for _, u_data in pairs(group.units) do
					junk_reason = junk_reason_no_objective
					local objective = u_data.unit:brain():objective()
					if not objective then
						-- Nothing, probably waiting to be assigned
					elseif objective.grp_objective == group.objective then
						junk_reason = nil
						break
					else
						junk_reason = junk_reason_mismatched_objective
					end
				end

				if junk_reason then
					if group.objective.fail_t then
						local retry_delay = tonumber(group.objective.hide_retry_delay) or hide_retry_delay[1]
						if self._t - group.objective.fail_t < retry_delay then
							-- Eclipse:log_console(string.format("Retry delay has not expired for hiding Cloaker %s", group_id))
							junk_reason = nil
						else
							-- Eclipse:log_console(string.format("Retry delay expired for hiding Cloaker %s", group_id))
						end
					else
						-- Eclipse:log_console(string.format("Objective failed for hiding Cloaker %s", group_id))
						group.objective.fail_t = self._t
						junk_reason = nil
					end
				elseif group.objective.fail_t then
					-- Eclipse:log_console(string.format("Hiding Cloaker %s is no longer junk", group_id))
					group.objective.fail_t = nil
				end
			end

			if junk_reason then
				-- Eclipse:log_console(string.format("Found junk hiding Cloaker %s: %s", group_id, junk_reason))
				junk_groups = junk_groups or {}
				junk_groups[group_id] = junk_reason
			end
		end
	end

	return junk_groups
end

-- Reasons not in this table are valid for rehide/switch to assault
local remove_group_reasons = table.list_to_set({
	junk_reason_group_nil,
	junk_reason_group_mismatch,
	junk_reason_group_empty,
})

function GroupAIStateBase:_handle_junk_hiding_cloaker_groups(junk_groups, data, hiding_cloaker_tweak)
	for group_id, junk_reason in pairs(junk_groups) do
		local group = data.groups[group_id]
		local assault = group and ((group.rehide_attempts or 0) >= (group.max_rehide_attempts or 0))
		if not group or remove_group_reasons[junk_reason] then
			data.groups[group_id] = nil
		elseif assault then
			self:_reassign_hiding_cloaker(data, group_id, group, hiding_cloaker_tweak)
		else
			self:_rehide_hiding_cloaker(data, group_id, group, hiding_cloaker_tweak)
		end
	end

	if not next(data.groups) then
		data.groups = nil
	end

	-- Vanilla thing, disabled - don't delay spawns because of junk Cloaker groups
	-- data.delay_t = math.max(data.delay_t, self._t + math.lerp(data.interval[1], data.interval[2], math.random()))
end

-- _spawn_in_group() still returns a new group even if the group cannot actually spawn
-- TODO: detach hiding Cloakers from regular Cloaker spawn limits while hiding
function GroupAIStateBase:_try_spawn_hiding_cloaker(data, hiding_cloaker_tweak)
	if self._t < data.delay_t then
		return
	end

	local cloaker_limit = managers.job:current_spawn_limit("spooc") or -math.huge
	local active_cloakers = self:_get_special_unit_type_count("spooc") or math.huge
	if active_cloakers >= cloaker_limit then
		-- Eclipse:log_console("Too many alive Cloakers")
		return
	end

	local simultaneous_hiding_limit = hiding_cloaker_tweak.simultaneous_hiding_limit or 1
	if data.groups and table.size(data.groups) >= simultaneous_hiding_limit then
		-- Eclipse:log_console("Too many hiding Cloakers")
		return
	end

	local so_element = self:_get_hiding_cloaker_SO(data, nil, hiding_cloaker_tweak)
	if not so_element then
		-- Eclipse:log_console("No SO element")
		return
	end

	local grp_objective = so_element:get_grp_objective()
	local spawn_group, spawn_group_type = self:_find_spawn_group_near_area(grp_objective.area, hiding_cloaker_tweak.groups, so_element:value("position"), nil, nil)
	if not spawn_group then
		-- Eclipse:log_console("No spawn group")
		return
	end

	local new_group = self:_spawn_in_group(spawn_group, spawn_group_type, grp_objective, nil)
	if new_group then
		local max_rehide_attempts = hiding_cloaker_tweak.max_rehide_attempts or { 0, 3 }
		data.groups = data.groups or {}
		data.groups[new_group.id] = new_group
		new_group.hiding_cloaker_data = data
		new_group.last_element = so_element
		new_group.rehide_attempts = 0
		new_group.max_rehide_attempts = math.random(max_rehide_attempts[1], max_rehide_attempts[2])

		if hiding_cloaker_tweak.use_spawn_noise ~= false then
			managers.network:session():send_to_peers_synched("group_ai_event", self:get_sync_event_id("cloaker_spawned"), 0)
			managers.hud:post_event("cloaker_spawn")
		end

		self:_delay_new_hiding_cloakers(data)
	end

	return new_group and true
end

function GroupAIStateBase:_delay_new_hiding_cloakers(data, time_tbl)
	local hiding_cloaker_tweak = self._tweak_data.cloaker
	time_tbl = time_tbl
		or {
			self:_get_difficulty_dependent_value(hiding_cloaker_tweak.interval_min or { 20, 22.5, 25 }),
			self:_get_difficulty_dependent_value(hiding_cloaker_tweak.interval_max or { 40, 45, 50 }),
		}
	local added_delay = math.rand(time_tbl[1], time_tbl[2]) * (self._get_drama_weight_mul and self:_get_drama_weight_mul("hiding_cloaker_interval") or 1)
	data.delay_t = math.max(data.delay_t, self._t + added_delay)
end

function GroupAIStateBase:_retire_hiding_cloaker(data, group_id, group, hiding_cloaker_tweak)
	data.groups[group_id] = nil
	self:_delay_new_hiding_cloakers(data, hiding_cloaker_tweak.group_removed_delay_t or { 2, 7 })
	self:_assign_group_to_retire(group)
end

function GroupAIStateBase:_reassign_hiding_cloaker(data, group_id, group, hiding_cloaker_tweak)
	local group_center_pos = self:_get_units_center_pos(group.units)
	local no_join_groups = hiding_cloaker_tweak.no_join_groups or {}
	local function try_reassign_to_task(obj_type)
		local grps = {}
		for grp_id, grp in pairs(self._groups) do
			if not data.groups[grp_id] and not no_join_groups[grp.type] and grp.objective.type == obj_type then
				table.insert(grps, grp)
			end
		end

		local new_grp = self:_get_closest_group(group_center_pos, grps)
		if new_grp then
			data.groups[group_id] = nil
			self:_delay_new_hiding_cloakers(data, hiding_cloaker_tweak.group_removed_delay_t or { 2, 7 })
			for u_key, u_data in pairs(group.units) do
				self:unit_leave_group(u_data.unit, false)
				self:_add_group_member(new_grp, u_key)
			end
			return true
		end
	end

	local ordered_obj_types = {
		"assault_area",
		-- "recon_area",
		-- "reenforce_area",
	}
	for _, obj_type in ipairs(ordered_obj_types) do
		if try_reassign_to_task(obj_type) then
			return true
		end
	end

	self:_retire_hiding_cloaker(data, group_id, group, hiding_cloaker_tweak)
	return false
end

-- interrupt_health being set before assignment can cause the objective to fail immediately if the Cloaker was damaged
-- Set it only after assignment so the Cloaker hides again but is also interrupted by any new damage
function GroupAIStateBase:_rehide_hiding_cloaker(data, group_id, group, hiding_cloaker_tweak)
	local so_element = self:_get_hiding_cloaker_SO(data, group, hiding_cloaker_tweak)
	if not so_element then
		self:_retire_hiding_cloaker(data, group_id, group, hiding_cloaker_tweak)
		return false
	end

	group.last_element = so_element
	local grp_objective = so_element:get_grp_objective()
	self:_set_objective_to_enemy_group(group, grp_objective)

	for u_key, u_data in pairs(group.units) do
		local objective = so_element:get_random_SO(u_data.unit)
		if not objective then
			self:_retire_hiding_cloaker(data, group_id, group, hiding_cloaker_tweak)
			return false
		end

		objective.interrupt_health = nil
		objective.grp_objective = grp_objective

		local u_brain = u_data.unit:brain()
		if u_brain:objective() and not u_brain:is_available_for_assignment(objective) then
			u_brain:set_followup_objective(objective)
		else
			self:set_enemy_assigned(objective.area or grp_objective.area, u_key)

			if objective.element then
				objective.element:clbk_objective_administered(u_data.unit)
			end

			u_brain:set_objective(objective)
		end
		objective.interrupt_health = u_data.unit:character_damage():health_ratio() - 0.01

		local u_objective = u_brain:objective()
		if not u_objective or (u_objective ~= objective and u_objective.followup_objective ~= objective) then
			self:_retire_hiding_cloaker(data, group_id, group, hiding_cloaker_tweak)
			return false
		end
	end

	group.rehide_attempts = (group.rehide_attempts or 0) + 1

	return true
end

-- Redistribute enemies that lost their shielding unit to shield groups with free spots
-- _remove_group_member() returns true if the group was emptied
Hooks:PostHook(GroupAIStateBase, "_remove_group_member", "eclipse__remove_group_member", function(self, group, u_key, is_casualty)
	local data = is_casualty and Hooks:GetReturn() and group.hiding_cloaker_data
	if data and data.delay_t then
		local hiding_cloaker_tweak = self._tweak_data.cloaker
		self:_delay_new_hiding_cloakers(data, hiding_cloaker_tweak and hiding_cloaker_tweak.group_removed_delay_t or { 2, 7 })
	end

	self._provides_shield_groups = self._provides_shield_groups or {}
	self._needs_shield_groups = self._needs_shield_groups or {}

	if not self._groups[group.id] then
		self._provides_shield_groups[group.id] = nil
		self._needs_shield_groups[group.id] = nil
		return
	elseif not is_casualty or group.redistributing then
		return
	end

	for _, u_data in pairs(group.units) do
		if not u_data.tactics_map then
			-- Nothing
		elseif u_data.tactics_map.shield then
			self._provides_shield_groups[group.id] = group
			self._needs_shield_groups[group.id] = nil
			break
		elseif u_data.tactics_map.shield_cover then
			self._needs_shield_groups[group.id] = group
		end
	end

	if not self._needs_shield_groups[group.id] then
		group = self._groups[next(self._needs_shield_groups)]
		if not group then
			return
		end
	end

	group.redistributing = true

	for _, shield_group in pairs(self._provides_shield_groups) do
		if shield_group.size < shield_group.initial_size then
			for u_key in pairs(group.units) do
				self:_remove_group_member(group, u_key, false)
				self:_add_group_member(shield_group, u_key)

				if shield_group.size >= shield_group.initial_size then
					self._provides_shield_groups[shield_group.id] = nil
				end

				if not self._groups[group.id] or not self._provides_shield_groups[shield_group.id] then
					break
				end
			end

			if not self._groups[group.id] then
				self._needs_shield_groups[group.id] = nil
				break
			end
		end
	end

	group.redistributing = nil
end)

-- Make getting individual SOs for hiding Cloakers easier
Hooks:PostHook(GroupAIStateBase, "_process_grp_SO", "eclipse__process_grp_SO", function(self, grp_so_id, element)
	local grp_SO_data = self._recurring_grp_SO and self._recurring_grp_SO[element:value("mode")]
	if not grp_SO_data then
		return
	end

	local followup_elements = element:value("followup_elements")
	if not followup_elements then
		return
	end

	local base_chance = element:value("base_chance")
	for _, id in ipairs(followup_elements) do
		local followup = element:get_mission_element(id)
		if followup then
			grp_SO_data.followups = grp_SO_data.followups or {}
			table.insert(grp_SO_data.followups, { followup, followup:chance() * base_chance, element })
		end
	end
end)

-- Vanilla code doesn't seem to properly support removing SO groups
-- Add it here for hiding Cloaker use
Hooks:PostHook(GroupAIStateBase, "remove_grp_SO", "eclipse_remove_grp_SO", function(self, id)
	local element = managers.mission:get_element_by_id(id)
	if not element then
		return
	end

	local grp_SO_data = self._recurring_grp_SO and self._recurring_grp_SO[element:value("mode")]
	if not grp_SO_data then
		return
	end

	if grp_SO_data.elements then
		for i, elmnt in table.reverse_ipairs(grp_SO_data.elements) do
			if elmnt == element then
				table.remove(grp_SO_data.elements, i)
			end
		end
	end

	if grp_SO_data.followups then
		for i, followup_data in table.reverse_ipairs(grp_SO_data.followups) do
			if followup_data[3] == element then
				table.remove(grp_SO_data.followups, i)
			end
		end
	end
end)

function GroupAIStateBase:_distance_to_units_center(from_pos, units, as_square)
	local mvec_func = as_square and mvector3.distance_sq or mvector3.distance
	return mvec_func(from_pos, self:_get_units_center_pos(units))
end

-- Adapted from GroupAIStateBesiege:_draw_enemy_activity(...)
-- Use with an enemy group's units, or GroupAI's criminals tables
function GroupAIStateBase:_get_units_center_pos(units)
	local center_pos = Vector3()
	local nr_units = 0
	for _, u_data in pairs(units) do
		local movement_ext = alive(u_data.unit) and u_data.unit:movement()
		if movement_ext and movement_ext.m_pos then
			nr_units = nr_units + 1
			mvector3.add(center_pos, movement_ext:m_pos())
		end
	end
	if nr_units > 1 then
		mvector3.divide(center_pos, nr_units)
	end
	return center_pos
end

function GroupAIStateBase:_get_closest_group(from_pos, groups)
	local best_group, best_group_dis
	for _, group in pairs(groups) do
		local group_dis = self:_distance_to_units_center(from_pos, group.units)
		if not best_group or group_dis < best_group_dis then
			best_group = group
			best_group_dis = group_dis
		end
	end
	return best_group, best_group_dis
end

-- Stealth Strike System
function GroupAIStateBase:register_strike(amount, reason, is_pager)
	self._stealth_strikes = self._stealth_strikes + amount
	if Network:is_server() then
		managers.network:session():send_to_peers("sync_register_strike", amount, reason, is_pager)
	end

	if is_pager then
		self._nr_pager_answers = self._nr_pager_answers + 1
	end

	local strike_reason = reason or "cop_alarm"
	local total_amount = tweak_data.player.stealth_strikes.total_amount

	if total_amount - self._stealth_strikes < 0 then
		self:on_police_called(strike_reason)
	end

	local notification_string_id = "hint_stealth_strike_" .. strike_reason

	managers.hud:show_hint({ text = managers.localization:text(notification_string_id) })
end

-- Used to determine pager operator responses
function GroupAIStateBase:_chk_nr_pagers()
	local max_nr_pager_answers = math.ceil(tweak_data.player.stealth_strikes.total_amount / tweak_data.player.stealth_strikes.reason_addends.alarm_pager_answered)

	return self._nr_pager_answers, max_nr_pager_answers
end

function GroupAIStateBase:_strike_ratio()
	return self._stealth_strikes / tweak_data.player.stealth_strikes.total_amount
end

function GroupAIStateBase:_chk_last_strike(amount)
	return self._stealth_strikes + amount >= tweak_data.player.stealth_strikes.total_amount
end

-- Returns the number of strikes that will show up in the UI
function GroupAIStateBase:get_nr_successful_alarm_pager_bluffs()
	return self._stealth_strikes
end

if not Network:is_server() then
	return
end

---TODO: Remove after this gets fixed in vanilla
---important_enemies is still checked by clients in _radio_chatter_clbk
Hooks:PostHook(GroupAIStateBase, "register_criminal", "eclipse_register_criminal", function(self, unit)
	if unit:base().sentry_gun then
		return
	end
	-- not AI
	if not unit:base()._tweak_table then
		local u_key = unit:key()
		local u_sighting = self._criminals[u_key]
		u_sighting.important_enemies = {}

		self._criminals[u_key] = u_sighting
		self._player_criminals[u_key] = u_sighting
		self._char_criminals[u_key] = u_sighting
	end
end)

local chk_say_teamAI_combat_chatter_original = GroupAIStateBase.chk_say_teamAI_combat_chatter
function GroupAIStateBase:chk_say_teamAI_combat_chatter(...)
	if Eclipse.settings.team_ai.battle_cries then
		return chk_say_teamAI_combat_chatter_original(self, ...)
	end
end

-- more accurate distance check for team ai revive SO
local _execute_so_original = GroupAIStateBase._execute_so
function GroupAIStateBase:_execute_so(so_data, so_rooms, so_administered, ...)
	local so_objective = so_data.objective
	if so_data.AI_group ~= "friendlies" then
		return _execute_so_original(self, so_data, so_rooms, so_administered, ...)
	end

	-- If someone else is reviving, ignore SO
	if so_objective.type == "revive" and alive(so_objective.follow_unit) then
		local unit = so_objective.follow_unit
		if unit:interaction() and unit:interaction()._block_revive_SO then
			return
		elseif unit:character_damage() and unit:character_damage()._downed_paused_counter and unit:character_damage()._downed_paused_counter ~= 0 then
			return
		end
	end

	local mvec_dis = mvector3.distance
	local mvec_dis_sq = mvector3.distance_sq
	local pos = so_data.search_pos
	local nav_seg = so_objective.nav_seg
	local so_access = so_data.access
	local max_dis = so_data.search_dis_sq or math.huge
	local closest_u_data, closest_dis, closest_dis_sq = nil, math.huge, math.huge
	local nav_manager = managers.navigation
	local access_f = nav_manager.check_access
	local inspire_available = so_objective.type == "revive" and managers.player:is_custom_cooldown_not_active("team", "crew_inspire")
	local inspire_u_data

	local function check_allowed(u_key, u_unit_dat)
		return (not so_administered or not so_administered[u_key])
			and (so_objective.forced or u_unit_dat.unit:brain():is_available_for_assignment(so_objective))
			and (not so_data.verification_clbk or so_data.verification_clbk(u_unit_dat.unit))
			and access_f(nav_manager, so_access, u_unit_dat.so_access, 0)
	end

	local function get_distance(u_key, u_unit_data)
		local path = nav_manager:search_coarse({
			access_pos = u_unit_data.so_access,
			from_seg = u_unit_data.seg,
			to_seg = nav_seg,
			id = u_key,
		})

		if not path or #path < 2 then
			return math.huge
		end

		local dis = 0
		local current = u_unit_data.m_pos
		for i = 2, #path do
			local nxt = path[i][2]
			if current and nxt then
				dis = dis + mvec_dis(current, nxt)
			end
			current = nxt
		end

		return dis
	end

	for u_key, u_unit_data in pairs(self._ai_criminals) do
		if check_allowed(u_key, u_unit_data) then
			local dis_sq = mvec_dis_sq(pos, u_unit_data.m_pos)
			if dis_sq < max_dis then
				if inspire_available and not inspire_u_data and dis_sq < 810000 then
					inspire_u_data = u_unit_data
				end

				local dis = get_distance(u_key, u_unit_data)
				if dis < closest_dis or dis == closest_dis and dis_sq < closest_dis_sq then
					closest_u_data = u_unit_data
					closest_dis = dis
					closest_dis_sq = dis_sq
				end
			end
		end
	end

	if closest_dis > 1000 and inspire_u_data then
		closest_u_data = inspire_u_data
	end

	if not closest_u_data then
		return
	end

	closest_u_data.unit:brain():set_objective(self.clone_objective(so_objective))
	if so_data.admin_clbk then
		so_data.admin_clbk(closest_u_data.unit)
	end

	return closest_u_data
end

Hooks:PreHook(GroupAIStateBase, "unregister_criminal", "unregister_criminal_ub", function(self, unit)
	Eclipse.utils.ub_unregister_unit(unit)
end)

-- Prefer picking players that don't have a bot following yet
Hooks:OverrideFunction(GroupAIStateBase, "_determine_spawn_objective_for_criminal_AI", function(self)
	local valid_criminals = {}
	local preferred_criminals = {}

	for _, pl_record in pairs(self:all_player_criminals()) do
		if pl_record.status ~= "dead" and managers.network:get_peer_by_unit_safe(pl_record.unit) then
			if not Eclipse.utils.ub_get_assigned_bot(pl_record.unit) then
				table.insert(preferred_criminals, pl_record.unit)
			else
				table.insert(valid_criminals, pl_record.unit)
			end
		end
	end

	if #preferred_criminals + #valid_criminals > 0 then
		return {
			is_default = true,
			scan = true,
			type = "follow",
			follow_unit = table.random(#preferred_criminals > 0 and preferred_criminals or valid_criminals),
		}
	end
end)

Hooks:PostHook(GroupAIStateBase, "unregister_criminal", "unregister_criminal_ub", function(self)
	if self:num_alive_players() == 0 then
		for _, u_data in pairs(self._ai_criminals) do
			u_data.unit:movement():set_should_stay(false)
		end
	end
end)
