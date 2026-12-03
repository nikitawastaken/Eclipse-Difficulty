-- Health granularity prevents linear damage interpolation of AI against other AI from working
-- correctly and notably rounds up damage against enemies with a high HP pool even for player weapons.
-- Increasing the health granularity makes damage dealt more accurate to the actual weapon damage stats
CopDamage._HEALTH_GRANULARITY = 8192

function CopDamage:_send_melee_attack_result(attack_data, damage_percent, damage_effect_percent, hit_offset_height, variant, body_index)
	body_index = math.clamp(body_index, 0, 128)
	damage_percent = math.clamp(damage_percent, 0, self._HEALTH_GRANULARITY)
	damage_effect_percent = math.clamp(damage_effect_percent, 0, self._HEALTH_GRANULARITY)
	self._unit:network():send("damage_melee", attack_data.attacker_unit, damage_percent, damage_effect_percent, body_index, hit_offset_height, variant, self._dead and true or false)
end

-- Make enemy head hitbox size not egregiously large
Hooks:PostHook(CopDamage, "init", "eclipse_init", function(self)
	local head_body = self._unit:body(self._head_body_name or "head")
	if head_body then
		head_body:set_sphere_radius(18)
	end

	if self._head_gear_decal_mesh then
		local mesh_name_idstr = Idstring(self._head_gear_decal_mesh)
		self._unit:decal_surface(mesh_name_idstr):set_mesh_material(mesh_name_idstr, Idstring("helmet"))
	end
end)

-- Make converted enemies more resistant to staggers
Hooks:PostHook(CopDamage, "convert_to_criminal", "eclipse_convert_to_criminal", function(self)
	self._char_tweak = deep_clone(self._char_tweak)

	local zone = self._char_tweak.damage.hurt_severity.bullet.zones[1]
	zone.light = (zone.light or 0) + (zone.moderate or 0) * 0.75
	zone.moderate = (zone.moderate or 0) * 0.25 + (zone.heavy or 0)
	zone.heavy = nil
	self._char_tweak.damage.hurt_severity.bullet.zones = { zone }
end)

-- Add enemy movement accuracy multipliers
Hooks:PostHook(CopDamage, "accuracy_multiplier", "eclipse_accuracy_multiplier", function(self)
	local multiplier = 1

	local weapon_unit = self._unit:inventory():equipped_unit()
	local weap_usage = weapon_unit and weapon_unit:base():weapon_tweak_data() and weapon_unit:base():weapon_tweak_data().usage
	local stance_acc_mul = weap_usage and self._char_tweak.weapon and self._char_tweak.weapon[weap_usage] and self._char_tweak.weapon[weap_usage].stance_acc_mul

	local is_moving = self._unit:anim_data().move
	local is_running = is_moving and self._unit:anim_data().run
	local is_walking = is_moving and not is_running
	local is_standing = not is_moving

	multiplier = multiplier * (is_walking and stance_acc_mul and stance_acc_mul.walking or 1)
	multiplier = multiplier * (is_running and stance_acc_mul and stance_acc_mul.running or 1)
	multiplier = multiplier * (is_standing and stance_acc_mul and stance_acc_mul.standing or 1)

	return Hooks:GetReturn() * multiplier
end)

-- Add temporary damage resistance when healed by a Medic
Hooks:PostHook(CopDamage, "do_medic_heal", "sh_do_medic_heal", function(self)
	if self._char_tweak.tmp_medic_heal_dmg_mul then
		self._medic_heal_dmg_mul_t = TimerManager:game():time() + self._char_tweak.tmp_medic_heal_dmg_mul[2]
	end
end)

-- Add temporary damage resistance when changing the tweak table
Hooks:PostHook(CopDamage, "_clbk_tweak_data_changed", "eclipse__clbk_tweak_data_changed", function(self, old_tweak_data, new_tweak_data)
	if new_tweak_data and new_tweak_data.tmp_dmg_mul_on_tweak_change then
		self._tweak_change_dmg_mul_t = TimerManager:game():time() + new_tweak_data.tmp_dmg_mul_on_tweak_change[2]

		if self._unit:contour() then
			applied_contour = true

			self._unit:contour():add("tmp_invulnerable", false, 3, nil, false)
			self._unit:contour():flash("tmp_invulnerable", 0.5)
		end
	end
end)

function CopDamage:_check_temporary_damage_reduction()
	local has_temporary_damage_reduction = false

	if self._medic_heal_dmg_mul_t and TimerManager:game():time() < self._medic_heal_dmg_mul_t then
		has_temporary_damage_reduction = true
	end

	if self._tweak_change_dmg_mul_t and TimerManager:game():time() < self._tweak_change_dmg_mul_t then
		has_temporary_damage_reduction = true
	end

	return has_temporary_damage_reduction
end

local _apply_damage_reduction_original = CopDamage._apply_damage_reduction
function CopDamage:_apply_damage_reduction(...)
	local damage = _apply_damage_reduction_original(self, ...)

	local tmp_dmg_mul = 1

	if self._medic_heal_dmg_mul_t and TimerManager:game():time() < self._medic_heal_dmg_mul_t then
		tmp_dmg_mul = tmp_dmg_mul * (self._char_tweak.tmp_medic_heal_dmg_mul and self._char_tweak.tmp_medic_heal_dmg_mul[1] or 1)
	end

	if self._tweak_change_dmg_mul_t and TimerManager:game():time() < self._tweak_change_dmg_mul_t then
		tmp_dmg_mul = tmp_dmg_mul * (self._char_tweak.tmp_dmg_mul_on_tweak_change and self._char_tweak.tmp_dmg_mul_on_tweak_change[1] or 1)
	end

	return damage * tmp_dmg_mul
end

function CopDamage:can_be_critical(attack_data)
	local weapon_unit_base = nil

	if alive(attack_data.weapon_unit) then
		weapon_unit_base = attack_data.weapon_unit:base()
	end

	if weapon_unit_base == nil then
		return true
	end

	local weapon_type = nil
	local damage_type = attack_data.variant

	if weapon_unit_base.thrower_unit then
		local unit_base = weapon_unit_base._unit:base()

		if unit_base._tweak_projectile_entry then
			weapon_type = unit_base._tweak_projectile_entry
		elseif unit_base._projectile_entry then
			weapon_type = unit_base._projectile_entry
		end
	elseif weapon_unit_base.weapon_tweak_data then
		if weapon_unit_base:ignore_crit_damage() then
			return false
		end

		local weapon_td = weapon_unit_base:weapon_tweak_data()

		weapon_type = weapon_td.categories[1]
	elseif weapon_unit_base.get_name_id then
		weapon_type = weapon_unit_base:get_name_id()
	end

	local damage_crit_data = tweak_data.weapon_disable_crit_for_damage[weapon_type]

	if not damage_crit_data then
		return true
	end

	local is_damage_type_can_crit = damage_crit_data[damage_type]

	if is_damage_type_can_crit then
		return true
	end

	return false
