Hooks:PostHook(TradeManager, "init", "eclipse_init", function(self)
	self._downs_to_restore = 0
	self._is_custody_trade = false
	self._resource_trades_done = 0 -- put a cap on resource trades
end)

function TradeManager:reset_resource_trades_done()
	if self._resource_trades_done then
		self._resource_trades_done = 0 -- reset the done resource trades every control
	end
end

function TradeManager:increment_resource_trade()
	self._resource_trades_done = self._resource_trades_done + 1
end

function TradeManager:get_downs_to_restore()
	local downs_to_restore = 0

	for _, criminal in pairs(managers.groupai:state():all_player_criminals()) do
		local max_criminal_revives = criminal.unit:character_damage():get_revives_max()
		local current_criminal_revives = criminal.unit:character_damage():get_revives()

		downs_to_restore = max_criminal_revives - math.min(max_criminal_revives, current_criminal_revives)
	end

	return downs_to_restore
end

function TradeManager:set_trade_countdown(enabled)
	self._trade_countdown = enabled

	if enabled then
		self:reset_resource_trades_done() -- reset resource trades done when the assault ends
	end

	if Network:is_server() and managers.network then
		managers.network:session():send_to_peers_synched("set_trade_countdown", enabled)
	end
end

function TradeManager:is_trading()
	local has_trading_no_downs_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_no_downs")
	local has_trading_before_first_assault_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_before_first_assault")
	local has_first_response_trades_delay_passed = managers.groupai:state():_first_response_trades_delay_passed()
	local is_first_assault = managers.groupai:state():_is_first_assault()
	local is_recon_over = managers.groupai:state():_is_assault_active()
	return (self._trading_hostage or self._hostage_trade_clbk or self._speaker_snd_event)
		and has_first_response_trades_delay_passed
		and not is_recon_over
		and (
			#self._criminals_to_respawn > 0
			or (((self._downs_to_restore > 0 or has_trading_no_downs_upgrade) and (not is_first_assault or has_trading_before_first_assault_upgrade)) and self._resource_trades_done < 3)
		)
end

