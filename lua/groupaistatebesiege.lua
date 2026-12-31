local mvec_add = mvector3.add
local mvec_cpy = mvector3.copy
local mvec_dir = mvector3.direction
local mvec_dis = mvector3.distance
local mvec_dis_sq = mvector3.distance_sq
local mvec_lerp = mvector3.lerp
local mvec_mul = mvector3.multiply
local mvec_set = mvector3.set
local tmp_vec1 = Vector3()
local tmp_vec2 = Vector3()

local weighted_selector = Eclipse.utils.weighted_selector
local get_random_table_value_float = Eclipse.utils.get_random_table_value_float

-- Criminal status no longer influences balance multipliers
-- Team AI contribute less towards spawn limits and spawn rates
function GroupAIStateBase:_get_balancing_multiplier(balance_multipliers, team_ai_weight)
	team_ai_weight = tweak_data.group_ai.use_team_ai_balance_mul_weights and team_ai_weight or 1
	local nr_criminals = 0
	for u_key, u_data in pairs(self._char_criminals) do
		if u_data.ai then
			nr_criminals = nr_criminals + team_ai_weight
		else
			nr_criminals = nr_criminals + 1
		end
	end
	nr_criminals = math.clamp(nr_criminals, 1, #balance_multipliers)
	if balance_multipliers[nr_criminals] then
		return balance_multipliers[nr_criminals]
	end

	local nr_criminals_floor = math.floor(nr_criminals)
	local current_mul, next_mul = balance_multipliers[nr_criminals_floor], balance_multipliers[math.ceil(nr_criminals)]
	if type(current_mul) == "table" then
		local result = {}
		for k, v in pairs(current_mul) do
			result[k] = math.lerp(v, next_mul[k], nr_criminals - nr_criminals_floor)
		end
		return result
	end
	return math.lerp(current_mul, next_mul, nr_criminals - nr_criminals_floor)
end

-- Balancing multiplier for players only (used for hostage situation aced)
function GroupAIStateBase:_get_balancing_multiplier_players_only(balance_multipliers)
	return balance_multipliers[math.clamp(table.size(self._player_criminals), 1, #balance_multipliers)]
end

-- Disable Captain Winters
function GroupAIStateBesiege:_check_spawn_phalanx() end

-- Move the hostage hesitation delay to control instead of anticipation
local _begin_assault_task_original = GroupAIStateBesiege._begin_assault_task
function GroupAIStateBesiege:_begin_assault_task(...)
	self._task_data.assault.was_first = self._task_data.assault.is_first

	_begin_assault_task_original(self, ...)

	if not self._mga_said_arrival then
		self:_post_megaphone_event({ "mga_generic_a", "mga_generic_b" })

		self._mga_said_arrival = true
	end

	local force_mul = self:_get_balancing_multiplier(self._tweak_data.assault.force_balance_mul, tweak_data.group_ai.team_ai_balance_mul_weights.force)
	local force_value = self:_get_difficulty_dependent_value(self._tweak_data.assault.force)
	self._task_data.assault.force = math.ceil(force_value * force_mul)

	if self._hostage_headcount > 0 then
		local anticipation_duration = self:_get_anticipation_duration(self._tweak_data.assault.anticipation_duration, self._task_data.assault.was_first)
		self._task_data.assault.phase_end_t = self._t + anticipation_duration
	end

	if tweak_data.drama.assault_start_add then
		self:_add_drama(tweak_data.drama.assault_start_add)
	end
end

-- Make hostage count affect hesitation delay
Hooks:PostHook(GroupAIStateBesiege, "_end_regroup_task", "eclipse_end_regroup_task", function(self)
	if self._task_data.assault.next_dispatch_t then
		local delay = self:_get_difficulty_dependent_value(self._tweak_data.assault.delay)
		local delay_mul = self:_get_balancing_multiplier(self._tweak_data.assault.delay_balance_mul, tweak_data.group_ai.team_ai_balance_mul_weights.assault_delay)

		self._task_data.assault.next_dispatch_t = self._t + delay * delay_mul

		if self._hostage_headcount > 0 then
			local hesitation_delay = self:_get_difficulty_dependent_value(self._tweak_data.assault.hostage_hesitation_delay)
			local hostage_multiplier = math.clamp(self._hostage_headcount, 1, 4)

			self._task_data.assault.is_hesitating = true
			self._task_data.assault.voice_delay = self._task_data.assault.next_dispatch_t - self._t
			self._task_data.assault.next_dispatch_t = self._task_data.assault.next_dispatch_t + hesitation_delay * hostage_multiplier

			self:_post_megaphone_event("mga_hostage_assault_delay")
		end
	end
end)

-- call out delay voiceline
-- modified from _upd_assault_task
Hooks:PostHook(GroupAIStateBesiege, "_upd_recon_tasks", "eclipse__upd_recon_tasks", function(self)
	if self._task_data.assault.is_hesitating and self._task_data.assault.voice_delay and self._task_data.assault.voice_delay < self._t then
		if self._hostage_headcount > 0 then
			local best_group = nil

			for _, group in pairs(self._groups) do
				--if possible we want retiring enemies to call for HRT but it's unlikely
				if not best_group or group.objective.type == "retire" then
					best_group = group
				elseif best_group.objective.type ~= "recon_area" and group.objective.type ~= "retire" then
					best_group = group
				end
			end

			if best_group and self:_voice_delay_assault(best_group) then
				self._task_data.assault.is_hesitating = nil
			end
		else
			self._task_data.assault.is_hesitating = nil
		end
	end
end)

-- Resource trading during recon
function GroupAIStateBesiege:_resource_trade_delay_assault_task(resource_trades_done)
	local assault_delay = managers.player:team_upgrade_value("player", "resource_trading_assault_delay", 0)
	local assault_delay_balance_mul = self:_get_balancing_multiplier_players_only(tweak_data.upgrades.resource_trade_assault_delay_balance_multiplier)
	if self._task_data.assault.next_dispatch_t then
		self._task_data.assault.next_dispatch_t = self._task_data.assault.next_dispatch_t + assault_delay[resource_trades_done] * assault_delay_balance_mul
	end
end

-- Delay the first responders & first response trades (cause they happen unnaturaly early otherwise)
function GroupAIStateBesiege:on_enemy_weapons_hot(is_delayed_callback)
	if not self._ai_enabled then
		return
	end

	if not self._enemy_weapons_hot then
		local assault_delay = self._difficulty_scaling.addends.on_enemy_weapons_hot.delay
		assault_delay = assault_delay and (get_random_table_value_float(assault_delay) + 15) or self:_get_difficulty_dependent_value(self._tweak_data.assault.delay)
		self._task_data.assault.disabled = nil
		self._task_data.assault.next_dispatch_t = self._t + assault_delay
		-- Mess with this, 0.5 is just barely too late
		self._task_data.assault.first_response_trades_delay = self._t + assault_delay * 0.25
	end

	GroupAIStateBesiege.super.on_enemy_weapons_hot(self, is_delayed_callback)
end

-- Some helper functions
function GroupAIStateBesiege:_is_first_assault()
	local task_data = self._task_data and self._task_data.assault
	return task_data and task_data.is_first
end

function GroupAIStateBesiege:_is_assault_active()
	local task_data = self._task_data and self._task_data.assault
	return task_data and task_data.active
end

function GroupAIStateBesiege:_first_response_trades_delay_passed()
	local task_data = self._task_data and self._task_data.assault
	if task_data and task_data.first_response_trades_delay then
		return (task_data.first_response_trades_delay or 0) < self._t
	end
	return false
end

function GroupAIStateBesiege:besiege_assault_phase()
	local task_data = self._task_data and self._task_data.assault
	return task_data and task_data.phase
end

function GroupAIStateBesiege:_active_ecm_sniper_block()
	local is_active = self:is_ecm_jammer_active("block_snipers")
	return is_active
end

function GroupAIStateBesiege:_active_ecm_police_comms_jamm()
	local is_active = self:is_ecm_jammer_active("police_comms")
	return is_active, 1 / tweak_data.upgrades.ecm_jammer_comms_jamming_multiplier
end

-- Fix reenforce group delay
local _begin_reenforce_task_original = GroupAIStateBesiege._begin_reenforce_task
function GroupAIStateBesiege:_begin_reenforce_task(...)
	local next_dispatch_t = self._task_data.reenforce.next_dispatch_t or 0

	_begin_reenforce_task_original(self, ...)

	if self._task_data.reenforce.had_init_dispatch_delay then
		self._task_data.reenforce.next_dispatch_t = next_dispatch_t
	else
		self._task_data.reenforce.next_dispatch_t = self._t + (tweak_data.group_ai.init_reenforce_delay or 30)
		self._task_data.reenforce.had_init_dispatch_delay = true
	end
end

-- Reinforce now keeps track of multiple IDs in the same area, rather than only the latest
-- Only the largest force value is used, and the force factor is only removed when all IDs are removed
Hooks:OverrideFunction(GroupAIStateBesiege, "set_area_min_police_force", function(self, id, force, pos, ...)
	local function get_best_force(ids)
		local best_id, best_force = nil
		for id, force in pairs(ids) do
			if not best_force or best_force < force then
				best_id = id
				best_force = force
			end
		end
		return best_id, best_force
	end

	if force then
		local nav_seg_id = managers.navigation:get_nav_seg_from_pos(pos, true)
		local area = self:get_area_from_nav_seg_id(nav_seg_id)
		local force_factor = area.factors.force or {}
		force_factor.ids = force_factor.ids or {}
		force_factor.ids[id] = force
		force_factor.id, force_factor.force = get_best_force(force_factor.ids)
		area.factors.force = force_factor
	else
		for _, area in pairs(self._area_data) do
			local force_factor = area.factors.force
			if force_factor and force_factor.ids and force_factor.ids[id] then
				force_factor.ids[id] = nil
				force_factor.id, force_factor.force = get_best_force(force_factor.ids)
				if not force_factor.force then
					area.factors.force = nil
				end
				return
			end
		end
	end
end)

-- Improve ending conditions for assault fade and wanted enemy number during anticipation
-- Remove hostage delay voiceline handling cause it was inconsistent and is done through _set_assault_objective_to_group anyway
-- Remove forced criminal spotted calls on low drama
Hooks:OverrideFunction(GroupAIStateBesiege, "_upd_assault_task", function(self)
	local task_data = self._task_data.assault
	if not task_data.active then
		task_data.did_sustain_addend = nil
		return
	end

	self:_assign_recon_groups_to_retire()

	local force_pool_base = self:_get_difficulty_dependent_value(self._tweak_data.assault.force_pool)
	local force_pool_mul = self:_get_balancing_multiplier(self._tweak_data.assault.force_pool_balance_mul)
	local force_pool = force_pool_base * force_pool_mul
	local task_spawn_allowance = force_pool - (self._hunt_mode and 0 or task_data.force_spawned)

	if task_data.phase == "anticipation" then
		if task_spawn_allowance <= 0 then
			task_data.phase = "fade"
			task_data.phase_end_t = self._t + self._tweak_data.assault.fade_duration
		elseif self._t > task_data.phase_end_t then
			self._assault_number = self._assault_number + 1

			managers.mission:call_global_event("start_assault")
			managers.hud:start_assault(self._assault_number)
			managers.groupai:dispatch_event("start_assault", self._assault_number)
			self:_set_rescue_state(false)

			task_data.phase = "build"
			task_data.phase_end_t = self._t + self._tweak_data.assault.build_duration
			task_data.is_hesitating = nil

			self:set_assault_mode(true)
			managers.trade:set_trade_countdown(false)
		else
			managers.hud:check_anticipation_voice(task_data.phase_end_t - self._t)
			managers.hud:check_start_anticipation_music(task_data.phase_end_t - self._t)
		end
	elseif task_data.phase == "build" then
		if not self._mga_said_start_assault then
			self._mga_said_start_assault = true
			self:_post_megaphone_event("mga_generic_c")
		end

		if task_spawn_allowance <= 0 then
			task_data.phase = "fade"
			task_data.phase_end_t = self._t + self._tweak_data.assault.fade_duration
		elseif self._t > task_data.phase_end_t then
			local sustain_min = self:_get_difficulty_dependent_value(self._tweak_data.assault.sustain_duration_min)
			local sustain_max = self:_get_difficulty_dependent_value(self._tweak_data.assault.sustain_duration_max)
			local sustain_mul = self:_get_balancing_multiplier(self._tweak_data.assault.sustain_duration_balance_mul)
			local sustain_duration = math.lerp(sustain_min, sustain_max, math.random()) * sustain_mul

			managers.modifiers:run_func("OnEnterSustainPhase", sustain_duration)

			task_data.phase = "sustain"
			task_data.phase_end_t = self._t + sustain_duration
		end
	elseif task_data.phase == "sustain" then
		if not task_data.did_sustain_addend then
			task_data.did_sustain_addend = true
			if self._assault_number >= 2 then
				self:add_difficulty_addend_by_category("on_entered_sustain")
			end
		end

		task_spawn_allowance = managers.modifiers:modify_value("GroupAIStateBesiege:SustainSpawnAllowance", task_spawn_allowance, force_pool)
		if task_spawn_allowance <= 0 then
			task_data.phase = "fade"
			task_data.phase_end_t = self._t + self._tweak_data.assault.fade_duration
		elseif self:assault_phase_end_time() < self._t and not self._hunt_mode then
			task_data.phase = "fade"
			task_data.phase_end_t = self._t + self._tweak_data.assault.fade_duration
		end
	elseif not self._hunt_mode then
		local end_assault
		local min_enemies_left = math.floor(task_data.force * 0.5)
		local enemies_defeated = self:_count_police_force("assault") < min_enemies_left or self._t > task_data.phase_end_t + 100
		if enemies_defeated then
			local drama_pass = self._drama_data.amount < tweak_data.drama.assault_fade_end
			local min_enemies_engaged = math.max(math.ceil(task_data.force * 0.35), 3)
			local engagement_pass = self:_count_criminals_engaged_force(min_enemies_engaged) < min_enemies_engaged

			if task_data.phase_end_t - 8 < self._t and not task_data.said_retreat then
				if drama_pass then
					task_data.said_retreat = true
					self:_police_announce_retreat()
					self:_post_megaphone_event("mga_leave")
				end
			elseif task_data.phase_end_t < self._t and drama_pass and engagement_pass then
				end_assault = true
			end
		end

		if task_data.force_end or end_assault then
			task_data.active = nil
			task_data.phase = nil
			task_data.said_retreat = nil
			task_data.force_end = nil
			local force_regroup = task_data.force_regroup
			task_data.force_regroup = nil

			if self._draw_drama then
				self._draw_drama.assault_hist[#self._draw_drama.assault_hist][2] = self._t
			end

			managers.mission:call_global_event("end_assault")
			self:_begin_regroup_task(force_regroup)
			return
		end
	end

	local primary_target_area = task_data.target_areas[1]
	if self:is_area_safe_assault(primary_target_area) then
		local target_pos = primary_target_area.pos
		local nearest_area, nearest_dis
		for criminal_key, criminal_data in pairs(self._player_criminals) do
			if not criminal_data.status then
				local dis = mvector3.distance_sq(target_pos, criminal_data.m_pos)
				if not nearest_dis or dis < nearest_dis then
					nearest_dis = dis
					nearest_area = self:get_area_from_nav_seg_id(criminal_data.tracker:nav_segment())
				end
			end
		end

		if nearest_area then
			primary_target_area = nearest_area
			task_data.target_areas[1] = nearest_area
		end
	end

	local nr_wanted = task_data.force - self:_count_police_force("assault")
	if task_data.phase == "anticipation" then
		nr_wanted = math.ceil(nr_wanted * 0.7)
	end

	if nr_wanted > 0 and task_data.phase ~= "fade" then
		local used_event
		if task_data.use_spawn_event and task_data.phase ~= "anticipation" then
			task_data.use_spawn_event = false
			used_event = self:_try_use_task_spawn_event(self._t, primary_target_area, "assault")
		end

		if not used_event and not next(self._spawning_groups) then
			self:_check_spawn_timed_groups(primary_target_area, task_data)

			local spawn_group, spawn_group_type = self:_find_spawn_group_near_area(primary_target_area, self._tweak_data.assault.groups, nil, nil, nil)
			if spawn_group then
				self:_spawn_in_group(spawn_group, spawn_group_type, {
					attitude = "avoid",
					pose = "crouch",
					stance = "hos",
					type = "assault_area",
					area = spawn_group.area,
					coarse_path = self:_coarse_path_from_area(spawn_group.area),
				}, task_data)
			end
		end
	end

	if task_data.phase ~= "anticipation" then
		if self._t > task_data.use_smoke_timer then
			task_data.use_smoke = true
		end
		self:detonate_queued_smoke_grenades()
	end

	self:_assign_enemy_groups_to_assault(task_data.phase)
end)

-- Improve reenforce task handling to allow dynamic scaling of dispatch times
function GroupAIStateBesiege:_upd_reenforce_tasks()
	local reenforce_tasks = self._task_data.reenforce.tasks
	local overshot_groups = {}
	local undershot_tasks = {}

	-- Check reenforce tasks
	for i = #reenforce_tasks, 1, -1 do
		local task_data = reenforce_tasks[i]
		local force_settings = task_data.target_area.factors.force
		local force_required = force_settings and force_settings.force or 0
		local force_occupied = 0

		local occupied_groups = {}
		for _, group in pairs(self._groups) do
			if (group.objective.target_area or group.objective.area) == task_data.target_area and group.objective.type == "reenforce_area" then
				local size = group.has_spawned and group.size or group.initial_size
				force_occupied = force_occupied + size
				table.insert(occupied_groups, {
					group = group,
					size = size,
				})
			end
		end

		if force_occupied > force_required then
			table.sort(occupied_groups, function(a, b)
				return a.size < b.size
			end)
			for _, group_data in pairs(occupied_groups) do
				force_occupied = force_occupied - group_data.size
				if force_occupied < force_required then
					break
				else
					table.insert(overshot_groups, group_data.group)
				end
			end
		elseif force_occupied < force_required then
			if not self._task_data.regroup.active and self._task_data.assault.phase ~= "fade" and self:is_area_safe(task_data.target_area) then
				table.insert(undershot_tasks, task_data)
			end
		end

		if force_required == 0 then
			table.remove(reenforce_tasks, i)
		end
	end

	-- Handle areas that need reenforce
	for _, task_data in pairs(undershot_tasks) do
		local overshot_group = table.remove(overshot_groups)
		if overshot_group then
			overshot_group.objective.target_area = task_data.target_area
		elseif self._task_data.reenforce.next_dispatch_t < self._t then
			local spawned

			if task_data.use_spawn_event then
				task_data.use_spawn_event = false
				spawned = self:_try_use_task_spawn_event(self._t, task_data.target_area, "reenforce")
			end

			if not spawned and not next(self._spawning_groups) then
				local spawn_group, spawn_group_type = self:_find_spawn_group_near_area(task_data.target_area, self._tweak_data.reenforce.groups)
				if spawn_group then
					self:_spawn_in_group(spawn_group, spawn_group_type, {
						attitude = "avoid",
						scan = true,
						pose = "stand",
						type = "reenforce_area",
						stance = "hos",
						area = spawn_group.area,
						target_area = task_data.target_area,
					})
					spawned = true
				end
			end

			if spawned then
				--self._task_data.reenforce.next_dispatch_t = self._t + self:_get_difficulty_dependent_value(self._tweak_data.reenforce.interval) / #undershot_tasks
				local undershot_mul = (tweak_data.group_ai.undershot_reenforce_interval_factor or 1) ^ #undershot_tasks
				self._task_data.reenforce.next_dispatch_t = self._t + self:_get_difficulty_dependent_value(self._tweak_data.reenforce.interval) * undershot_mul
				break
			end
		else
			break
		end
	end

	-- Retire overshot groups
	for _, group in pairs(overshot_groups) do
		if group.has_spawned then
			self:_assign_group_to_retire(group)
		end
	end

	self:_assign_enemy_groups_to_reenforce()
end

-- Improve in_place check to prevent enemy groups from getting stuck
-- Moved these functions that were all pretty much identical to a helper function
function GroupAIStateBesiege:_assign_enemy_groups_to_assault(phase)
	self:_assign_enemy_groups_to_task(phase, "assault_area", self._set_assault_objective_to_group)
end

function GroupAIStateBesiege:_assign_enemy_groups_to_recon(phase)
	self:_assign_enemy_groups_to_task(phase, "recon_area", self._set_recon_objective_to_group)
end

function GroupAIStateBesiege:_assign_enemy_groups_to_reenforce(phase)
	self:_assign_enemy_groups_to_task(phase, "reenforce_area", self._set_reenforce_objective_to_group)
end

function GroupAIStateBesiege:_assign_enemy_groups_to_task(phase, objective_type, objective_func)
	for _, group in pairs(self._groups) do
		if group.has_spawned and group.objective.type == objective_type then
			if group.objective.moving_out then
				local done_moving

				for _, u_data in pairs(group.units) do
					local objective = u_data.unit:brain():objective()
					if objective and objective.grp_objective == group.objective then
						if objective.in_place then
							done_moving = true
						else
							done_moving = false
							break
						end
					end
				end

				if done_moving then
					group.objective.moving_out = nil
					group.in_place_t = self._t
					group.objective.moving_in = nil
					if group.objective.assigned_t then
						local say_clear = math.random() < 0.5 and not self:_can_group_see_target(group, nil, 5)
						if not say_clear or not self:_chk_say_group(group, "clear") then
							self:_chk_say_group(group, "ready")
						end
					end
				end
			end

			if not group.objective.moving_in then
				objective_func(self, group, phase)
			end
		end
	end
end

-- Improve and heavily simplify objective assignment code, fix pull back and open fire objectives
-- Basically, a lot of this function was needlessly complex and had oversights or incorrect conditions
Hooks:OverrideFunction(GroupAIStateBesiege, "_set_assault_objective_to_group", function(self, group, phase)
	local phase_is_anticipation = phase == "anticipation"
	local current_objective = group.objective
	local approach, open_fire, pull_back
	local obstructed_area = self:_chk_group_areas_tresspassed(group)
	local leader_u_data, leader_tactics = self:_get_group_leader(group)
	local in_place_duration = group.in_place_t and self._t - group.in_place_t or 0
	local objective_area = current_objective.area

	-- Clear objective tactic if it no longer fits
	if current_objective.tactic and not leader_tactics[current_objective.tactic] then
		current_objective.tactic = nil
	end

	-- Say the assault group spawn voice line
	if current_objective.moving_out and not group.said_moving_out and math.random() < 0.5 then
		group.said_moving_out = self:_chk_say_group(group, "assault_move_out_" .. table.random({ "a", "b", "c", "d" }))
	end

	-- Check deathguard
	if leader_tactics.deathguard and not phase_is_anticipation then
		if current_objective.tactic == "deathguard" then
			local u_data = alive(current_objective.follow_unit) and self._char_criminals[current_objective.follow_unit:key()]
			if u_data and u_data.status and current_objective.area.nav_segs[u_data.seg] then
				return
			else
				objective_area = self:get_area_from_nav_seg_id(leader_tactics.tracker:nav_segment())
				current_objective.moving_out = nil
				current_objective.tactic = nil
			end
		end

		local closest_crim_u_data
		local closest_crim_dis_sq = math.huge
		for _, u_data in pairs(self._char_criminals) do
			if u_data.status then
				local _, _, closest_u_dis_sq = self._get_closest_group_unit_to_pos(u_data.m_pos, group.units)
				if closest_u_dis_sq and closest_u_dis_sq < closest_crim_dis_sq then
					closest_crim_u_data = u_data
					closest_crim_dis_sq = closest_u_dis_sq
				end
			end
		end

		if closest_crim_u_data then
			local coarse_path = managers.navigation:search_coarse({
				id = "GroupAI_deathguard",
				from_tracker = leader_tactics.tracker,
				to_tracker = closest_crim_u_data.tracker,
				access_pos = self._get_group_acces_mask(group),
			})

			if coarse_path then
				self:_chk_say_group(group, "go_go")
				self:_set_objective_to_enemy_group(group, {
					distance = 800,
					type = "assault_area",
					attitude = "engage",
					pose = "stand",
					tactic = "deathguard",
					follow_unit = closest_crim_u_data.unit,
					area = self:get_area_from_nav_seg_id(coarse_path[#coarse_path][1]),
					coarse_path = coarse_path,
				})
				return
			end
		end
	end

	if current_objective.open_fire then
		if not current_objective.moving_out and (leader_tactics.charge or not leader_tactics.ranged_fire or in_place_duration > 10) then
			approach = not self:_can_group_see_target(group, nil, leader_tactics.no_push and 5 or not leader_tactics.charge and 1)
		end
	else
		local spotter_u_data
		if phase_is_anticipation or obstructed_area or leader_tactics.ranged_fire then
			spotter_u_data = self:_can_group_see_target(group, leader_tactics.flank and "optimal" or "far")
		end
		if spotter_u_data then
			if obstructed_area then
				if phase_is_anticipation then
					pull_back = true
				else
					objective_area = obstructed_area
					open_fire = true
				end
			else
				objective_area = self:get_area_from_nav_seg_id(spotter_u_data.tracker:nav_segment())
				open_fire = true
			end
		elseif not current_objective.moving_out then
			approach = true
		end
	end

	if open_fire then
		self:_chk_say_group(group, "open_fire")
		self:_set_objective_to_enemy_group(group, {
			attitude = "engage",
			pose = "stand",
			type = "assault_area",
			stance = "hos",
			open_fire = true,
			tactic = current_objective.tactic,
			area = objective_area,
			coarse_path = self:_coarse_path_from_area(objective_area),
		})
	elseif approach then
		local assault_area, assault_path, assault_from
		local to_search_areas = {
			objective_area,
		}
		local found_areas = {
			[objective_area] = objective_area,
		}
		local group_access_mask = self._get_group_acces_mask(group)
		local flank_chance = 2 -- First is shortest path to criminal, second is first actual flank path

		repeat
			local search_area = table.remove(to_search_areas, 1)
			if not self:is_area_safe_assault(search_area) then
				local flank = leader_tactics.flank and found_areas[search_area] ~= objective_area
				if not flank or math.random() < flank_chance then
					local target_area = flank and found_areas[search_area] or search_area
					local new_assault_path = managers.navigation:search_coarse({
						id = "GroupAI_assault",
						from_seg = objective_area.pos_nav_seg,
						to_seg = target_area.pos_nav_seg,
						access_pos = group_access_mask,
						verify_clbk = callback(self, self, "is_nav_seg_area_safe", { objective_area, target_area }),
					})

					if new_assault_path then
						self:_merge_coarse_path_by_area(new_assault_path)
						assault_path = new_assault_path
						assault_area = search_area
						assault_from = found_areas[search_area]

						if flank then
							found_areas[search_area] = nil
							flank_chance = flank_chance * 0.5
						else
							break
						end
					end
				end
			else
				for _, other_area in pairs(search_area.neighbours) do
					if not found_areas[other_area] then
						table.insert(to_search_areas, other_area)
						found_areas[other_area] = search_area
					end
				end
			end
		until #to_search_areas == 0

		if assault_area and assault_path then
			local push = assault_from == objective_area
			local are_police_comms_ecm_jammed = self:_active_ecm_police_comms_jamm()

			if push then
				-- disable enemy pushes if police comms are jammed with an ECM
				if leader_tactics.no_push or are_police_comms_ecm_jammed then
					return
				end

				if phase_is_anticipation then
					local time_until_phase_end = self._task_data.assault.phase_end_t - self._t
					if not group.said_standby and time_until_phase_end > 3 and in_place_duration > 1 then
						if self._hostage_headcount > 0 then
							group.said_standby = self:_chk_say_group(group, self._assault_number == 0 and "hostage_delay_1" or "hostage_delay_2")
						else
							group.said_standby = self:_chk_say_group(group, "stand_by")
						end
					end
					return
				end

				local detonate_pos
				local c_key = leader_tactics.charge and table.random_key(assault_area.criminal.units)
				if c_key then
					detonate_pos = mvec_cpy(assault_area.criminal.units[c_key].m_pos)
				end

				-- Check which grenade to use to push, grenade use is required for the push to be initiated
				-- If grenade isn't available, push regardless anyway after a short delay
				if not self:_chk_group_use_grenade(assault_area, group, detonate_pos) then
					if not group.ignore_grenade_check_t then
						local push_delay = self:_get_difficulty_dependent_value(self._tweak_data.assault.push_delay)
						local delay = push_delay * (assault_area.hostages and tweak_data.group_ai.hostage_push_delay_mul or 1) * (leader_tactics.charge and 0.5 or 1)
						local num_criminals = table.size(assault_area.criminal.units)
						group.ignore_grenade_check_t = self._t + math.map_range_clamped(num_criminals, 1, 4, delay, delay * 0.75)
						return
					elseif group.ignore_grenade_check_t > self._t then
						local time_until_push = math.min(group.ignore_grenade_check_t, self._task_data.assault.use_smoke_timer) - self._t
						if not group.said_standby and time_until_push > 3 and in_place_duration > 1 then
							group.said_standby = self:_chk_say_group(group, "stand_by")
						end
						return
					end
				end
			else
				-- If we aren't pushing, we go to one area before the criminal area
				while #assault_path > 2 and assault_area.nav_segs[assault_path[#assault_path][1]] do
					table.remove(assault_path)
				end
				assault_area = assault_from
			end

			if not assault_area.hostages or not self:_chk_say_group(group, "watch_background") then
				if flank_chance >= 1 or not self:_chk_say_group(group, "flank") then
					self:_chk_say_group(group, push and "push" or "go_go")
				end
			end

			self:_set_objective_to_enemy_group(group, {
				type = "assault_area",
				stance = "hos",
				area = assault_area,
				coarse_path = assault_path,
				pose = push and "crouch" or "stand",
				attitude = push and "engage" or "avoid",
				moving_in = push,
				open_fire = push,
				pushed = push,
				charge = leader_tactics.charge,
				interrupt_dis = leader_tactics.charge and 0,
			})
		elseif not current_objective.assigned_t and in_place_duration > 15 and not self:_can_group_see_target(group, nil, 5) then
			-- Log and remove groups that get stuck
			local element_id = group.spawn_group_element and group.spawn_group_element._id or 0
			local element_name = group.spawn_group_element and group.spawn_group_element._editor_name or ""
			Eclipse:warn_console(string.format("Group %s spawned from element %u (%s) is stuck, removing it!", group.id, element_id, element_name))

			for _, u_data in pairs(group.units) do
				u_data.unit:brain():set_active(false)
				u_data.unit:set_slot(0)
			end
		end
	elseif pull_back then
		local retreat_area
		for _, u_data in pairs(group.units) do
			local nav_seg_id = u_data.tracker:nav_segment()
			if self:is_nav_seg_safe(nav_seg_id) then
				retreat_area = self:get_area_from_nav_seg_id(nav_seg_id)
				break
			end
		end

		if not retreat_area and current_objective.coarse_path then
			local forwardmost_i_nav_point = self:_get_group_forwardmost_coarse_path_index(group)
			if forwardmost_i_nav_point then
				-- Try retreating to the previous coarse path nav point
				local nav_point = current_objective.coarse_path[forwardmost_i_nav_point - 1] or current_objective.coarse_path[forwardmost_i_nav_point]
				retreat_area = self:get_area_from_nav_seg_id(nav_point[1])
			end
		end

		if retreat_area then
			self:_set_objective_to_enemy_group(group, {
				attitude = "avoid",
				stance = "hos",
				pose = "crouch",
				type = "assault_area",
				area = retreat_area,
				open_fire = true,
				coarse_path = self:_coarse_path_from_area(objective_area),
			})
		end
	end
end)

-- Helper to create a basic coarse path
function GroupAIStateBesiege:_coarse_path_from_area(area)
	return {
		{
			area.pos_nav_seg,
			mvector3.copy(area.pos),
		},
	}
end

-- Helper to check if any group member has visuals on their focus target
function GroupAIStateBesiege:_can_group_see_target(group, limit_range, verified_duration)
	local preferred_range = math.huge
	if limit_range then
		for _, u_data in pairs(group.units) do
			local internal_data = u_data.unit:brain()._logic_data.internal_data
			local weapon_range = internal_data and internal_data.weapon_range
			preferred_range = math.min(preferred_range, weapon_range and weapon_range[limit_range] or 3000)
		end
	end

	local function can_see_target(unit)
		local logic_data = unit:brain()._logic_data

		if not logic_data.objective or logic_data.objective.grp_objective ~= group.objective then
			return
		end

		local focus_enemy = logic_data.attention_obj

		if not focus_enemy or focus_enemy.reaction <= AIAttentionObject.REACT_AIM or focus_enemy.dis > preferred_range then
			return
		end

		return focus_enemy.verified or verified_duration and focus_enemy.verified_t and self._t - focus_enemy.verified_t < verified_duration
	end

	for _, u_data in pairs(group.units) do
		if can_see_target(u_data.unit) then
			return u_data
		end
	end
end

-- Custom group leader helper to also return tactics and fallback to first unit if none of them have ranks
function GroupAIStateBesiege:_get_group_leader(group)
	local leader_u_key, leader_u_data = self._determine_group_leader(group.units)
	if not leader_u_key then
		leader_u_key, leader_u_data = next(group.units)
	end
	local tactics = leader_u_data and leader_u_data.tactics_map or {}
	return leader_u_data, tactics
end

-- Add custom grenade usage function
function GroupAIStateBesiege:_chk_group_use_grenade(assault_area, group, detonate_pos)
	local task_data = self._task_data.assault
	if not task_data.use_smoke then
		return
	end

	local grenade_types = {
		smoke_grenade = (not task_data.smoke_grenade_next_t or task_data.smoke_grenade_next_t < self._t) or nil,
		flash_grenade = (not task_data.flash_grenade_next_t or task_data.flash_grenade_next_t < self._t) or nil,
	}
	local grenade_candidates = {}
	for grenade_type, _ in pairs(grenade_types) do
		for _, u_data in pairs(group.units) do
			if u_data.tactics_map and u_data.tactics_map[grenade_type] then
				table.insert(grenade_candidates, { grenade_type, u_data })
			end
		end
	end

	if #grenade_candidates == 0 then
		return
	end

	local grenade_type, grenade_user = unpack(table.random(grenade_candidates))

	local door_pos
	local detonate_offset, detonate_offset_pos = tmp_vec1, tmp_vec2
	local nav_seg = managers.navigation._nav_segments[grenade_user.tracker:nav_segment()]
	for neighbour_nav_seg_id, door_list in pairs(nav_seg.neighbours) do
		if assault_area.nav_segs[neighbour_nav_seg_id] then
			local random_door = door_list[math.random(#door_list)]
			if type(random_door) == "number" then
				door_pos = managers.navigation._room_doors[random_door].center
			elseif random_door.x then
				door_pos = random_door
			else
				door_pos = random_door:script_data().element:nav_link_end_pos()
			end
			break
		end
	end

	-- Offset grenade a bit to avoid spawning exactly on the player/door
	if detonate_pos and grenade_type == "flash_grenade" then
		mvec_dir(detonate_offset, detonate_pos, door_pos or grenade_user.m_pos)
		mvec_mul(detonate_offset, math.random(200, 400))
	elseif door_pos then
		detonate_pos = door_pos
		mvec_dir(detonate_offset_pos, detonate_pos, assault_area.pos)
		mvec_mul(detonate_offset_pos, math.random(50, 150))
		mvec_dir(detonate_offset, grenade_user.m_pos, assault_area.pos)
		mvec_mul(detonate_offset, math.random(150))
		mvec_add(detonate_offset, detonate_offset_pos)
	else
		return
	end

	mvec_set(detonate_offset_pos, detonate_pos)
	mvec_add(detonate_offset_pos, detonate_offset)

	-- If players camp a specific area for too long, turn a smoke grenade into a teargas grenade instead
	local use_teargas
	local replace_flashbangs = managers.mutators:modify_value("GroupAIStateBesiege:TearGasReplacesFlashbangs", false)
	local valid_grenade = replace_flashbangs or grenade_type == "smoke_grenade"
	local ignore_hostages = managers.mutators:modify_value("GroupAIStateBesiege:TearGasCollateralDamage", false)
	local hostage_check = ignore_hostages or not assault_area.hostages

	if valid_grenade and hostage_check and assault_area.criminal_entered_t and table.size(assault_area.neighbours) <= 2 then
		local teargas_chance_times = tweak_data.group_ai.cs_grenade_chance_times or { 60, 240 }

		local teargas_chance = math.map_range(self._t - assault_area.criminal_entered_t, teargas_chance_times[1], teargas_chance_times[2], 0, 1)
		if math.random() < teargas_chance then
			local teargas_pos = managers.navigation:find_random_position_in_segment(assault_area.pos_nav_seg)
			mvec_lerp(detonate_offset_pos, teargas_pos, assault_area.pos, 0.75)

			local c_key = table.random_key(assault_area.criminal.units)
			if c_key then
				mvec_lerp(detonate_offset_pos, detonate_offset_pos, assault_area.criminal.units[c_key].m_pos, 0.5)
			end

			assault_area.criminal_entered_t = assault_area.criminal_entered_t - teargas_chance_times[2]
			use_teargas = true
		end
	end

	-- Make sure the grenade stays inside AI navigation (on the ground)
	local grenade_tracker = managers.navigation:create_nav_tracker(detonate_offset_pos)
	detonate_pos = grenade_tracker:field_position()
	managers.navigation:destroy_nav_tracker(grenade_tracker)

	if not grenade_user.char_tweak.no_grenade_anim then
		local anim_data = grenade_user.unit:anim_data()
		local harmless = anim_data and (anim_data.hands_back or anim_data.surrender or anim_data.hands_tied)

		if not grenade_user.unit:movement():chk_action_forbidden("interact") and not harmless then
			if grenade_user.unit:movement():play_redirect("throw_grenade") then
				grenade_user.unit:brain():action_request({
					type = "stand",
					body_part = 4,
				})
				managers.network:session():send_to_peers_synched("play_distance_interact_redirect", grenade_user.unit, "throw_grenade")
			end
		end
	end

	local timeout
	if use_teargas then
		self:detonate_cs_grenade(detonate_pos, mvec_cpy(grenade_user.m_pos), tweak_data.group_ai.cs_grenade_lifetime or 25)

		timeout = tweak_data.group_ai.cs_grenade_timeout or tweak_data.group_ai.smoke_and_flash_grenade_timeout
	else
		if grenade_type == "flash_grenade" and grenade_user.char_tweak.chatter.flash_grenade then
			self:chk_say_enemy_chatter(grenade_user.unit, grenade_user.m_pos, "flash_grenade")
		elseif grenade_type == "smoke_grenade" and grenade_user.char_tweak.chatter.smoke then
			self:chk_say_enemy_chatter(grenade_user.unit, grenade_user.m_pos, "smoke")
		end

		self:detonate_smoke_grenade(detonate_pos, mvec_cpy(grenade_user.m_pos), tweak_data.group_ai[grenade_type .. "_lifetime"] or 10, grenade_type == "flash_grenade", false)

		timeout = tweak_data.group_ai[grenade_type .. "_timeout"] or tweak_data.group_ai.smoke_and_flash_grenade_timeout
	end

	local min_grenade_timeout = self:_get_difficulty_dependent_value(tweak_data.group_ai.min_grenade_timeout)

	task_data.use_smoke = false

	-- Minimum grenade cooldown
	task_data.use_smoke_timer = self._t + min_grenade_timeout
	-- Individual grenade cooldowns
	task_data[grenade_type .. "_next_t"] = self._t + math.lerp(timeout[1], timeout[2], math.random())

	return true
end

-- Keep recon groups around during anticipation
-- Making them retreat only afterwards gives them more time to complete their objectives
local _assign_recon_groups_to_retire_original = GroupAIStateBesiege._assign_recon_groups_to_retire
function GroupAIStateBesiege:_assign_recon_groups_to_retire(...)
	if not self._rescue_allowed then
		return _assign_recon_groups_to_retire_original(self, ...)
	end
end

-- Tweak importance of spawn group distance in spawn group weight based on the groups to spawn
-- Also slightly optimized this function to properly check all areas
function GroupAIStateBesiege:_find_spawn_group_near_area(target_area, allowed_groups, target_pos, max_dis, verify_clbk, timed)
	if allowed_groups == self._tweak_data.assault.groups then
		if self:_is_objective_type_on_cooldown("assault_area") then
			return
		end
	elseif allowed_groups == self._tweak_data.recon.groups then
		if self:_is_objective_type_on_cooldown("recon_area") then
			return
		end
	elseif allowed_groups == self._tweak_data.reenforce.groups then
		if self:_is_objective_type_on_cooldown("reenforce_area") then
			return
		end
	end

	target_pos = target_pos or target_area.pos
	max_dis = max_dis or math.huge

	local t = self._t
	local valid_spawn_groups = {}
	local valid_spawn_group_distances = {}
	local shortest_dis = math.huge
	local longest_dis = -math.huge

	for _, area in pairs(self._area_data) do
		local spawn_groups = area.spawn_groups
		if spawn_groups then
			for _, spawn_group in ipairs(spawn_groups) do
				if spawn_group.delay_t <= t and (not verify_clbk or verify_clbk(spawn_group)) then
					local dis_id = tostring(spawn_group.nav_seg) .. "-" .. tostring(target_area.pos_nav_seg)

					if not self._graph_distance_cache[dis_id] then
						local path = managers.navigation:search_coarse({
							access_pos = "swat",
							from_seg = spawn_group.nav_seg,
							to_seg = target_area.pos_nav_seg,
							id = dis_id,
						})

						if path and #path >= 2 then
							local dis = 0
							local current = spawn_group.pos
							for i = 2, #path do
								local nxt = path[i][2]
								if current and nxt then
									dis = dis + mvec_dis(current, nxt)
								end
								current = nxt
							end
							self._graph_distance_cache[dis_id] = dis
						end
					end

					local my_dis = self._graph_distance_cache[dis_id]
					if my_dis and my_dis < max_dis then
						local spawn_group_id = spawn_group.mission_element:id()
						valid_spawn_groups[spawn_group_id] = spawn_group
						valid_spawn_group_distances[spawn_group_id] = my_dis
						shortest_dis = my_dis < shortest_dis and my_dis or shortest_dis
						longest_dis = my_dis > longest_dis and my_dis or longest_dis
					end
				end
			end
		end
	end

	if not next(valid_spawn_group_distances) then
		return
	end

	local total_weight = 0
	local candidate_groups = {}
	local low_weight = allowed_groups == self._tweak_data.reenforce.groups and 0.1 or allowed_groups == self._tweak_data.recon.groups and 0.4 or 0.7
	local single_choice = longest_dis == shortest_dis
	for i, dis in pairs(valid_spawn_group_distances) do
		local my_wgt = single_choice and 1 or math.map_range(dis, shortest_dis, longest_dis, 1, low_weight)
		local my_spawn_group = valid_spawn_groups[i]
		local my_group_types = my_spawn_group.mission_element:spawn_groups()
		my_spawn_group.distance = dis
		total_weight = total_weight + self:_choose_best_groups(candidate_groups, my_spawn_group, my_group_types, allowed_groups, my_wgt, timed)
	end

	if total_weight == 0 then
		return
	end

	return self:_choose_best_group(candidate_groups, total_weight)
end

-- Reorder task updates so groups that have finished spawning immediately get their objectives instead of waiting for the next update
function GroupAIStateBesiege:_upd_police_activity()
	if self._police_activity_blocked or not self._ai_enabled then
		return
	end

	self:_upd_SO()
	self:_upd_grp_SO()

	if not self._enemy_weapons_hot then
		return
	end

	self:_claculate_drama_value()

	self:_check_spawn_phalanx()
	self:_check_phalanx_group_has_spawned()
	self:_check_phalanx_damage_reduction_increase()

	-- Do _upd_group_spawning and _begin_new_tasks before the various task updates
	self:_upd_group_spawning()
	self:_begin_new_tasks()
	self:_upd_regroup_task()
	self:_upd_reenforce_tasks()
	self:_upd_recon_tasks()
	self:_upd_assault_task()
	self:_upd_groups()
end

-- Update police activity in consistent intervals
-- Don't use the task queue for it since this function is called in GroupAIStateBesiege:update anyways
function GroupAIStateBesiege:_queue_police_upd_task()
	if self._t >= self._next_police_upd_task then
		self._next_police_upd_task = self._t + 1
		self:_upd_police_activity()
	end
end

-- Overhaul group spawning and fix forced group spawns not actually forcing the entire group to spawn
-- Group spawning now always spawns the entire group at once but uses a cooldown that prevents any group spawns of the same type for a short duration
-- The special limit check is now done earlier to prevent groups that can't actually spawn from being picked and wasting a spawn cycle
function GroupAIStateBesiege:force_spawn_group(group, group_types, guarantee)
	if not self._ai_enabled then
		return
	end

	local best_groups = {}
	local total_weight = self:_choose_best_groups(best_groups, group, group_types, self._tweak_data[self._task_data.assault.active and "assault" or "reenforce"].groups, 1)
	if total_weight <= 0 and not guarantee then
		return
	end

	local spawn_group, spawn_group_type = self:_choose_best_group(best_groups, total_weight or 1)
	if not spawn_group then
		return
	end

	local grp_objective = {
		attitude = "avoid",
		stance = "hos",
		pose = "crouch",
		type = "assault_area",
		area = spawn_group.area,
		coarse_path = self:_coarse_path_from_area(spawn_group.area),
	}

	if self:_spawn_in_group(spawn_group, spawn_group_type, grp_objective) then
		self:_perform_group_spawning(self._spawning_groups[#self._spawning_groups], true)
	end
end

function GroupAIStateBesiege:_is_objective_type_on_cooldown(type)
	return self._next_group_spawn_t[type] and self._next_group_spawn_t[type] > self._t
end

function GroupAIStateBesiege:_set_objective_type_cooldown(type, cooldown)
	self._next_group_spawn_t[type] = self._t + cooldown
end

function GroupAIStateBesiege:_upd_group_spawning()
	if self._spawning_groups[1] then
		self:_perform_group_spawning(self._spawning_groups[1])
	end
end

-- Scale the spawn rate based on drama, diff, and player count
function GroupAIStateBesiege:spawn_rate()
	local spawn_rate_balance_mul = self:_get_balancing_multiplier(self._tweak_data.assault.spawn_rate_balance_mul, tweak_data.group_ai.team_ai_balance_mul_weights.spawn_rate)
	local spawn_rate_drama_mul = self:_get_drama_weight_mul("spawn_rate")

	local are_police_comms_ecm_jammed, jammed_police_comms_mul = self:_active_ecm_police_comms_jamm()
	local police_comms_mul = are_police_comms_ecm_jammed and jammed_police_comms_mul or 1

	return self:_get_difficulty_dependent_value(self._tweak_data.assault.spawn_rate) * spawn_rate_drama_mul * spawn_rate_balance_mul * police_comms_mul
end

function GroupAIStateBesiege:_perform_group_spawning(spawn_task, force)
	local produce_data = {
		name = true,
		spawn_ai = {},
	}
	local unit_categories = tweak_data.group_ai.unit_categories
	local current_unit_type = tweak_data.levels:get_ai_group_type()
	local skip_delays = force or spawn_task.group.size > 0

	local function _try_spawn_unit(u_type_name, spawn_entry)
		local u_category = unit_categories[u_type_name]
		if not u_category then
			Eclipse:error_console("Unit category %s does not exist", u_type_name)
			return true
		end

		local hopeless = true
		for _, sp_data in ipairs(spawn_task.spawn_group.spawn_pts) do
			local has_access = sp_data.accessibility == "any" or u_category.access[sp_data.accessibility]
			if has_access and (not sp_data.amount or sp_data.amount > 0) and sp_data.mission_element:enabled() then
				hopeless = false

				if (skip_delays and sp_data.delay_t - sp_data.interval or sp_data.delay_t) < self._t then
					produce_data.name = table.random(u_category.unit_types[current_unit_type])
					produce_data.name = managers.modifiers:modify_value("GroupAIStateBesiege:SpawningUnit", produce_data.name)

					local spawned_unit = sp_data.mission_element:produce(produce_data)
					if not alive(spawned_unit) then
						Eclipse:error_console("Spawn group %s failed to spawn unit %s", spawn_task.spawn_group.id, u_type_name)
						return true
					end

					local objective
					if spawn_task.objective then
						objective = self.clone_objective(spawn_task.objective)
					else
						objective = spawn_task.group.objective.element:get_random_SO(spawned_unit)

						if not objective then
							spawned_unit:set_slot(0)
							return true
						end

						objective.grp_objective = spawn_task.group.objective
					end

					local u_key = spawned_unit:key()
					local u_data = self._police[u_key]

					-- TODO: check if this doesn't cause issues with fixed timed groups
					self:set_enemy_assigned(objective.area, u_key)

					if spawn_entry.tactics then
						u_data.tactics = spawn_entry.tactics
						u_data.tactics_map = table.list_to_set(spawn_entry.tactics)
					end

					spawned_unit:brain():set_spawn_entry(spawn_entry, u_data.tactics_map)

					u_data.rank = spawn_entry.rank
					u_data.spawn_group = spawn_task.spawn_group

					-- TODO: check if this doesn't cause issues with fixed timed groups
					self:_add_group_member(spawn_task.group, u_key)

					if spawned_unit:brain():is_available_for_assignment(objective) then
						if objective.element then
							objective.element:clbk_objective_administered(spawned_unit)
						end
						spawned_unit:brain():set_objective(objective)
					else
						spawned_unit:brain():set_followup_objective(objective)
					end

					if spawn_task.ai_task then
						spawn_task.ai_task.force_spawned = spawn_task.ai_task.force_spawned + 1
						spawned_unit:brain()._logic_data.spawned_in_phase = spawn_task.ai_task.phase
					end

					sp_data.delay_t = self._t + sp_data.interval

					if sp_data.amount then
						sp_data.amount = sp_data.amount - 1
					end

					return true
				end
			end
		end

		if hopeless then
			Eclipse:warn_console("Spawn group %s could not spawn unit %s", spawn_task.spawn_group.id, u_type_name)
			return true
		end
	end

	-- How is there no assigned team :sob:
	if not (spawn_task.group.team and spawn_task.group.team.id) then
		local team_id = tweak_data.levels:get_default_team_ID("combatant")
		spawn_task.group.team = tweak_data.levels:get_team_setup()[team_id]
		spawn_task.group.team.id = team_id
	end

	-- Try spawning units that are picky about their access first
	for u_type_name, spawn_info in pairs(spawn_task.units_remaining) do
		if not unit_categories[u_type_name].access.acrobatic then
			for _ = spawn_info.amount, 1, -1 do
				if _try_spawn_unit(u_type_name, spawn_info.spawn_entry) then
					spawn_info.amount = spawn_info.amount - 1
				else
					break
				end
			end
		end
	end

	local complete = true
	for u_type_name, spawn_info in pairs(spawn_task.units_remaining) do
		for _ = spawn_info.amount, 1, -1 do
			if _try_spawn_unit(u_type_name, spawn_info.spawn_entry) then
				spawn_info.amount = spawn_info.amount - 1
			else
				complete = false
				break
			end
		end
	end

	-- If there are still units to spawn, return and try spawning the rest in the next call
	if not complete then
		return
	end

	table.delete(self._spawning_groups, spawn_task)

	spawn_task.group.has_spawned = true
	if spawn_task.group.size <= 0 then
		self._groups[spawn_task.group.id] = nil
	end

	self:_set_objective_type_cooldown(spawn_task.group.objective.type, self:spawn_rate() * spawn_task.group.size)
end

local function spawn_group_id(spawn_group)
	return spawn_group.mission_element:id()
end

function GroupAIStateBesiege:_spawn_in_group(spawn_group, spawn_group_type, grp_objective, ai_task, timed_desc)
	local spawn_group_desc
	local tactics
	if timed_desc then
		spawn_group_desc = timed_desc
		tactics = tweak_data.group_ai._timed_tactics or {}
	else
		spawn_group_desc = tweak_data.group_ai.enemy_spawn_groups[spawn_group_type]
		tactics = tweak_data.group_ai._tactics or {}
	end

	local wanted_nr_units
	if spawn_group_desc.amount_weighted then
		local amount_selector = EclipseWeightedSelector:new()
		for amount, weight in pairs(spawn_group_desc.amount_weighted) do
			amount_selector:add(amount, weight)
		end
		wanted_nr_units = amount_selector:select()
	elseif type(spawn_group_desc.amount) == "number" then
		wanted_nr_units = spawn_group_desc.amount
	else
		wanted_nr_units = math.random(spawn_group_desc.amount[1], spawn_group_desc.amount[2])
	end

	local valid_unit_types = deep_clone(spawn_group_desc.spawn)
	local total_weight = 0
	local group_size = 0
	local spawn_task = {
		objective = not grp_objective.element and self._create_objective_from_group_objective(grp_objective),
		units_remaining = {},
		spawn_group = spawn_group,
		spawn_group_type = spawn_group_type,
		ai_task = ai_task,
		timed = timed_desc and true,
	}

	local function check_special_limit_reached(unit)
		local category = tweak_data.group_ai.unit_categories[unit]
		local special_type = category and category.special_type

		return special_type and managers.job:current_spawn_limit(special_type) <= self:_get_special_unit_type_count(special_type)
	end

	local function get_random_unit(random_units)
		for k, v in pairs(random_units) do
			local k_is_number = type(k) == "number"
			local unit = k_is_number and v or k
			if check_special_limit_reached(unit) then
				if k_is_number then
					table.remove(random_units, k)
				else
					random_units[k] = nil
				end
			end
		end
		return weighted_selector(random_units):select()
	end

	for _, spawn_entry in pairs(valid_unit_types) do
		if spawn_entry.random_tactics then
			tactic_str = weighted_selector(spawn_entry.random_tactics):select()
			spawn_entry.tactics = tactics[tactic_str] or spawn_entry.tactics
		end

		if spawn_entry.random_unit then
			spawn_entry.unit = get_random_unit(spawn_entry.random_unit) or spawn_entry.unit
		end

		local freq_by_diff = spawn_entry.freq_by_diff
		if freq_by_diff then
			spawn_entry.freq = self:_get_difficulty_dependent_value(freq_by_diff)
		end

		if spawn_entry.freq_balance_mul then
			spawn_entry.freq = spawn_entry.freq * self:_get_balancing_multiplier(spawn_entry.freq_balance_mul, tweak_data.group_ai.team_ai_balance_mul_weights.freq)
		end

		if spawn_entry.drama_category then
			spawn_entry.freq = spawn_entry.freq * self:_get_drama_weight_mul(spawn_entry.drama_category)
		else
			local category = tweak_data.group_ai.unit_categories[spawn_entry.unit]
			spawn_entry.freq = spawn_entry.freq * self:_get_drama_weight_mul(category.drama_category or category.special_type)
		end
	end

	table.insert(self._spawning_groups, spawn_task)

	local function _add_unit_type_to_spawn_task(i, spawn_entry)
		local add_amount = 1
		if spawn_entry.amount_min then
			add_amount = math.max(spawn_entry.amount_min, add_amount)
			spawn_entry.amount_min = nil
		end

		if wanted_nr_units < add_amount then
			add_amount = wanted_nr_units
			Eclipse:warn_console("Can not satisfy amount_min for unit category %s in spawn group type %s", spawn_entry.unit, spawn_group_type)
		end

		spawn_task.units_remaining[spawn_entry.unit] = spawn_task.units_remaining[spawn_entry.unit] or {
			amount = 0,
			spawn_entry = spawn_entry,
		}
		spawn_task.units_remaining[spawn_entry.unit].amount = spawn_task.units_remaining[spawn_entry.unit].amount + add_amount

		group_size = group_size + add_amount
		wanted_nr_units = wanted_nr_units - add_amount

		if spawn_entry.amount_max then
			if add_amount >= spawn_entry.amount_max then
				table.remove(valid_unit_types, i)
				total_weight = total_weight - spawn_entry.freq
				return true
			else
				spawn_entry.amount_max = spawn_entry.amount_max - add_amount
			end
		end
	end

	local i = 1
	while wanted_nr_units > 0 and i <= #valid_unit_types do
		local spawn_entry = valid_unit_types[i]

		total_weight = total_weight + spawn_entry.freq

		local entry_removed = spawn_entry.amount_min and spawn_entry.amount_min > 0 and _add_unit_type_to_spawn_task(i, spawn_entry)
		if not entry_removed then
			i = i + 1
		end
	end

	local unit_categories = tweak_data.group_ai.unit_categories
	while wanted_nr_units > 0 and #valid_unit_types > 0 do
		local roll = math.random() * total_weight
		local rand_entry

		i = 1
		repeat
			rand_entry = valid_unit_types[i]

			roll = roll - rand_entry.freq
			i = i + 1
		until roll <= 0

		local cat_data = unit_categories[rand_entry.unit]
		local special_type = cat_data and not cat_data.is_captain and cat_data.special_type

		if special_type and managers.job:current_spawn_limit(special_type) <= self:_get_special_unit_type_count(special_type) then
			table.remove(valid_unit_types, i - 1)
			total_weight = total_weight - rand_entry.freq
		else
			_add_unit_type_to_spawn_task(i - 1, rand_entry)
		end
	end

	local group = self:_create_group({
		size = group_size,
		type = spawn_group_type,
	})

	group.objective = grp_objective
	group.objective.moving_out = true
	group.team = self._teams[spawn_group.team_id or tweak_data.levels:get_default_team_ID("combatant")]
	group.spawn_group_element = spawn_group.mission_element

	spawn_task.group = group

	return group
end

function GroupAIStateBesiege:_get_drama_weight_mul(category)
	local drama_category_data = tweak_data.drama.drama_weight_muls[category]
	if not drama_category_data then
		return 1
	end
	local current_drama = self._drama_data.amount
	local min_drama, max_drama, min_mul, max_mul
	local sorted_keys = table.map_keys(drama_category_data)
	for _, drama in ipairs(sorted_keys) do
		if not min_drama or drama < current_drama then
			min_drama = drama
			min_mul = drama_category_data[drama]
		end
	end
	for _, drama in table.reverse_ipairs(sorted_keys) do
		if not max_drama or drama > current_drama then
			max_drama = drama
			max_mul = drama_category_data[drama]
		end
	end
	if min_mul == max_mul then
		return min_mul or 1
	end
	return math.map_range_clamped(current_drama, min_drama, max_drama, min_mul, max_mul)
end

-- Improve bot reaction time after exiting travel logic
local on_defend_travel_end_original = GroupAIStateBesiege.on_defend_travel_end
function GroupAIStateBesiege:on_defend_travel_end(unit, ...)
	if not self:is_unit_team_AI(unit) then
		return on_defend_travel_end_original(self, unit, ...)
	end
end

-- TODO: more modifications for timed group bullshit
function GroupAIStateBesiege:_choose_best_groups(best_groups, group, group_types, allowed_groups, weight, timed)
	local total_weight = 0
	local spawn_groups = tweak_data.group_ai.enemy_spawn_groups
	local unit_categories = tweak_data.group_ai.unit_categories

	for _, group_type in ipairs(group_types) do
		local spawn_group_desc = spawn_groups[group_type]
		local cat_weights = allowed_groups[group_type]
		if not cat_weights then
			-- Nothing
		elseif spawn_group_desc then
			for _, spawn_entry in ipairs(spawn_group_desc.spawn) do
				local cat_data = unit_categories[spawn_entry.unit]
				local special_type = cat_data and not cat_data.is_captain and cat_data.special_type
				if special_type and managers.job:current_spawn_limit(special_type) < self:_get_special_unit_type_count(special_type) + (spawn_entry.amount_min or 0) then
					cat_weights = nil
					break
				end
			end

			if cat_weights then
				local cat_weight = self:_get_difficulty_dependent_value(cat_weights) * self:_get_drama_weight_mul(spawn_group_desc.drama_category)
				local mod_weight = weight * cat_weight

				table.insert(best_groups, {
					group = group,
					group_type = group_type,
					wght = mod_weight,
					cat_weight = cat_weight,
					dis_weight = weight,
				})

				total_weight = total_weight + mod_weight
			end
		elseif timed then
			table.insert(best_groups, {
				group = group,
				group_type = group_type,
				wght = weight,
				cat_weight = 1,
				dis_weight = weight,
			})

			total_weight = total_weight + weight
		end
	end

	return total_weight
end

-- Make a generic group voice function instead of individual ones and make retiring groups play retreat lines
function GroupAIStateBesiege:_chk_say_group(group, chatter_type)
	for _, u_data in pairs(group.units) do
		if alive(u_data.unit) and not u_data.unit:brain():is_current_logic("intimidated") and not u_data.unit:character_damage():dead() then
			if u_data.char_tweak.chatter[chatter_type] and self:chk_say_enemy_chatter(u_data.unit, u_data.m_pos, chatter_type) then
				return true
			end
		end
	end
end

-- Redistribute enemies that lost their shielding unit to shield tactic groups with free spots
Hooks:PreHook(GroupAIStateBesiege, "_upd_groups", "eclipse__upd_groups", function(self)
	local function needs_shield(group)
		if not group.has_spawned then
			return false
		end
		local want_shield = false
		for _, u_data in pairs(group.units) do
			if not u_data.tactics_map then
			elseif u_data.tactics_map.shield then
				return false
			elseif u_data.tactics_map.shield_cover then
				want_shield = true
			end
		end
		return want_shield
	end

	local function is_valid_shield_group(group, team, objective, area)
		if not group.has_spawned or group.size >= math.max(group.initial_size, 3) then
			return false
		elseif team and group.team.id ~= team.id and not group.team.friends[team.id] and not team.friends[group.team.id] then
			return false
		elseif objective and group.objective and objective.type ~= group.objective.type then
			return false
		end
		for _, s_data in pairs(group.units) do
			if s_data.tactics_map and s_data.tactics_map.shield then
				local nav_seg = s_data.unit:movement():nav_tracker():nav_segment()
				if area.nav_segs[nav_seg] then
					return true
				end
				for _, v in pairs(area.neighbours) do
					if v.nav_segs[nav_seg] then
						return true
					end
				end
			end
		end
	end

	local function get_shield_group(u_data, objective)
		local area = self:get_area_from_nav_seg_id(u_data.unit:movement():nav_tracker():nav_segment())
		local team = u_data.unit:movement():team()
		for _, group in pairs(self._groups) do
			if is_valid_shield_group(group, team, objective, area) then
				return group
			end
		end
	end

	for _, group in pairs(self._groups) do
		if needs_shield(group) then
			for u_key, u_data in pairs(group.units) do
				if u_data.tactics_map and u_data.tactics_map.shield_cover then
					local shield_group = get_shield_group(u_data, group.objective)
					if shield_group then
						self:_remove_group_member(group, u_key, false)
						self:_add_group_member(shield_group, u_key)
						self:set_enemy_assigned(shield_group.objective and shield_group.objective.area, u_key)
					end
				end
			end
		end
	end
end)

-- When scripted spawns are assigned to group ai, use a generic group type instead of using their category as type
-- This ensures they are not retired immediatley cause they are not part of assault/recon group types
Hooks:OverrideFunction(GroupAIStateBesiege, "assign_enemy_to_group_ai", function(self, unit, team_id)
	local area = self:get_area_from_nav_seg_id(unit:movement():nav_tracker():nav_segment())
	local grp_objective = {
		type = self._task_data.assault.active and "assault_area" or "recon_area",
		area = area,
		moving_out = false,
	}

	local objective = unit:brain():objective()
	if objective then
		grp_objective.area = objective.area or objective.nav_seg and self:get_area_from_nav_seg_id(objective.nav_seg) or grp_objective.area
		objective.grp_objective = grp_objective
	end

	local group = self:_create_group({
		size = 1,
		type = self._task_data.assault.active and "custom_assault" or "custom_recon",
	})
	group.team = self._teams[team_id]
	group.objective = grp_objective
	group.has_spawned = true

	self:_add_group_member(group, unit:key())
	self:set_enemy_assigned(area, unit:key())
end)

-- Fix for potential crash when a group objective does not have a coarse path
local _get_group_forwardmost_coarse_path_index_original = GroupAIStateBesiege._get_group_forwardmost_coarse_path_index
function GroupAIStateBesiege:_get_group_forwardmost_coarse_path_index(group, ...)
	if group.objective and group.objective.coarse_path then
		return _get_group_forwardmost_coarse_path_index_original(self, group, ...)
	end
end

-- Simplify reenforce objective assignment and prevent them from being stuck at spawn
Hooks:OverrideFunction(GroupAIStateBesiege, "_set_reenforce_objective_to_group", function(self, group)
	if not group.has_spawned then
		return
	end

	if group.obstructed_t and group.obstructed_t > self._t then
		return
	end

	local current_objective = group.objective
	local objective_area = current_objective.area
	local target_area = current_objective.target_area
	if not target_area or current_objective.moving_out or objective_area == target_area then
		return
	end

	local obstructed
	local search_params = {
		id = "GroupAI_reenforce",
		from_seg = objective_area.pos_nav_seg,
		to_seg = target_area.pos_nav_seg,
		access_pos = self._get_group_acces_mask(group),
		verify_clbk = callback(self, self, "is_nav_seg_area_safe", { objective_area, target_area }),
	}

	local coarse_path = managers.navigation:search_coarse(search_params)
	if coarse_path then
		self:_merge_coarse_path_by_area(coarse_path)
	elseif current_objective.obstructed then
		group.obstructed_t = self._t + 6
		return
	else
		search_params.verify_clbk = nil
		coarse_path = managers.navigation:search_coarse(search_params)

		if not coarse_path then
			return
		end

		self:_merge_coarse_path_by_area(coarse_path)

		local is_safe = true
		for i = 1, #coarse_path do
			if is_safe then
				is_safe = self:is_nav_seg_safe(coarse_path[i][1])
			else
				table.remove(coarse_path)
			end
		end

		if #coarse_path <= 2 then
			return
		end

		obstructed = true
	end

	local move_in = objective_area.neighbours[target_area.id]
	if not move_in then
		table.remove(coarse_path)
	elseif next(target_area.criminal.units) then
		-- disable enemy pushes if police comms are jammed with an ECM
		local are_police_comms_ecm_jammed = self:_active_ecm_police_comms_jamm()
		local leader_u_data, leader_tactics = self:_get_group_leader(group)
		local in_place_duration = group.in_place_t and self._t - group.in_place_t or 0
		if leader_tactics.no_push or are_police_comms_ecm_jammed then
			move_in = false
		elseif self:_can_group_see_target(group, "close") then
			move_in = false
		elseif not self:_chk_group_use_grenade(target_area, group) then
			local push_delay = self:_get_difficulty_dependent_value(self._tweak_data.assault.push_delay)

			if in_place_duration < push_delay * 0.5 then
				move_in = false
			end
		end
		if not move_in then
			if not group.said_standby then
				group.said_standby = self:_chk_say_group(group, "stand_by")
			end
			return
		end
	end

	self:_chk_say_group(group, "go_go")
	self:_set_objective_to_enemy_group(group, {
		scan = true,
		pose = move_in and "crouch" or "stand",
		type = "reenforce_area",
		stance = "hos",
		attitude = move_in and "engage" or "avoid",
		moving_in = move_in and true,
		obstructed = obstructed,
		area = self:get_area_from_nav_seg_id(coarse_path[#coarse_path][1]),
		target_area = target_area,
		coarse_path = coarse_path,
	})
end)

-- Simplify and improve recon objective assignment
Hooks:OverrideFunction(GroupAIStateBesiege, "_set_recon_objective_to_group", function(self, group)
	if not group.has_spawned then
		return
	end

	local current_objective = group.objective
	local objective_area = current_objective.area
	local target_area = current_objective.target_area or objective_area
	if target_area and (target_area.loot or target_area.hostages) then
		if current_objective.moving_out then
			if not current_objective.coarse_path then
				return
			end

			local safe = true
			local forwardmost_i_nav_point = self:_get_group_forwardmost_coarse_path_index(group) or #current_objective.coarse_path
			for i = forwardmost_i_nav_point + 1, #current_objective.coarse_path do
				if not self:is_nav_seg_safe(current_objective.coarse_path[i][1]) then
					objective_area = self:get_area_from_nav_seg_id(current_objective.coarse_path[forwardmost_i_nav_point][1])
					safe = false
					break
				end
			end

			if safe then
				return
			end
		elseif objective_area == target_area then
			return
		end
	end

	-- Say the recon group spawn voice line
	if current_objective.moving_out and not group.said_moving_out and math.random() < 0.75 then
		group.said_moving_out = self:_chk_say_group(group, "recon_move_out_" .. table.random({ "a", "b", "c", "d" }))
	end

	local coarse_path
	local to_search_areas = {
		objective_area,
	}
	local found_areas = {
		[objective_area] = objective_area,
	}
	local group_access_mask = self._get_group_acces_mask(group)

	local base_score = 1
	local target_area_score = math.huge

	local function area_score(area, base)
		if not area or not area.loot and not area.hostages then
			return math.huge
		end
		local score = base + table.size(area.police.units)
		if next(area.criminal.units) then
			score = score * 1.5
		end
		if area == target_area then
			score = score * 0.75
		end
		return score
	end

	repeat
		local search_area = table.remove(to_search_areas, 1)
		local search_area_score = area_score(search_area, base_score)

		if search_area_score < target_area_score then
			local new_recon_path = managers.navigation:search_coarse({
				id = "GroupAI_recon",
				from_seg = objective_area.pos_nav_seg,
				to_seg = search_area.pos_nav_seg,
				access_pos = group_access_mask,
				verify_clbk = callback(self, self, "is_nav_seg_area_safe", { objective_area, search_area }),
			})

			if new_recon_path then
				self:_merge_coarse_path_by_area(new_recon_path)
				coarse_path = new_recon_path
				target_area = search_area
				target_area_score = search_area_score
			end
		end

		if not next(search_area.criminal.units) then
			for _, other_area in pairs(search_area.neighbours) do
				if not found_areas[other_area] then
					table.insert(to_search_areas, other_area)
					found_areas[other_area] = search_area
				end
			end
		end

		base_score = base_score + 1
	until #to_search_areas == 0

	if not coarse_path then
		return
	end

	local move_in = objective_area.neighbours[target_area.id]
	if not move_in then
		table.remove(coarse_path)
	elseif next(target_area.criminal.units) then
		local are_police_comms_ecm_jammed = self:_active_ecm_police_comms_jamm()
		local leader_u_data, leader_tactics = self:_get_group_leader(group)
		local in_place_duration = group.in_place_t and self._t - group.in_place_t or 0
		if leader_u_data.no_push or are_police_comms_ecm_jammed then
			move_in = false
		elseif self:_can_group_see_target(group, "close") then
			move_in = false
		elseif not self:_chk_group_use_grenade(target_area, group) then
			local push_delay = self:_get_difficulty_dependent_value(self._tweak_data.assault.push_delay)

			if in_place_duration < push_delay * 0.5 then
				move_in = false
			end
		end
		if not move_in then
			if not group.said_standby then
				if target_area.hostages then
					group.said_standby = self:_chk_say_group(group, self._assault_number == 0 and "hostage_delay_1" or "hostage_delay_2")
				else
					group.said_standby = self:_chk_say_group(group, "stand_by")
				end
			end
			return
		end
	end

	self:_chk_say_group(group, target_area.hostages and "get_hostages" or "get_loot")
	self:_set_objective_to_enemy_group(group, {
		scan = true,
		type = "recon_area",
		stance = "hos",
		pose = move_in and "crouch" or "stand",
		attitude = "avoid",
		moving_in = move_in,
		area = self:get_area_from_nav_seg_id(coarse_path[#coarse_path][1]),
		target_area = target_area,
		coarse_path = coarse_path,
	})
end)

-- Tweak how flee points are chosen for group retirements
Hooks:OverrideFunction(GroupAIStateBesiege, "_assign_group_to_retire", function(self, group)
	local objective_area = group.objective.area
	local to_search_areas = {
		objective_area,
	}
	local found_areas = {
		[objective_area] = true,
	}
	local group_access_mask = self._get_group_acces_mask(group)

	local retire_area, retire_pos, retire_path
	repeat
		local search_area = table.remove(to_search_areas, 1)
		local flee_point = search_area.flee_points and search_area.flee_points[table.random_key(search_area.flee_points)]
		if flee_point then
			local coarse_path = managers.navigation:search_coarse({
				id = "GroupAI_retire",
				from_seg = group.objective.area.pos_nav_seg,
				to_seg = search_area.pos_nav_seg,
				access_pos = group_access_mask,
				verify_clbk = callback(self, self, "is_nav_seg_area_safe", { objective_area, search_area }),
			})

			if coarse_path then
				retire_area = search_area
				retire_pos = flee_point.pos
				retire_path = coarse_path
				break
			elseif not retire_path then
				retire_area = search_area
				retire_pos = flee_point.pos
				retire_path = managers.navigation:search_coarse({
					id = "GroupAI_retire",
					from_seg = group.objective.area.pos_nav_seg,
					to_seg = search_area.pos_nav_seg,
					access_pos = group_access_mask,
				})
			end
		end

		for _, other_area in pairs(search_area.neighbours) do
			if not found_areas[other_area] then
				table.insert(to_search_areas, other_area)
				found_areas[other_area] = true
			end
		end
	until #to_search_areas == 0

	if not retire_path then
		return
	end

	self:_chk_say_group(group, "retreat")
	self:_set_objective_to_enemy_group(group, {
		type = "retire",
		area = retire_area,
		coarse_path = retire_path,
		pos = retire_pos,
		stance = "hos",
		pose = "stand",
		attitude = "avoid",
	})
end)

Hooks:PostHook(GroupAIStateBesiege, "_begin_regroup_task", "eclipse__begin_regroup_task", function(self)
	self:add_difficulty_addend_by_category("on_entered_regroup")
end)

-- Would add receive hook in mod.lua but NetworkHelper is set up after Eclipse's earliest hook starts running
NetworkHelper:AddReceiveHook("Eclipse", "early_control_music", function(data, sender)
	if sender == 1 and data == "early_control_music" then
		Eclipse:play_early_control_music()
	end
end)

Hooks:PostHook(GroupAIStateBesiege, "_begin_regroup_task", "eclipse_early_control_music__begin_regroup_task", function()
	Eclipse:play_early_control_music()
	NetworkHelper:SendToPeers("Eclipse", "early_control_music")
end)

-- New designated ponr ai state
GroupAIStatePonr = GroupAIStatePonr or class(GroupAIStateBesiege)

function GroupAIStatePonr:init(state, data)
	-- Grab all information from the previous ai state
	for k, v in pairs(data) do
		if type(v) ~= "function" then
			self[k] = v
		end
	end
	-- Set the group ai tweak table
	self._tweak_data = tweak_data.group_ai["ponr"]
	self:_parse_teammate_comments()
	self:sync_assault_mode(false)
	self:set_bain_state(true)
	-- self:set_difficulty(1)
	self:add_difficulty_addend_by_category("on_entered_full_force_onslaught")
	self:_set_rescue_state(true)
	self:_init_unit_type_filters()
	self:_init_team_tables()
	if Network:is_server() and managers.navigation:is_data_ready() then
		self:_queue_police_upd_task()
	end
	self._delayed_hud_banner_update = false
	self:force_end_assault_phase(true)
	self:_do_ponr_state_special_limit_add()
end

function GroupAIStatePonr:_do_ponr_state_special_limit_add()
	if self._did_ponr_state_special_limit_add then
		return
	end

	self._did_ponr_state_special_limit_add = true

	local special_unit_spawn_limits = tweak_data.group_ai.special_unit_spawn_limits
	for special, limit_add in pairs(tweak_data.group_ai.ponr_state_special_limit_add or {}) do
		special_unit_spawn_limits[special] = (special_unit_spawn_limits[special] or 0) + limit_add
	end
end

-- Put the game into endless assault after anticipation ends if the game state is Full Force Onslaught
local _upd_assault_task_original_ponr = GroupAIStatePonr._upd_assault_task
function GroupAIStatePonr:_upd_assault_task(...)
	local task_data = self._task_data.assault

	if not task_data.active then
		task_data.did_sustain_addend = nil
		return
	end

	local t = self._t

	if task_data.phase == "sustain" and not task_data.did_sustain_addend then
		task_data.did_sustain_addend = true
		if self._assault_number >= 2 then
			self:add_difficulty_addend_by_category("on_entered_sustain")
		end
	end

	if task_data.phase ~= "anticipation" then
		return _upd_assault_task_original_ponr(self, ...)
	end

	self:_assign_recon_groups_to_retire()

	local force_pool = self:_get_difficulty_dependent_value(self._tweak_data.assault.force_pool) * self:_get_balancing_multiplier(self._tweak_data.assault.force_pool_balance_mul)
	local task_spawn_allowance = force_pool - (self._hunt_mode and 0 or task_data.force_spawned)

	if task_data.phase == "anticipation" then
		if task_spawn_allowance <= 0 then
			task_data.phase = "fade"
			task_data.phase_end_t = t + self._tweak_data.assault.fade_duration
		elseif task_data.phase_end_t < t or self._drama_data.zone == "high" then
			self._assault_number = self._assault_number + 1
			self:_set_rescue_state(false)
			task_data.is_hesitating = nil
			self:set_wave_mode("hunt") -- when anticipation ends - enter endless
		else
			managers.hud:check_anticipation_voice(task_data.phase_end_t - t)
			managers.hud:check_start_anticipation_music(task_data.phase_end_t - t)

			if task_data.is_hesitating and task_data.voice_delay and task_data.voice_delay < self._t then
				if self._hostage_headcount > 0 then
					local best_group = nil

					for _, group in pairs(self._groups) do
						if not best_group or group.objective.type == "reenforce_area" then
							best_group = group
						elseif best_group.objective.type ~= "reenforce_area" and group.objective.type ~= "retire" then
							best_group = group
						end
					end

					if best_group and self:_voice_delay_assault(best_group) then
						task_data.is_hesitating = nil
					end
				else
					task_data.is_hesitating = nil
				end
			end
		end
	end

	if self._drama_data.amount <= tweak_data.drama.low then
		for criminal_key, criminal_data in pairs(self._player_criminals) do
			self:criminal_spotted(criminal_data.unit)

			for _, group in pairs(self._groups) do
				if group.objective.charge then
					for _, u_data in pairs(group.units) do
						u_data.unit:brain():clbk_group_member_attention_identified(nil, criminal_key)
					end
				end
			end
		end
	end

	local primary_target_area = task_data.target_areas[1]

	if self:is_area_safe_assault(primary_target_area) then
		local target_pos = primary_target_area.pos
		local nearest_area, nearest_dis

		for _, criminal_data in pairs(self._player_criminals) do
			if not criminal_data.status then
				local dis = mvec_dis_sq(target_pos, criminal_data.m_pos)

				if not nearest_dis or dis < nearest_dis then
					nearest_dis = dis
					nearest_area = self:get_area_from_nav_seg_id(criminal_data.tracker:nav_segment())
				end
			end
		end

		if nearest_area then
			primary_target_area = nearest_area
			task_data.target_areas[1] = nearest_area
		end
	end

	local nr_wanted = task_data.force - self:_count_police_force("assault")

	if task_data.phase == "anticipation" then
		nr_wanted = nr_wanted - 5
	end

	if nr_wanted > 0 and task_data.phase ~= "fade" then
		local used_event = nil

		if task_data.use_spawn_event and task_data.phase ~= "anticipation" then
			task_data.use_spawn_event = false

			if self:_try_use_task_spawn_event(t, primary_target_area, "assault") then
				used_event = true
			end
		end

		if not used_event then
			if next(self._spawning_groups) then
				-- Nothing
			else
				self:_check_spawn_timed_groups(primary_target_area, task_data)

				local spawn_group, spawn_group_type = self:_find_spawn_group_near_area(primary_target_area, self._tweak_data.assault.groups, nil, nil, nil)

				if spawn_group then
					local grp_objective = {
						attitude = "avoid",
						stance = "hos",
						pose = "crouch",
						type = "assault_area",
						area = spawn_group.area,
						coarse_path = {
							{
								spawn_group.area.pos_nav_seg,
								spawn_group.area.pos,
							},
						},
					}

					self:_spawn_in_group(spawn_group, spawn_group_type, grp_objective, task_data)
				end
			end
		end
	end

	self:_assign_enemy_groups_to_assault(task_data.phase)
end

function GroupAIStatePonr._extract_group_desc_structure(spawn_entry_outer, valid_unit_entries)
	for spawn_entry_key, spawn_entry in ipairs(spawn_entry_outer) do
		if spawn_entry.unit then
			table.insert(valid_unit_entries, clone(spawn_entry))
		else
			GroupAIStatePonr._extract_group_desc_structure(spawn_entry, valid_unit_entries)
		end
	end

	for spawn_entry_key, spawn_entry in pairs(spawn_entry_outer) do
		if (type(spawn_entry_key) ~= "number" or spawn_entry_key > #spawn_entry_outer) and #spawn_entry ~= 0 then
			local i_rand = math.random(#spawn_entry)
			local rand_branch = spawn_entry[i_rand]

			if rand_branch.unit then
				table.insert(valid_unit_entries, clone(rand_branch))
			else
				GroupAIStatePonr._extract_group_desc_structure(rand_branch, valid_unit_entries)
			end
		end
	end
end

function GroupAIStatePonr:set_assault_endless(enabled)
	if not managers.hud._hud_assault_corner then
		self._delayed_hud_banner_update = true
		self._delayed_hud_banner_update_arg = enabled
	else
		GroupAIStatePonr.super.set_assault_endless(self, enabled)
	end
end

function GroupAIStatePonr:update(t, dt)
	GroupAIStatePonr.super.update(self, t, dt)

	if self._delayed_hud_banner_update and managers.hud._hud_assault_corner then
		GroupAIStatePonr.super.set_assault_endless(self, self._delayed_hud_banner_update_arg)
		self._delayed_hud_banner_update = false
	end
end

-- Custom timed groups
function GroupAIStateBesiege:create_timed_groups_table()
	if not tweak_data.group_ai.timed_enemy_spawn_groups then
		return
	end

	local enabled_groups = {}
	for timer_id, group in pairs(tweak_data.group_ai.timed_enemy_spawn_groups) do
		enabled_groups[timer_id] = {}
		if not group.disabled then
			for group_id, group_tweak in pairs(group.group_data) do
				if group_tweak.enabled then
					table.insert(enabled_groups[timer_id], group_id)
				end
			end
		end
	end

	self._timed_groups = tweak_data.group_ai.timed_enemy_spawn_groups
	self._enabled_timed_groups = enabled_groups
	self._disabled_timed_groups = {}
	self._next_timed_group_spawns_t = {}
end

---disabled? = bool
---
---In timer_data:
---{
--- initial_delay? = number,
--- cooldown = <number|table>,
--- diff_scale = <table, 3>,
---}
---
---In group_data:
---{
---	enabled = bool,
---	team_id? = string,
---	disable_timer? = number,
---	disable_diff? = number,
---	objective? = function(spawn_group),
---	spawn = table
---}
function GroupAIStateBesiege:_check_spawn_timed_groups(target_area, task_data)
	if not self._timed_groups or table.size(self._timed_groups) < 1 then
		return
	end

	-- Check spawns for each "spawn group"
	local t = TimerManager:game():time()
	for timer_id, group in pairs(self._enabled_timed_groups) do
		if self._next_timed_group_spawns_t[timer_id] == false then
			-- Lua has no native continue statement...
			goto __continue
		end

		local timer_data = self._timed_groups[timer_id].timer_data
		local diff_scale = self:_get_difficulty_dependent_value(timer_data.diff_scale)
		local cooldown
		if type(timer_data.cooldown) == "table" then
			cooldown = math.rand(timer_data.cooldown[1], timer_data.cooldown[2])
		else
			cooldown = timer_data.cooldown
		end

		if self._next_timed_group_spawns_t[timer_id] == nil then
			self._next_timed_group_spawns_t[timer_id] = t + diff_scale * (timer_data.initial_delay + cooldown)
		elseif self._next_timed_group_spawns_t[timer_id] <= t then
			local group_id = table.random(group)
			local group_data = self._timed_groups[timer_id].group_data[group_id]
			if group_id and self:_spawn_timed_group(task_data, group_data, target_area, {
				[group_id] = {
					1,
					1,
					1,
				},
			}, group_data) then
				self._next_timed_group_spawns_t[timer_id] = t + diff_scale * cooldown
			else
				self._next_timed_group_spawns_t[timer_id] = t + 0.5 * diff_scale * cooldown
			end
		end

		::__continue::
	end

	-- Check disabling groups
	for timer_id, group in pairs(self._enabled_timed_groups) do
		for _, group_id in ipairs(group) do
			local group_data = self._timed_groups[timer_id].group_data[group_id]
			if group_data.disable_timer and group_data.disable_timer <= t then
				self:disable_timed_spawngroup(timer_id, group_id)
			elseif group_data.disable_diff and group_data.disable_diff <= self._difficulty_value then
				self:disable_timed_spawngroup(timer_id, group_id)
			end
		end
	end
end

function GroupAIStateBesiege:_spawn_timed_group(task_data, group_data_dynamic, target_area, group_to_allow, group_tweak)
	local spawn_group, spawn_group_type = self:_find_spawn_group_near_area(target_area, group_to_allow, nil, nil, nil, true)

	if not spawn_group then
		return false
	end

	local grp_objective = group_tweak.objective and group_tweak.objective(spawn_group)
		or {
			attitude = "avoid",
			pose = "crouch",
			type = "assault_area",
			stance = "hos",
			area = spawn_group.area,
			coarse_path = {
				{
					spawn_group.area.pos_nav_seg,
					spawn_group.area.pos,
				},
			},
		}

	spawn_group.team_id = group_tweak.team_id
	local group = self:_spawn_in_group(spawn_group, spawn_group_type, grp_objective, task_data, group_tweak)

	if group then
		group_data_dynamic.group = group
		return true
	end
end

-- Manually disable timed spawn group
--
-- group_id is optional
-- e.g. if you want to disable 'bellmead_timed_group' in the timer 'bellmead_group1'
-- then you can do disable_timed_spawngroup("bellmead_group1", "bellmead_timed_group")
--
-- if you want to disable the timer 'bellmead_group1'
-- then you can do disable_timed_spawngroup("bellmead_group1")
--
-- This will also save the state of the timer in case you disabled a specific spawn
-- group in the timer but have other ones enabled.
function GroupAIStateBesiege:disable_timed_spawngroup(timer_id, group_id)
	if group_id then
		local remove_idx = table.index_of(self._enabled_timed_groups[timer_id], group_id)
		if remove_idx == -1 then
			Eclipse:warn_console("Tried to disable " .. remove_key .. " but key doesn't exist.")
		else
			table.remove(self._enabled_timed_groups[timer_id], remove_idx)
		end
	else
		-- Save the status of this current timer
		self._disabled_timed_groups[timer_id] = self._enabled_timed_groups[timer_id]
		self._enabled_timed_groups[timer_id] = nil
	end
end

-- Manually enable timed spawn group
--
-- group_id is optional
function GroupAIStateBesiege:enable_timed_spawngroup(timer_id, group_id)
	if group_id then
		if table.has(self._enabled_timed_groups, timer_id) then
			table.insert(self._enabled_timed_groups[timer_id], group_id)
		else
			Eclipse:warn_console(string.format("Tried to enable group %s in timer %s but timer isn't currently enabled.", group_id, timer_id))
		end
	else
		if self._disabled_timed_groups[timer_id] then
			self._enabled_timed_groups[timer_id] = self._disabled_timed_groups[timer_id]
			self._disabled_timed_groups[timer_id] = nil
		elseif self._timed_groups[timer_id] then
			for group_id, group_tweak in pairs(self._timed_groups[timer_id].group_data) do
				if group_tweak.enabled then
					table.insert(self._enabled_timed_groups[timer_id], group_id)
				end
			end
		else
			Eclipse:warn_console(string.format("Tried to enable timer %s but timer doesn't exist", timer_id))
		end
	end
end
-- Timed groups end