end

-- Fixed critical hit mul and additional crit damage upgrade
function CopDamage:roll_critical_hit(attack_data)
	if not self:can_be_critical(attack_data) or math.random() >= managers.player:critical_hit_chance() then
		return false, attack_data.damage
	end

	return true, attack_data.damage * (tweak_data.upgrades.values.player.base_critical_hit_damage_multiplier + managers.player:upgrade_value("weapon", "extra_crit_damage_mul", 0))
end

-- Make these functions check that the attacker unit is a player (to make sure NPC vs NPC melee doesn't crash)
local _dismember_condition_original = CopDamage._dismember_condition
function CopDamage:_dismember_condition(attack_data, ...)
	if alive(attack_data.attacker_unit) and attack_data.attacker_unit:base().is_local_player then
		return _dismember_condition_original(self, attack_data, ...)
	end
end

local _sync_dismember_original = CopDamage._sync_dismember
function CopDamage:_sync_dismember(attacker_unit, ...)
	if alive(attacker_unit) and attacker_unit:base().is_husk_player then
		return _sync_dismember_original(self, attacker_unit, ...)
	end
end

-- Teammate kills do not fill Ex-President's health storage
-- Always remove contours on death
Hooks:OverrideFunction(CopDamage, "_on_death", function(self, variant)
	--	managers.player:chk_store_armor_health_kill_counter(self._unit, variant)
	managers.player:chk_wild_kill_counter(self._unit, variant)

	local contour = self._unit.contour and self._unit:contour()
	if not contour or not contour._contour_list then
		return
	end

	while contour._contour_list and #contour._contour_list > 0 do
		local t = contour._contour_list[1].type
		contour:_remove(1)
		contour:apply_to_linked("remove", t)
	end

	if contour._update_enabled then
		contour:_chk_update_state()
	end
end)

-- Add visor shatter effects
Hooks:OverrideFunction(CopDamage, "_spawn_head_gadget", function(self, params)
	if not self._head_gear or self._head_gear_spawned then
		return
	end

	self:hide_head_gear()

	if self._head_gear_play_effect then
		local effect_table = {
			effect = Idstring(self._head_gear_play_effect),
			position = params.position,
			normal = params.dir or nil,
			rotation = not params.dir and params.rotation or nil,
		}

		World:effect_manager():spawn(effect_table)
	end

	local visor_sequence = "break_visor"
	if self._unit:damage() and self._unit:damage():has_sequence(visor_sequence) then
		self._unit:damage():run_sequence_simple(visor_sequence)
	end

	if self._head_gear_play_sound then
		unit:sound():play(self._head_gear_play_sound)
	end

	local unit = World:spawn_unit(Idstring(self._head_gear), params.position, params.rotation)

	if unit:slot() ~= 18 then
		debug_pause_unit(unit, "[CopDamage:_spawn_head_gadget] Head gadget unit is in the wrong slot (" .. tostring(unit:slot()) .. "), should be slot 18.", unit, self._unit)
		unit:set_slot(18)
	end

	if not params.skip_push then
		local dir = math.UP - params.dir / 2
		dir = dir:spread(25)
		local body = unit:body(0)

		body:push_at(body:mass(), dir * math.lerp(300, 650, math.random()), unit:position() + Vector3(math.rand(1), math.rand(1), math.rand(1)))
	end

	self._head_gear_spawned = true
end)

-- Add headshot and body impact effects effects
function CopDamage:_play_impact_effect(attack_data, effect, sound)
	if effect then
		World:effect_manager():spawn({
			effect = effect,
			position = attack_data.col_ray.body:position(),
		})
	end

	if sound then
		self._unit:sound():play(sound, nil, nil)
	end
end

local mvec_1 = Vector3()
local mvec_2 = Vector3()

Hooks:OverrideFunction(CopDamage, "damage_melee", function(self, attack_data)
	if self._dead or self._invulnerable then
		return
	end

	if PlayerDamage.is_friendly_fire(self, attack_data.attacker_unit) then
		return "friendly_fire"
	end

	if self:chk_immune_to_attacker(attack_data.attacker_unit) then
		return
	end

	local result = nil
	local is_civlian = CopDamage.is_civilian(self._unit:base()._tweak_table)
	local is_gangster = CopDamage.is_gangster(self._unit:base()._tweak_table)
	local is_cop = not is_civlian and not is_gangster
	local is_tank = is_cop and self._unit:base():has_tag("tank")
	local attacker_is_player = attack_data.attacker_unit and attack_data.attacker_unit == managers.player:player_unit()
	local has_tank_knockdown = attacker_is_player and managers.player:has_enabled_cooldown_upgrade("cooldown", "melee_dozer_knock")
	local head = self._head_body_name and attack_data.col_ray.body and attack_data.col_ray.body:name() == self._ids_head_body_name
	local damage = attack_data.damage

	if attacker_is_player then
		local damage_scale = nil

		if self:_check_temporary_damage_reduction() then
			damage_scale = 0.5
		end

		local critical_hit, crit_damage = self:roll_critical_hit(attack_data, damage)

		if critical_hit then
			managers.hud:on_crit_confirmed(damage_scale)

			damage = crit_damage
			attack_data.critical_hit = true
		else
			managers.hud:on_hit_confirmed(damage_scale)
		end

		if head then
			managers.player:on_headshot_dealt()
		end

		if tweak_data.achievement.cavity.melee_type == attack_data.name_id and not CopDamage.is_civilian(self._unit:base()._tweak_table) then
			managers.achievment:award(tweak_data.achievement.cavity.award)
		end
	end

	local melee_entry = managers.blackmarket:equipped_melee_weapon()
	local melee_headshot_mul = tweak_data.blackmarket.melee_weapons[melee_entry].stats.headshot_damage_mul or 1
	local melee_type = tweak_data.blackmarket.melee_weapons[melee_entry].stats.weapon_type

	if not (self._char_tweak.ignore_melee_headshot or self._char_tweak.ignore_headshot) and not self._damage_reduction_multiplier and head then
		if self._char_tweak.headshot_dmg_mul then
			local headshot_mul = 1 + (math.max(0, self._char_tweak.headshot_dmg_mul - 1) * melee_headshot_mul)

			damage = damage * headshot_mul
		else
			damage = self._health * 10
		end
	end

	damage = damage * (self._marked_dmg_mul or 1)

	if self._unit:movement():cool() and managers.player:has_category_upgrade("player", "unaware_of_aggressor_damage_multiplier") then
		damage = self._HEALTH_INIT
	end

	-- Add extra blood and sound effects to melee hits
	local body_effect_id = Idstring("effects/payday2/particles/impacts/blood/blood_impact_a")
	local head_effect_id = Idstring("effects/payday2/particles/impacts/blood/blood_impact_katana")
	local head_sound_id = melee_type and melee_type == "blunt" and "expl_gen_head" or "expl_gen_head"

	attack_data.headshot = head

	if self._health <= damage then
		if head then
			self:_spawn_head_gadget({
				position = attack_data.col_ray.body:position(),
				rotation = attack_data.col_ray.body:rotation(),
				dir = attack_data.col_ray.ray,
			})
			self:_play_impact_effect(attack_data, head_effect_id, head_sound_id)
		end
	end

	local damage_effect = attack_data.damage_effect
	local damage_effect_percent = 1
	damage = self:_apply_damage_reduction(damage)
	damage = math.clamp(damage, self._HEALTH_INIT_PRECENT, self._HEALTH_INIT)
	local damage_percent = math.ceil(damage / self._HEALTH_INIT_PRECENT)
	damage = damage_percent * self._HEALTH_INIT_PRECENT
	damage, damage_percent = self:_apply_min_health_limit(damage, damage_percent)

	self:_play_impact_effect(attack_data, body_effect_id, nil)

	if self._immortal then
		damage = math.min(damage, self._health - 1)
	end

	-- shock and awe aced stuns dozers
	if self._health <= damage then
		if self:check_medic_heal() then
			result = {
				type = "healed",
				variant = attack_data.variant,
			}
		else
			damage_effect_percent = 1
			attack_data.damage = self._health
			result = {
				type = "death",
				variant = attack_data.variant,
			}

			self:die(attack_data)
			self:chk_killshot(attack_data.attacker_unit, "melee")
		end
	else
		attack_data.damage = damage
		damage_effect = math.clamp(damage_effect, self._HEALTH_INIT_PRECENT, self._HEALTH_INIT)
		damage_effect_percent = math.ceil(damage_effect / self._HEALTH_INIT_PRECENT)
		damage_effect_percent = math.clamp(damage_effect_percent, 1, self._HEALTH_GRANULARITY)
		local result_type = attack_data.shield_knock and self._char_tweak.damage.shield_knocked and "shield_knock"
			or attack_data.variant == "counter_tased" and "counter_tased"
			or attack_data.variant == "taser_tased" and "taser_tased"
			or attack_data.variant == "counter_spooc" and "expl_hurt"
			or self:get_damage_type(damage_effect_percent, "melee")
			or "fire_hurt"
		-- If the player has shock and awe aced and the target is a dozer, stun them
		if is_tank and has_tank_knockdown then
			result_type = "expl_hurt"
			managers.player:disable_cooldown_upgrade("cooldown", "melee_dozer_knock")
		end
		result = {
			type = result_type,
			variant = attack_data.variant,
		}

		self:_apply_damage_to_health(damage)
	end

	attack_data.result = result
	attack_data.pos = attack_data.col_ray.position
	local dismember_victim = false
	local snatch_pager = false

	if result.type == "death" then
		if self:_dismember_condition(attack_data) then
			self:_dismember_body_part(attack_data)

			dismember_victim = true
		end

		local data = {
			name = self._unit:base()._tweak_table,
			stats_name = self._unit:base()._stats_name,
			head_shot = head,
			weapon_unit = attack_data.weapon_unit,
			name_id = attack_data.name_id,
			variant = attack_data.variant,
		}

		managers.statistics:killed_by_anyone(data)

		if attacker_is_player then
			self:_comment_death(attack_data.attacker_unit, self._unit)
			self:_show_death_hint(self._unit:base()._tweak_table)
			managers.statistics:killed(data)

			if not is_civlian and managers.groupai:state():whisper_mode() and managers.blackmarket:equipped_mask().mask_id == tweak_data.achievement.cant_hear_you_scream.mask then
				managers.achievment:award_progress(tweak_data.achievement.cant_hear_you_scream.stat)
			end

			mvector3.set(mvec_1, self._unit:position())
			mvector3.subtract(mvec_1, attack_data.attacker_unit:position())
			mvector3.normalize(mvec_1)
			mvector3.set(mvec_2, self._unit:rotation():y())

			if is_cop and Global.game_settings.level_id == "nightclub" and attack_data.name_id and attack_data.name_id == "fists" then
				managers.achievment:award_progress(tweak_data.achievement.final_rule.stat)
			end

			if is_civlian then
				managers.money:civilian_killed()
			elseif math.rand(1) < managers.player:upgrade_value("player", "melee_kill_snatch_pager_chance", 0) then
				snatch_pager = true
				self._unit:unit_data().has_alarm_pager = false
			end
		end
	end

	self:_check_melee_achievements(attack_data)

	local hit_offset_height = math.clamp(attack_data.col_ray.position.z - self._unit:movement():m_pos().z, 0, 300)
	local variant = nil

	if result.type == "shield_knock" then
		variant = 1
	elseif result.type == "counter_tased" then
		variant = 2
	elseif result.type == "expl_hurt" then
		variant = 4
	elseif snatch_pager then
		variant = 3
	elseif result.type == "taser_tased" then
		variant = 5
	elseif dismember_victim then
		variant = 6
	elseif result.type == "healed" then
		variant = 7
	else
		variant = 0
	end

	local body_index = self._unit:get_body_index(attack_data.col_ray.body:name())

	self:_send_melee_attack_result(attack_data, damage_percent, damage_effect_percent, hit_offset_height, variant, body_index)
	self:_on_damage_received(attack_data)

	return result
end)

-- Make hurt type more dynamic by interpolating between hurt severity entries
Hooks:OverrideFunction(CopDamage, "get_damage_type", function(self, damage_percent, category)
	local hurt_table = self._char_tweak.damage.hurt_severity[category or "bullet"]

	-- Use a separate hurt severity table for charging Cloakers
	local is_spooc_action = self._unit:movement()._active_actions[1] and self._unit:movement()._active_actions[1]:type() == "spooc"
	if is_spooc_action then
		if self._char_tweak.damage.spooc_attack_hurt_severity then
			hurt_table = self._char_tweak.damage.spooc_attack_hurt_severity[category or "bullet"]
		end
	end

	local dmg = damage_percent / self._HEALTH_GRANULARITY

	if hurt_table.health_reference == "current" then
		dmg = math.min(1, self._HEALTH_INIT * dmg / self._health)
	elseif hurt_table.health_reference ~= "full" then
		dmg = math.min(1, self._HEALTH_INIT * dmg / hurt_table.health_reference)
	end

	local prev_zone, zone
	for i, test_zone in ipairs(hurt_table.zones) do
		if i == #hurt_table.zones or dmg < test_zone.health_limit then
			zone = test_zone
			break
		end
		prev_zone = test_zone
	end

	local rand = math.random()
	local total_chance = 0
	local t = prev_zone and math.map_range_clamped(dmg, prev_zone.health_limit or 0, zone.health_limit or 1, 0, 1)
	for sev_name, hurt_type in pairs(self._hurt_severities) do
		local chance = prev_zone and math.lerp(prev_zone[sev_name] or 0, zone[sev_name] or 0, t) or zone[sev_name] or 0
		total_chance = total_chance + chance
		if rand < total_chance then
			return hurt_type or "dmg_rcv"
		end
	end

	return "dmg_rcv"
end)

function CopDamage:damage_explosion(attack_data)
	-- Disable impact sounds and blood effects for stuns
	local no_blood = self._no_blood
	self._no_blood = attack_data.variant == "stun"

	if self._dead or self._invulnerable then
		return
	end

	if self:chk_immune_to_attacker(attack_data.attacker_unit) then
		return
	end

	local is_civilian = CopDamage.is_civilian(self._unit:base()._tweak_table)
	local result
	local damage = attack_data.damage
	local tank_shield_damage_multiplier = attack_data.tank_shield_damage_multiplier

	local is_civlian = CopDamage.is_civilian(self._unit:base()._tweak_table)
	local is_gangster = CopDamage.is_gangster(self._unit:base()._tweak_table)
	local is_cop = not is_civlian and not is_gangster
	local is_tank = is_cop and self._unit:base():has_tag("tank")
	local is_shield = is_cop and self._unit:base():has_tag("shield")

	damage = managers.modifiers:modify_value("CopDamage:DamageExplosion", damage, self._unit)

	if self._unit:base():char_tweak().DAMAGE_CLAMP_EXPLOSION then
		damage = math.min(damage, self._unit:base():char_tweak().DAMAGE_CLAMP_EXPLOSION)
	end

	damage = damage * (self._char_tweak.damage.explosion_damage_mul or 1) * ((is_tank or is_shield) and tank_shield_damage_multiplier or 1)
	damage = damage * (self._marked_dmg_mul or 1)

	if attack_data.attacker_unit == managers.player:player_unit() then
		local critical_hit, crit_damage = self:roll_critical_hit(attack_data, damage)

		if critical_hit then
			damage = crit_damage
		end

		if attack_data.weapon_unit and attack_data.variant ~= "stun" then
			if critical_hit then
				managers.hud:on_crit_confirmed()
			else
				managers.hud:on_hit_confirmed()
			end
		end
	end

	damage = self:_apply_damage_reduction(damage)
	damage = math.clamp(damage, 0, self._HEALTH_INIT)

	local damage_percent = math.ceil(damage / self._HEALTH_INIT_PRECENT)

	damage = damage_percent * self._HEALTH_INIT_PRECENT
	damage, damage_percent = self:_apply_min_health_limit(damage, damage_percent)

	if self._immortal then
		damage = math.min(damage, self._health - 1)
	end

	if damage >= self._health then
		if self:check_medic_heal() then
			attack_data.variant = "healed"
			result = {
				type = "healed",
				variant = attack_data.variant,
			}
		else
			attack_data.damage = self._health
			result = {
				type = "death",
				variant = attack_data.variant,
			}

			self:die(attack_data)
		end
	else
		attack_data.damage = damage

		local result_type = attack_data.variant == "stun" and "hurt_sick" or self:get_damage_type(damage_percent, "explosion")

		result = {
			type = result_type,
			variant = attack_data.variant,
		}

		self:_apply_damage_to_health(damage)
	end

	attack_data.result = result
	attack_data.pos = attack_data.col_ray.position

	local head

	if result.type == "death" and self._head_body_name and attack_data.variant ~= "stun" then
		head = attack_data.col_ray.body and self._head_body_key and attack_data.col_ray.body:key() == self._head_body_key

		local body = self._unit:body(self._head_body_name)

		self:_spawn_head_gadget({
			position = body:position(),
			rotation = body:rotation(),
			dir = -attack_data.col_ray.ray,
		})
	end

	local attacker = attack_data.attacker_unit

	if not attacker or attacker:id() == -1 then
		attacker = self._unit
	end

	if result.type == "death" then
		local data = {
			name = self._unit:base()._tweak_table,
			stats_name = self._unit:base()._stats_name,
			owner = attack_data.owner,
			weapon_unit = attack_data.weapon_unit,
			variant = attack_data.variant,
			head_shot = head,
		}

		managers.statistics:killed_by_anyone(data)

		local attacker_unit = attack_data.attacker_unit

		if attacker_unit and attacker_unit:base() and attacker_unit:base().thrower_unit then
			attacker_unit = attacker_unit:base():thrower_unit()
			data.weapon_unit = attack_data.attacker_unit
		end

		if
			not is_civilian
			and managers.player:has_category_upgrade("temporary", "overkill_damage_multiplier")
			and attacker_unit == managers.player:player_unit()
			and attack_data.weapon_unit
			and attack_data.weapon_unit:base().weapon_tweak_data
			and not attack_data.weapon_unit:base().thrower_unit
			and attack_data.weapon_unit:base():is_category("shotgun", "saw")
		then
			managers.player:activate_temporary_upgrade("temporary", "overkill_damage_multiplier")
		end

		self:chk_killshot(attacker_unit, "explosion", false, attack_data.weapon_unit and attack_data.weapon_unit:base():get_name_id())

		if attacker_unit == managers.player:player_unit() then
			if alive(attacker_unit) then
				self:_comment_death(attacker_unit, self._unit)
			end

			self:_show_death_hint(self._unit:base()._tweak_table)
			managers.statistics:killed(data)

			if is_civilian then
				managers.money:civilian_killed()
			end

			self:_check_damage_achievements(attack_data, false)
		end
	end

	local weapon_unit = attack_data.weapon_unit

	if alive(weapon_unit) and weapon_unit:base() and weapon_unit:base().add_damage_result then
		weapon_unit:base():add_damage_result(self._unit, result.type == "death", attacker, damage_percent)
	end

	if not self._no_blood then
		managers.game_play_central:sync_play_impact_flesh(attack_data.pos, attack_data.col_ray.ray)
	end

	self:_send_explosion_attack_result(attack_data, attacker, damage_percent, self:_get_attack_variant_index(attack_data.result.variant), attack_data.col_ray.ray)
	self:_on_damage_received(attack_data)

	if not is_civilian and attack_data.attacker_unit and alive(attack_data.attacker_unit) then
		managers.player:send_message(Message.OnEnemyShot, nil, self._unit, attack_data)
	end

	self._no_blood = no_blood

	return result
end

local sync_damage_explosion = CopDamage.sync_damage_explosion
function CopDamage:sync_damage_explosion(attacker_unit, damage_percent, i_attack_variant, ...)
	local no_blood = self._no_blood
	self._no_blood = CopDamage._ATTACK_VARIANTS[i_attack_variant] == "stun"

	local result = sync_damage_explosion(self, attacker_unit, damage_percent, i_attack_variant, ...)

	self._no_blood = no_blood

	return result
end

-- Fix synced melee damage ignoring medic heal
local sync_damage_melee_original = CopDamage.sync_damage_melee
function CopDamage:sync_damage_melee(attacker_unit, damage_percent, damage_effect_percent, i_body, hit_offset_height, variant, death, ...)
	if death or variant ~= 7 then
		return sync_damage_melee_original(self, attacker_unit, damage_percent, damage_effect_percent, i_body, hit_offset_height, variant, death, ...)
	end

	local attack_data = {
		variant = "healed",
		attacker_unit = attacker_unit,
		damage = damage_percent * self._HEALTH_INIT_PRECENT,
		is_synced = true,
		pos = self._unit:position(),
		result = {
			variant = "melee",
			type = "healed",
		},
	}

	self:do_medic_heal()

	if attacker_unit then
		attack_data.attack_dir = self._unit:position() - attacker_unit:position()
		mvector3.normalize(attack_data.attack_dir)
		attack_data.name_id = attacker_unit:inventory() and attacker_unit:inventory():get_melee_weapon_id()
	else
		attack_data.attack_dir = -self._unit:rotation():y()
	end

	mvector3.set_z(attack_data.pos, attack_data.pos.z + math.random() * 180)

	if not self._no_blood then
		local from = Vector3(0, 0, hit_offset_height)
		mvector3.add(from, self._unit:movement():m_pos())
		managers.game_play_central:sync_play_impact_flesh(from, attack_data.attack_dir)
	end

	self:_send_sync_melee_attack_result(attack_data, hit_offset_height)
	self:_on_damage_received(attack_data)
end

-- Additional suppression on hit (skill)
Hooks:PreHook(CopDamage, "_on_damage_received", "eclipse__on_damage_received", function(self, damage_info)
	if managers.player:has_category_upgrade("player", "enemy_on_hit_extra_panic") then
		self:build_suppression(1.5 * damage_info.damage / self._HEALTH_INIT, nil)
	end
end)

function CopDamage:damage_bullet(attack_data)
	if self._dead or self._invulnerable then
		return
	end

	if self:is_friendly_fire(attack_data.attacker_unit) then
		return "friendly_fire"
	end

	if self:chk_immune_to_attacker(attack_data.attacker_unit) then
		return
	end

	if self._char_tweak.bullet_damage_only_from_front then
		mvector3.set(mvec_1, attack_data.col_ray.ray)
		mvector3.set_z(mvec_1, 0)
		mrotation.y(self._unit:rotation(), mvec_2)
		mvector3.set_z(mvec_2, 0)

		local not_from_the_front = mvector3.dot(mvec_1, mvec_2) > 0.3

		if not_from_the_front then
			return
		end
	end

	local is_civilian = CopDamage.is_civilian(self._unit:base()._tweak_table)

	if self._has_plate and attack_data.col_ray.body and attack_data.col_ray.body:name() == self._ids_plate_name and not attack_data.armor_piercing then
		local armor_pierce_roll = math.rand(1)
		local armor_pierce_value = 0

		if attack_data.attacker_unit == managers.player:player_unit() and not attack_data.weapon_unit:base().thrower_unit then
			armor_pierce_value = armor_pierce_value + attack_data.weapon_unit:base():armor_piercing_chance()
			armor_pierce_value = armor_pierce_value + managers.player:upgrade_value("player", "armor_piercing_chance", 0)
			armor_pierce_value = armor_pierce_value + managers.player:upgrade_value("weapon", "armor_piercing_chance", 0)
			armor_pierce_value = armor_pierce_value + managers.player:upgrade_value("weapon", "armor_piercing_chance_2", 0)

			if attack_data.weapon_unit:base():got_silencer() then
				armor_pierce_value = armor_pierce_value + managers.player:upgrade_value("weapon", "armor_piercing_chance_silencer", 0)
			end

			if attack_data.weapon_unit:base():is_category("saw") then
				armor_pierce_value = armor_pierce_value + managers.player:upgrade_value("saw", "armor_piercing_chance", 0)
			end
		elseif attack_data.attacker_unit:base() and attack_data.attacker_unit:base().sentry_gun then
			local owner = attack_data.attacker_unit:base():get_owner()

			if alive(owner) then
				if owner == managers.player:player_unit() then
					armor_pierce_value = armor_pierce_value + managers.player:upgrade_value("sentry_gun", "armor_piercing_chance", 0)
					armor_pierce_value = armor_pierce_value + managers.player:upgrade_value("sentry_gun", "armor_piercing_chance_2", 0)
				else
					armor_pierce_value = armor_pierce_value + (owner:base():upgrade_value("sentry_gun", "armor_piercing_chance") or 0)
					armor_pierce_value = armor_pierce_value + (owner:base():upgrade_value("sentry_gun", "armor_piercing_chance_2") or 0)
				end
			end
		end

		if armor_pierce_roll >= armor_pierce_value then
			local t = TimerManager:game():time()
			local diminish = math.map_range_clamped(t - (self._accumulated_plate_dmg_t or 0), 0, 1, 1, 0)
			self._accumulated_plate_dmg = diminish * (self._accumulated_plate_dmg or 0) + attack_data.damage * (self._char_tweak.heavy_swat_plate_dmg_mul or 0.05) * self._HEALTH_GRANULARITY
			self._accumulated_plate_dmg_t = t

			if self._accumulated_plate_dmg > 0 then
				local damage_percent = math.ceil(math.clamp(self._accumulated_plate_dmg, 1, self._HEALTH_GRANULARITY))
				local hurt_type = self:get_damage_type(damage_percent, "bullet")
				if hurt_type == "dmg_rcv" or hurt_type == "light_hurt" and self._unit:anim_data().hurt then
					return
				end

				if hurt_type ~= "light_hurt" then
					self._accumulated_plate_dmg = -self._accumulated_plate_dmg
				end

				attack_data.damage = 0
				attack_data.result = {
					type = hurt_type,
					variant = attack_data.variant,
				}

				self:_on_damage_received(attack_data)
			end

			return
		end
	end

	local result = nil
	local body_index = self._unit:get_body_index(attack_data.col_ray.body:name())
	local head = self._head_body_name and attack_data.col_ray.body and attack_data.col_ray.body:name() == self._ids_head_body_name
	local damage = attack_data.damage

	if self._unit:base():char_tweak().DAMAGE_CLAMP_BULLET then
		damage = math.min(damage, self._unit:base():char_tweak().DAMAGE_CLAMP_BULLET)
	end

	damage = damage * (self._marked_dmg_mul or 1)

	local dst = mvector3.distance(attack_data.origin, self._unit:position())
	if self._marked_dmg_dist_mul then
		local spott_dst = tweak_data.upgrades.values.player.marked_inc_dmg_distance[self._marked_dmg_dist_mul]

		if spott_dst then
			if spott_dst[1] < dst then
				damage = damage * spott_dst[2]
			end
		end
	end

	if self._unit:movement():cool() and managers.player:has_category_upgrade("player", "unaware_of_aggressor_damage_multiplier") then
		damage = self._HEALTH_INIT
	end

	local headshot = false
	local headshot_multiplier = 1

	if attack_data.attacker_unit == managers.player:player_unit() then
		local enemy_close_damage_boost = managers.player:upgrade_value("player", "close_damage_multiplier", 0)
		local enemy_hurt_damage_boost = managers.player:upgrade_value("player", "enemy_hurt_damage_multiplier", 1)
		local enemy_panic_damage_boost = managers.player:upgrade_value("player", "enemy_panic_damage_multiplier", 1)
		local enemy_unaware_of_aggressor_damage_boost = managers.player:upgrade_value("player", "unaware_of_aggressor_damage_multiplier", 1)

		-- Close up damage boost upgrade
		if enemy_close_damage_boost ~= 0 then
			local effective_dist = enemy_close_damage_boost.range

			if effective_dist then
				if effective_dist > dst then
					damage = damage * enemy_close_damage_boost.multiplier
				end
			end
		end

		-- Hurt animation damage boost upgrade
		if self._unit:anim_data().hurt then
			damage = damage * enemy_hurt_damage_boost
		end

		-- Panic animation damage boost upgrade (doesn't work while a hurt anim is playing, otherwise it's too strong)
		if self._unit:brain():is_suppressed() and not self._unit:anim_data().hurt then
			damage = damage * enemy_panic_damage_boost
		end

		-- Unaware of aggressor damage boost upgrade
		if self._unit:brain():get_focus_enemy_unit() ~= attack_data.attacker_unit then
			damage = damage * enemy_unaware_of_aggressor_damage_boost
		end

		local damage_scale = nil

		if alive(attack_data.weapon_unit) and attack_data.weapon_unit:base() and attack_data.weapon_unit:base().is_weak_hit then
			damage_scale = attack_data.weapon_unit:base():is_weak_hit(attack_data.col_ray and attack_data.col_ray.distance, attack_data.attacker_unit) or 1
		end

		if self:_check_temporary_damage_reduction() then
			damage_scale = 0.5
		end

		local critical_hit, crit_damage = self:roll_critical_hit(attack_data, damage)

		if critical_hit then
			managers.hud:on_crit_confirmed(damage_scale)

			damage = crit_damage
			attack_data.critical_hit = true
		else
			managers.hud:on_hit_confirmed(damage_scale)
		end

		headshot_multiplier = managers.player:upgrade_value("weapon", "passive_headshot_damage_multiplier", 1)

		if managers.groupai:state():is_enemy_special(self._unit) then
			damage = damage * managers.player:upgrade_value("weapon", "special_damage_taken_multiplier", 1)

			if attack_data.weapon_unit:base().weapon_tweak_data then
				damage = damage * (attack_data.weapon_unit:base():weapon_tweak_data().special_damage_multiplier or 1)
			end
		end

		if head then
			managers.player:on_headshot_dealt()

			headshot = true
		end
	end

	if not self._char_tweak.ignore_headshot and not self._damage_reduction_multiplier and head then
		if self._char_tweak.headshot_dmg_mul then
			damage = damage * self._char_tweak.headshot_dmg_mul * headshot_multiplier
		else
			damage = self._health * 10
		end
	end

	if not head and not self._char_tweak.no_headshot_add_mul and attack_data.weapon_unit:base().get_add_head_shot_mul then
		local add_head_shot_mul = attack_data.weapon_unit:base():get_add_head_shot_mul()

		if add_head_shot_mul then
			if self._char_tweak.headshot_dmg_mul then
				local tweak_headshot_mul = math.max(0, self._char_tweak.headshot_dmg_mul - 1)
				local mul = tweak_headshot_mul * add_head_shot_mul + 1
				damage = damage * mul
			else
				damage = self._health * 10
			end
		end
	end

	damage = self:_apply_damage_reduction(damage)
	attack_data.raw_damage = damage
	attack_data.headshot = head
	local damage_percent = math.ceil(math.clamp(damage / self._HEALTH_INIT_PRECENT, 1, self._HEALTH_GRANULARITY))
	damage = damage_percent * self._HEALTH_INIT_PRECENT
	damage, damage_percent = self:_apply_min_health_limit(damage, damage_percent)

	if self._immortal then
		damage = math.min(damage, self._health - 1)
	end

	if self._health <= damage then
		if self:check_medic_heal() then
			result = {
				type = "healed",
				variant = attack_data.variant,
			}
		else
			if head then
				managers.player:on_lethal_headshot_dealt(attack_data.attacker_unit, attack_data)
				self:_spawn_head_gadget({
					position = attack_data.col_ray.body:position(),
					rotation = attack_data.col_ray.body:rotation(),
					dir = attack_data.col_ray.ray,
				})
			end

			attack_data.damage = self._health
			result = {
				type = "death",
				variant = attack_data.variant,
			}

			self:die(attack_data)
			self:chk_killshot(attack_data.attacker_unit, "bullet", headshot, attack_data.weapon_unit:base():get_name_id())
		end
	else
		attack_data.damage = damage
		local result_type = not self._char_tweak.immune_to_knock_down and (attack_data.knock_down and "knock_down" or attack_data.stagger and not self._has_been_staggered and "stagger")
			or self:get_damage_type(damage_percent, "bullet")
		result = {
			type = result_type,
			variant = attack_data.variant,
		}

		self:_apply_damage_to_health(damage)
	end

	attack_data.result = result
	attack_data.pos = attack_data.col_ray.position

	if result.type == "death" then
		local data = {
			name = self._unit:base()._tweak_table,
			stats_name = self._unit:base()._stats_name,
			head_shot = head,
			weapon_unit = attack_data.weapon_unit,
			variant = attack_data.variant,
		}

		if managers.groupai:state():all_criminals()[attack_data.attacker_unit:key()] then
			managers.statistics:killed_by_anyone(data)
		end

		if attack_data.attacker_unit == managers.player:player_unit() then
			local special_comment = self:_check_special_death_conditions(attack_data.variant, attack_data.col_ray.body, attack_data.attacker_unit, attack_data.weapon_unit)

			self:_comment_death(attack_data.attacker_unit, self._unit, special_comment)
			self:_show_death_hint(self._unit:base()._tweak_table)

			local attacker_state = managers.player:current_state()
			data.attacker_state = attacker_state

			managers.statistics:killed(data)
			self:_check_damage_achievements(attack_data, head)

			if
				not is_civilian
				and managers.player:has_category_upgrade("temporary", "overkill_damage_multiplier")
				and not attack_data.weapon_unit:base().thrower_unit
				and attack_data.weapon_unit:base():is_category("shotgun")
				and managers.player:has_enabled_cooldown_upgrade("cooldown", "overkill_damage_multiplier")
			then
				managers.player:activate_temporary_upgrade("temporary", "overkill_damage_multiplier")
				managers.player:disable_cooldown_upgrade("cooldown", "overkill_damage_multiplier")
			end

			if is_civilian then
				managers.money:civilian_killed()
			end
		elseif managers.groupai:state():is_unit_team_AI(attack_data.attacker_unit) then
			local special_comment = self:_check_special_death_conditions(attack_data.variant, attack_data.col_ray.body, attack_data.attacker_unit, attack_data.weapon_unit)

			self:_comment_death(attack_data.attacker_unit, self._unit, special_comment)
		elseif attack_data.attacker_unit:base().sentry_gun then
			if Network:is_server() then
				local server_info = attack_data.weapon_unit:base():server_information()

				if server_info and server_info.owner_peer_id ~= managers.network:session():local_peer():id() then
					local owner_peer = managers.network:session():peer(server_info.owner_peer_id)

					if owner_peer then
						owner_peer:send_queued_sync("sync_player_kill_statistic", data.name, data.head_shot and true or false, data.weapon_unit, data.variant, data.stats_name)
					end
				else
					data.attacker_state = managers.player:current_state()

					managers.statistics:killed(data)
				end
			end

			local sentry_attack_data = deep_clone(attack_data)
			sentry_attack_data.attacker_unit = attack_data.attacker_unit:base():get_owner()

			if sentry_attack_data.attacker_unit == managers.player:player_unit() then
				self:_check_damage_achievements(sentry_attack_data, head)
			else
				self._unit:network():send(
					"sync_damage_achievements",
					sentry_attack_data.weapon_unit,
					sentry_attack_data.attacker_unit,
					sentry_attack_data.damage,
					sentry_attack_data.col_ray and sentry_attack_data.col_ray.distance,
					head
				)
			end
		end
	end

	local hit_offset_height = math.clamp(attack_data.col_ray.position.z - self._unit:movement():m_pos().z, 0, 300)
	local attacker = attack_data.attacker_unit

	if attacker:id() == -1 then
		attacker = self._unit
	end

	local weapon_unit = attack_data.weapon_unit

	if alive(weapon_unit) and weapon_unit:base() and weapon_unit:base().add_damage_result then
		weapon_unit:base():add_damage_result(self._unit, result.type == "death", attacker, damage_percent)
	end

	local variant = nil

	if result.type == "knock_down" then
		variant = 1
	elseif result.type == "stagger" then
		variant = 2
		self._has_been_staggered = true
	elseif result.type == "healed" then
		variant = 3
	else
		variant = 0
	end

	self:_send_bullet_attack_result(attack_data, attacker, damage_percent, body_index, hit_offset_height, variant)
	self:_on_damage_received(attack_data)

	if not is_civilian then
		managers.player:send_message(Message.OnEnemyShot, nil, self._unit, attack_data)
	end

	result.attack_data = attack_data

	return result
end

function CopDamage:damage_fire(attack_data)
	if self._dead or self._invulnerable then
		return
	end

	if self:is_friendly_fire(attack_data.attacker_unit) then
		return "friendly_fire"
	end

	if self:chk_immune_to_attacker(attack_data.attacker_unit) then
		return
	end

	local result = nil
	local damage = attack_data.damage * (self._char_tweak.damage.fire_damage_mul or 1)
	local is_civilian = CopDamage.is_civilian(self._unit:base()._tweak_table)
	local head = self._head_body_name and attack_data.col_ray.body and attack_data.col_ray.body:name() == self._ids_head_body_name
	local headshot_multiplier = 1

	if attack_data.attacker_unit == managers.player:player_unit() then
		local damage_scale = nil

		if alive(attack_data.weapon_unit) and attack_data.weapon_unit:base() and attack_data.weapon_unit:base().is_weak_hit then
			damage_scale = attack_data.weapon_unit:base():is_weak_hit(attack_data.col_ray and attack_data.col_ray.distance, attack_data.attacker_unit) or 1
		end

		if self:_check_temporary_damage_reduction() then
			damage_scale = 0.5
		end

		local critical_hit, crit_damage = self:roll_critical_hit(attack_data, damage)

		if critical_hit then
			damage = crit_damage
			attack_data.critical_hit = true
		end

		if attack_data.weapon_unit and attack_data.variant ~= "stun" then
			if critical_hit then
				managers.hud:on_crit_confirmed(damage_scale)
			else
				managers.hud:on_hit_confirmed(damage_scale)
			end
		end

		headshot_multiplier = managers.player:upgrade_value("weapon", "passive_headshot_damage_multiplier", 1)

		if managers.groupai:state():is_enemy_special(self._unit) then
			damage = damage * managers.player:upgrade_value("weapon", "special_damage_taken_multiplier", 1)
		end

		if head then
			managers.player:on_headshot_dealt()
		end
	end

	if not self._damage_reduction_multiplier and head then
		if self._char_tweak.headshot_dmg_mul then
			damage = damage * self._char_tweak.headshot_dmg_mul * headshot_multiplier
		else
			damage = self._health * 10
		end
	end

	if not head and not self._char_tweak.no_headshot_add_mul and attack_data.weapon_unit:base().get_add_head_shot_mul then
		local add_head_shot_mul = attack_data.weapon_unit:base():get_add_head_shot_mul()

		if add_head_shot_mul then
			if self._char_tweak.headshot_dmg_mul then
				local tweak_headshot_mul = math.max(0, self._char_tweak.headshot_dmg_mul - 1)
				local mul = tweak_headshot_mul * add_head_shot_mul + 1
				damage = damage * mul
			else
				damage = self._health * 10
			end
		end
	end

	damage = self:_apply_damage_reduction(damage)
	damage = math.clamp(damage, 0, self._HEALTH_INIT)
	local damage_percent = math.ceil(damage / self._HEALTH_INIT_PRECENT)
	damage = damage_percent * self._HEALTH_INIT_PRECENT
	damage, damage_percent = self:_apply_min_health_limit(damage, damage_percent)

	if self._immortal then
		damage = math.min(damage, self._health - 1)
	end

	if self._health <= damage then
		if self:check_medic_heal() then
			result = {
				type = "healed",
				variant = attack_data.variant,
			}
		else
			attack_data.damage = self._health
			result = {
				type = "death",
				variant = attack_data.variant,
			}

			self:die(attack_data)
			self:chk_killshot(attack_data.attacker_unit, "fire", head, attack_data.weapon_unit and attack_data.weapon_unit:base():get_name_id())
		end
	else
		attack_data.damage = damage
		local result_type = "dmg_rcv"
		result = {
			type = result_type,
			variant = attack_data.variant,
		}

		self:_apply_damage_to_health(damage)
	end

	attack_data.result = result
	attack_data.pos = attack_data.col_ray.position
	local attacker = attack_data.attacker_unit

	if not alive(attacker) or attacker:id() == -1 then
		attacker = self._unit
	end

	local attacker_unit = attack_data.attacker_unit

	if result.type == "death" then
		local data = {
			name = self._unit:base()._tweak_table,
			stats_name = self._unit:base()._stats_name,
			owner = attack_data.owner,
			weapon_unit = attack_data.weapon_unit,
			variant = attack_data.variant,
			head_shot = head,
			is_molotov = attack_data.is_molotov,
		}

		managers.statistics:killed_by_anyone(data)

		if
			not is_civilian
			and managers.player:has_category_upgrade("temporary", "overkill_damage_multiplier")
			and attacker_unit == managers.player:player_unit()
			and alive(attack_data.weapon_unit)
			and not attack_data.weapon_unit:base().thrower_unit
			and attack_data.weapon_unit:base().is_category
			and attack_data.weapon_unit:base():is_category("shotgun", "saw")
			and managers.player:has_enabled_cooldown_upgrade("cooldown", "overkill_damage_multiplier")
		then
			managers.player:activate_temporary_upgrade("temporary", "overkill_damage_multiplier")
			managers.player:disable_cooldown_upgrade("cooldown", "overkill_damage_multiplier")
		end

		if attacker_unit and alive(attacker_unit) and attacker_unit:base() and attacker_unit:base().thrower_unit then
			attacker_unit = attacker_unit:base():thrower_unit()
			data.weapon_unit = attack_data.attacker_unit
		end

		if attacker_unit == managers.player:player_unit() then
			if alive(attacker_unit) then
				self:_comment_death(attacker_unit, self._unit)
			end

			self:_show_death_hint(self._unit:base()._tweak_table)
			managers.statistics:killed(data)

			if is_civilian then
				managers.money:civilian_killed()
			end

			self:_check_damage_achievements(attack_data, false)
		end
	end

	local weapon_unit = attack_data.weapon_unit or attacker

	if alive(weapon_unit) and weapon_unit:base() and weapon_unit:base().add_damage_result then
		weapon_unit:base():add_damage_result(self._unit, result.type == "death", damage_percent)
	end

	local i_result = self._result_type_to_idx.fire[result.type] or 0

	self:_send_fire_attack_result(attack_data, attacker, damage_percent, attack_data.col_ray.ray, i_result)
	self:_on_damage_received(attack_data)

	if not is_civilian and attack_data.attacker_unit and alive(attack_data.attacker_unit) then
		managers.player:send_message(Message.OnEnemyShot, nil, self._unit, attack_data)
	end

	result.attack_data = attack_data

	return result
end

function CopDamage:client_check_damage_achievements(weapon_unit, attacker_unit, damage, distance, head_shot)
	if attacker_unit ~= managers.player:player_unit() then
		return
	end

	local fake_ray = {
		distance = distance,
	}
	local attack_data = {
		weapon_unit = weapon_unit,
		attacker_unit = attacker_unit,
		col_ray = fake_ray,
		damage = damage,
	}

	self:_check_damage_achievements(attack_data, head_shot)
end

-- Extra damage on ammobox pickup upgrade
function CopDamage:drop_pickup(extra, has_extra_dmg_double_drop)
	if extra or self._pickup then
		local tracker = self._unit:movement():nav_tracker()
		local position = tracker:lost() and tracker:field_position() or tracker:position()
		local rotation = self._unit:rotation()

		mvector3.set(mvec_1, position)

		if extra then
			mvector3.set_static(mvec_2, math.random(20, 50) * (math.random(1, 2) * 2 - 3), math.random(20, 50) * (math.random(1, 2) * 2 - 3), 0)
			mvector3.add(mvec_1, mvec_2)
		end

		local level_data = tweak_data.levels[managers.job:current_level_id()]

		if level_data and level_data.drop_pickups_to_ground then
			mvector3.set(mvec_2, math.UP)
			mvector3.multiply(mvec_2, -200)
			mvector3.add(mvec_2, mvec_1)

			local ray = self._unit:raycast("ray", mvec_1, mvec_2, "slot_mask", managers.slot:get_mask("world_geometry"))

			if ray then
				mvector3.set(mvec_1, ray.hit_position)
			end
		end

		managers.game_play_central:spawn_pickup({
			name = extra and "ammo" or self._pickup,
			position = mvec_1,
			rotation = rotation,
			has_extra_dmg_double_drop = extra and has_extra_dmg_double_drop,
		})
	end
end