function TradeManager:is_trade_allowed(_)
	local has_trading_no_downs_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_no_downs")
	local has_trading_before_first_assault_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_before_first_assault")
	local has_first_response_trades_delay_passed = managers.groupai:state():_first_response_trades_delay_passed()
	local is_first_assault = managers.groupai:state():_is_first_assault()
	local is_recon_over = managers.groupai:state():_is_assault_active()

	---Chat spam start
	-- Change this to update the rate at which the debug messages are updated in chat
	-- Note: If there is no change between the last check and next check it won't update anyways!
	--[[ local delay_before_repeat = 4

	Eclipse.log.chat_spam("is_trade_allowed1", string.format("No current trade: %s", not (self._trading_hostage or self._hostage_trade_clbk) and "pass" or "fail"), delay_before_repeat)
	Eclipse.log.chat_spam("is_trade_allowed2", string.format("Waiting for first response trade delay: %s", has_first_response_trades_delay_passed and "done" or "in progress"), delay_before_repeat)
	Eclipse.log.chat_spam("is_trade_allowed3", string.format("Is recon over: %s", is_recon_over and "waiting" or "done"), delay_before_repeat)
	Eclipse.log.chat_spam(
		"is_trade_allowed4",
		string.format("Have downs to restore or no downs resource trade upgrade: %s", (self._downs_to_restore > 0 or has_trading_no_downs_upgrade) and "pass" or "fail"),
		delay_before_repeat
	)
	Eclipse.log.chat_spam(
		"is_trade_allowed5",
		string.format("Is first assault or has pre-first assault trade upgrade: %s", (not is_first_assault or has_trading_before_first_assault_upgrade) and "pass" or "fail"),
		delay_before_repeat
	)
	Eclipse.log.chat_spam("is_trade_allowed6", string.format("Tradeable hostage exists: %s", managers.groupai:state():hostage_count() > 0 and "pass" or "fail"), delay_before_repeat)
	Eclipse.log.chat_spam("is_trade_allowed7", string.format("Resource trade limit not maxed: %s", self._resource_trades_done < 3 and "pass" or "fail"), delay_before_repeat) ]]
	---Chat spam end

	return Network:is_server()
		and not self._trading_hostage
		and not self._hostage_trade_clbk
		and has_first_response_trades_delay_passed
		and not is_recon_over
		and (#self._criminals_to_respawn > 0 or (((self._downs_to_restore > 0 or has_trading_no_downs_upgrade) and (not is_first_assault or has_trading_before_first_assault_upgrade)) and self._resource_trades_done < 3))
		and not managers.groupai:state():whisper_mode()
		and not self._speaker_snd_event
		and managers.groupai:state():hostage_count() > 0
end

function TradeManager:update(t, dt)
	self._t = t

	if not managers.criminals or not managers.hud then
		return
	end

	if managers.skirmish and managers.skirmish:is_skirmish() then
		return
	end

	if not self._trading_hostage then
		-- Prevent setting custody trade when there's an trade
		self._is_custody_trade = #self._criminals_to_respawn > 0
	end
	self._downs_to_restore = self:get_downs_to_restore()
	local is_trade_allowed = self:is_trade_allowed(t)
	local is_auto_assault_ai_trade = self:update_auto_assault_ai_trade(dt, is_trade_allowed)
	local has_trading_no_downs_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_no_downs")
	local has_trading_before_first_assault_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_before_first_assault")
	local has_first_response_trades_delay_passed = managers.groupai:state():_first_response_trades_delay_passed()
	local is_first_assault = managers.groupai:state():_is_first_assault()
	local is_recon_over = managers.groupai:state():_is_assault_active()
	local assault_phase = managers.groupai:state():besiege_assault_phase()
	local trade_completed = not self._trade_in_progress

	if not self._hostage_remind_t or self._hostage_remind_t < t then
		if
			not self._trading_hostage
			and not self._hostage_trade_clbk
			and has_first_response_trades_delay_passed
			and not is_recon_over
			and (#self._criminals_to_respawn > 0 or (((self._downs_to_restore > 0 or has_trading_no_downs_upgrade) and (not is_first_assault or has_trading_before_first_assault_upgrade)) and self._resource_trades_done < 3))
			and managers.groupai:state():hostage_count() <= 0
			and managers.groupai:state():bain_state()
		then
			local cable_tie_data = managers.player:has_special_equipment("cable_tie")

			if cable_tie_data and Application:digest_value(cable_tie_data.amount, false) > 0 then
				managers.dialog:queue_narrator_dialog("h01x", {})
			elseif self:get_criminal_to_trade(true) ~= nil then
				managers.dialog:queue_narrator_dialog("h22x", {})
			end
		end

		self._hostage_remind_t = t + math.random(60, 120)
	end

	self._trade_counter_tick = self._trade_counter_tick - dt

	if self._is_custody_trade then
		if self._trade_counter_tick <= 0 then
			self._trade_counter_tick = self._trade_counter_tick + 1

			if self._hostage_to_trade and not alive(self._hostage_to_trade.unit) then
				self:cancel_trade()
			end

			for _, crim in ipairs(self._criminals_to_respawn) do
				local crim_data = managers.criminals:character_data_by_name(crim.id)
				local mugshot_id = crim_data and crim_data.mugshot_id
				local mugshot_data = mugshot_id and managers.hud:_get_mugshot_data(mugshot_id)

				if mugshot_data and not mugshot_data.state_name ~= "mugshot_in_custody" then
					managers.hud:set_mugshot_custody(mugshot_id)

					if crim.respawn_penalty > 0 then
						-- Nothing
					end
				end

				if crim.respawn_penalty > 0 then
					crim.respawn_penalty = (self._trade_countdown or managers.groupai:state():is_ai_trade_possible()) and crim.respawn_penalty - 1 or crim.respawn_penalty

					if crim.respawn_penalty <= 0 then
						crim.respawn_penalty = 0
					end
				end
			end
		end

		self._pause_t = math.max(0, self._pause_t - dt)

		if (self._trade_countdown or is_auto_assault_ai_trade) and is_trade_allowed and self._pause_t <= 0 and not managers.player:_is_all_in_custody() and trade_completed then
			print("so ")

			local trade = self:get_criminal_to_trade(true)
			local is_ai_trade_possible = managers.groupai:state():is_ai_trade_possible()

			if trade and Global.game_settings.single_player and not trade.ai and not is_ai_trade_possible then
				trade = nil
			end

			if trade then
				self:_increment_trade_index()

				if is_ai_trade_possible then
					self:clbk_begin_hostage_trade_dialog(1)
				else
					print("so far so good")

					local respawn_t = self._t + math.rand(0.5, 1.25)
					self._hostage_trade_clbk = "TradeManager"

					managers.enemy:add_delayed_clbk(self._hostage_trade_clbk, callback(self, self, "clbk_begin_hostage_trade_dialog", 1), respawn_t)
				end
			end
		end
	else
		if self._trade_counter_tick <= 0 then
			self._trade_counter_tick = self._trade_counter_tick + 1

			if self._hostage_to_trade and not alive(self._hostage_to_trade.unit) then
				self:cancel_trade()
			end
		end

		self._pause_t = math.max(0, self._pause_t - dt)

		if self._trade_countdown and is_trade_allowed and self._pause_t <= 0 and not managers.player:_is_all_in_custody() and trade_completed then
			print("so ")

			self:_increment_trade_index()

			print("so far so good")

			local respawn_t = self._t + math.rand(0.5, 1.25)
			self._hostage_trade_clbk = "TradeManager"

			-- Skip the megaphone event for resource trades
			managers.enemy:add_delayed_clbk(self._hostage_trade_clbk, callback(self, self, "clbk_begin_hostage_trade_dialog", 2), respawn_t)
		end
	end

	if self._hostage_to_trade and alive(self._hostage_to_trade.unit) then
		if is_recon_over and managers.player:has_team_category_upgrade("player", "resource_trading_assault_delay") and not self._is_custody_trade and not self._trade_type_swapped then
			self._hostage_to_trade.unit:interaction():set_tweak_data("hostage_trade_resources")
			self._hostage_to_trade.unit:contour():flash("hostage_trade_resources", 0.5)
			self._trade_type_swapped = true
		elseif assault_phase and assault_phase ~= "anticipation" and assault_phase ~= "control" then
			-- cancel all trades outside of control and anticipation
			self:cancel_trade()
		end
	end
end

-- For some reason this just gets called on tradeable civs between control and anticipation
-- Maybe it's vanilla trading behavior that has a weird naming convention idfk
-- Monitor the behavior of this to be certain it's ok
function TradeManager:clbk_hostage_destroyed(hostage_unit)
	if not self._hostage_to_trade or not self._hostage_to_trade.destroyed_clbk_key then
		return
	end

	self._hostage_to_trade.destroyed_clbk_key = nil
	-- lowkey jank but not sure how else to prevent that crash
	self._hostage_to_trade.death_clbk_key = nil

	if not hostage_unit or not alive(hostage_unit) then
		self:cancel_trade()
	end
end

function TradeManager:clbk_begin_hostage_trade_dialog(i)
	self._trade_type_swapped = false
	self._hostage_trade_clbk = nil

	local char_sync_index = i

	if i == 1 then
		self._megaphone_sound_source = self:_get_megaphone_sound_source()
		self._speaker_snd_event = self._megaphone_sound_source:post_event(
			"mga_t01a_con_plu",
			callback(self, self, "clbk_vo_end_begin_hostage_trade_dialog", {
				i = 2,
				hostage_trade_index = self._hostage_trade_index,
			}),
			nil,
			"end_of_event"
		)

		if not self._speaker_snd_event then
			self:clbk_begin_hostage_trade_dialog(2)
			print("Megaphone fail")
		end

		if self._is_custody_trade then
			managers.network:session():send_to_peers_synched("hostage_trade_dialog", char_sync_index)
		end

		return
	else
		-- Do dialogs for custody trades only
		if self._is_custody_trade then
			local respawn_criminal = self:get_criminal_to_trade(false)

			if not respawn_criminal then
				managers.groupai:state():check_gameover_conditions()
				return
			end

			local ssuffix = managers.criminals:character_static_data_by_name(respawn_criminal.id).ssuffix

			char_sync_index = ssuffix == "a" and 2 or ssuffix == "b" and 3 or ssuffix == "c" and 4 or ssuffix == "d" and 5 or 7

			self:sync_hostage_trade_dialog(char_sync_index)
		end

		local respawn_t = self._t + self.TRADE_DELAY
		self._hostage_trade_clbk = "TradeManager"
		managers.enemy:add_delayed_clbk(self._hostage_trade_clbk, callback(self, self, "clbk_begin_hostage_trade"), respawn_t)
	end
end

-- Prevents trades from auto-completing when all players are down but team AI survive
-- The selected hostage will be based on a healthy player's position if possible
-- If no healthy players are available, it'll try to find a tased player before considering downed players
Hooks:OverrideFunction(TradeManager, "get_possible_criminals", function(...)
	local possible_criminals = {}
	for u_key, u_data in pairs(managers.groupai:state():all_player_criminals()) do
		if not u_data.status then
			table.insert(possible_criminals, u_key)
		end
	end

	if #possible_criminals == 0 then
		for u_key, u_data in pairs(managers.groupai:state():all_player_criminals()) do
			if u_data.status == "electrified" then
				table.insert(possible_criminals, u_key)
			end
		end
		if #possible_criminals == 0 then
			for u_key in pairs(managers.groupai:state():all_player_criminals()) do
				table.insert(possible_criminals, u_key)
			end
		end
	end

	return possible_criminals, nil
end)

function TradeManager:clbk_begin_hostage_trade()
	local possible_criminals, is_instant_trade = self:get_possible_criminals()
	local rescuing_criminal = possible_criminals[math.random(1, #possible_criminals)]
	rescuing_criminal = managers.groupai:state():all_criminals()[rescuing_criminal]
	local rescuing_criminal_pos = nil

	if rescuing_criminal then
		rescuing_criminal_pos = rescuing_criminal.unit:position()
	else
		managers.groupai:state():check_gameover_conditions()
		managers.enemy:add_delayed_clbk(self._hostage_trade_clbk, callback(self, self, "clbk_begin_hostage_trade"), self._t + 5)

		return
	end

	local rot = rescuing_criminal.unit:rotation()
	local best_hostage = self:get_best_hostage(rescuing_criminal_pos)

	if self._is_custody_trade then
		local criminal_to_respawn = self._criminals_to_respawn[1]

		if criminal_to_respawn then
			self:_send_begin_trade(criminal_to_respawn)

			self:begin_hostage_trade(rescuing_criminal_pos, rot, best_hostage, is_instant_trade)
		else
			Application:error("[TradeManager:clbk_begin_hostage_trade] No criminal to respawn!")
			Application:stack_dump()
		end
	else
		self:begin_hostage_trade(rescuing_criminal_pos, rot, best_hostage, is_instant_trade)
	end
end

function TradeManager:begin_hostage_trade(position, rotation, hostage, is_instant_trade, skip_free_criminal, skip_hint, _)
	if hostage then
		local clbk_key = "TradeManager"
		self._trading_hostage = true
		self._hostage_to_trade = hostage

		hostage.unit:brain():set_logic("trade", {
			skip_hint = skip_hint or false,
			is_custody_trade = self._is_custody_trade or false,
		})

		if not hostage.initialized then
			self._hostage_to_trade.death_clbk_key = clbk_key
			self._hostage_to_trade.destroyed_clbk_key = clbk_key

			hostage.unit:character_damage():add_listener(clbk_key, {
				"death",
			}, callback(self, self, "clbk_hostage_died"))
			hostage.unit:base():add_destroy_listener(clbk_key, callback(self, self, "clbk_hostage_destroyed"))

			hostage.initialized = true
		end

		if is_instant_trade then
			self._auto_assault_ai_trade_t = nil

			hostage.unit:brain():on_trade(position, rotation, self._is_custody_trade)

			self._trade_complete = false
		end
	else
		self:cancel_trade()
	end
end

function TradeManager:on_hostage_traded(pos, rotation, is_custody_trade)
	print("RC: Traded hostage!!")

	if self._trade_in_progress then
		return
	end

	if is_custody_trade and NetworkHelper:IsHost() then
		if self._criminal_respawn_clbk then
			return
		end

		self._hostage_to_trade = nil
		self._trade_in_progress = true
		self._hostage_trade_clbk = nil
		local respawn_t = self._t + 1
		local clbk_id = "Respawn_criminal_on_trade"
		self._criminal_respawn_clbk = clbk_id

		-- Monitor the behavior of this...
		managers.enemy:add_delayed_clbk(clbk_id, function()
			callback(self, self, "clbk_respawn_criminal")(pos, rotation)
		end, respawn_t)
	elseif not is_custody_trade then
		self._hostage_to_trade = nil
		self._trade_in_progress = true
		self._hostage_trade_clbk = nil
		self:trade_restore_resources()
	end
end

function TradeManager:trade_restore_resources()
	-- Only host should be able to call this ?
	if Network:is_client() then
		Eclipse:log_chat("Client called host trade function, callstack dumped to Eclipse/log.txt")
		Eclipse.utils.log_traceback()
		return
	end

	self._trading_hostage = nil
	self._trade_in_progress = false

	self:increment_resource_trade()

	local resource_trades_done = self._resource_trades_done or 1
	local is_recon_over = managers.groupai:state():_is_assault_active()
	managers.network:session():send_to_peers("sync_trade_restore_resources", resource_trades_done, not not is_recon_over)

	local has_trading_delay_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_assault_delay")
	if has_trading_delay_upgrade then
		managers.groupai:state():_resource_trade_delay_assault_task(resource_trades_done)
	end

	local has_trading_ammo_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_ammo")
	local has_trading_health_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_health")
	local amount_of_pickups = managers.player:team_upgrade_value("player", "resource_trading_ammo", 0)
	local amount_of_health = managers.player:team_upgrade_value("player", "resource_trading_health", 0)

	local unit = managers.player:player_unit()
	local damage_ext = unit:character_damage()

	if alive(unit) then
		damage_ext:restore_lives(1)
	end

	if has_trading_health_upgrade and not (damage_ext:need_revive() or damage_ext:dead() or damage_ext:is_berserker()) then
		unit:character_damage():restore_health_percentage(amount_of_health[resource_trades_done])

		unit:sound():play("pickup_ammo_health_boost", nil, true)
	end

	-- resource trading for ammo upgrade
	if has_trading_ammo_upgrade then
		local inventory = unit:inventory()

		if not unit:character_damage():dead() and inventory then
			local available_selections = {}

			for i, weapon in pairs(inventory:available_selections()) do
				if inventory:is_equipped(i) then
					table.insert(available_selections, 1, weapon)
				else
					table.insert(available_selections, weapon)
				end
			end

			for _, weapon in ipairs(available_selections) do
				weapon.unit:base():add_ammo(amount_of_pickups[resource_trades_done], false)
				managers.hud:set_ammo_amount(weapon.unit:base():selection_index(), weapon.unit:base():ammo_info())
			end
		end
	end

	if has_trading_delay_upgrade then
		if is_recon_over then
			managers.hud:show_hint({ text = managers.localization:text("hint_trade_down_resources_restored_assault_delay_too_late") })
		else
			managers.hud:show_hint({ text = managers.localization:text("hint_trade_down_resources_restored_assault_delay") })
		end
	elseif has_trading_health_upgrade then
		managers.hud:show_hint({ text = managers.localization:text("hint_trade_down_resources_restored") })
	else
		managers.hud:show_hint({ text = managers.localization:text("hint_trade_down_restored") })
	end

	managers.network:session():send_to_peers_synched("finish_trade", is_recon_over, true)
end

---In the end this becomes very similar to the host one, maybe merge them in the future but not sure
function TradeManager:client_trade_restore_resources(resource_trades_done, is_recon_over)
	self._trading_hostage = nil
	self._trade_in_progress = false

	local unit = managers.player:player_unit()
	local damage_ext = unit:character_damage()
	if alive(unit) then
		damage_ext:restore_lives(1)
	end

	local has_trading_health_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_health")
	if has_trading_health_upgrade and not (damage_ext:need_revive() or damage_ext:dead() or damage_ext:is_berserker()) then
		local amount_of_health = managers.player:team_upgrade_value("player", "resource_trading_health", 0)
		damage_ext:restore_health_percentage(amount_of_health[resource_trades_done])

		unit:sound():play("pickup_ammo_health_boost", nil, true)
	end

	local has_trading_ammo_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_ammo")
	if has_trading_ammo_upgrade then
		local inventory = unit:inventory()

		if not unit:character_damage():dead() and inventory then
			local available_selections = {}

			for i, weapon in pairs(inventory:available_selections()) do
				if inventory:is_equipped(i) then
					table.insert(available_selections, 1, weapon)
				else
					table.insert(available_selections, weapon)
				end
			end

			local amount_of_pickups = managers.player:team_upgrade_value("player", "resource_trading_ammo", 0)
			for _, weapon in ipairs(available_selections) do
				weapon.unit:base():add_ammo(amount_of_pickups[resource_trades_done], false)
				managers.hud:set_ammo_amount(weapon.unit:base():selection_index(), weapon.unit:base():ammo_info())
			end
		end
	end

	local has_trading_delay_upgrade = managers.player:has_team_category_upgrade("player", "resource_trading_assault_delay")
	if has_trading_delay_upgrade then
		if is_recon_over then
			managers.hud:show_hint({ text = managers.localization:text("hint_trade_down_resources_restored_assault_delay_too_late") })
		else
			managers.hud:show_hint({ text = managers.localization:text("hint_trade_down_resources_restored_assault_delay") })
		end
	elseif has_trading_health_upgrade then
		managers.hud:show_hint({ text = managers.localization:text("hint_trade_down_resources_restored") })
	else
		managers.hud:show_hint({ text = managers.localization:text("hint_trade_down_restored") })
	end
end

-- TESTING nil hostage crash fix
function TradeManager:cancel_trade()
	if self._hostage_trade_clbk then
		managers.enemy:remove_delayed_clbk(self._hostage_trade_clbk)

		self._hostage_trade_clbk = nil
	end

	self:_increment_trade_index()

	self._trading_hostage = nil

	local criminal = self:get_criminal_to_trade(false)

	if criminal then
		self:_send_cancel_trade(criminal)
	end

	---Share ownership of self._hostage_to_trade in case its reference gets removed
	---
	---If the crash still happens then the instance is destroyed rather then the reference being lost...
	local hostage_to_trade = self._hostage_to_trade
	if hostage_to_trade then
		if alive(hostage_to_trade.unit) and not hostage_to_trade.unit:character_damage():dead() then
			hostage_to_trade.unit:brain():cancel_trade()
		end

		if hostage_to_trade.death_clbk_key then
			hostage_to_trade.unit:character_damage():remove_listener(hostage_to_trade.death_clbk_key)
		end

		if hostage_to_trade.destroyed_clbk_key then
			hostage_to_trade.unit:base():remove_destroy_listener(hostage_to_trade.destroyed_clbk_key)
		end

		self._hostage_to_trade = nil
	end

	managers.groupai:state():check_gameover_conditions()
end

function TradeManager:trade_complete()
	self._trade_complete = true
	self._trading_hostage = nil
	if self._is_custody_trade then
		self._hostage_to_trade = nil
	end

	self:end_stockholm_syndrome()
end
