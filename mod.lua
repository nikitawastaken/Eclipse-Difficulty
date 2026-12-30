if not Eclipse then
	Eclipse = {
		mod_path = ModPath,
		mod_instance = ModInstance,
		save_path = SavePath .. "eclipse.json",
		logging = io.file_is_readable("mods/developer.txt"),
		required = {},
		settings = {
			ponr_assault_text = false,
			faction_assault_text = true,
			max_progression_infamy = 0,
			always_old_hitflash = false,
			player_styles = 1,
			flavor_text_tips = false,
			welcome_message = true,
			disable_christmas = false,
			early_control_music = true,
			force_cg = true,
			team_ai = {
				weapons_of_choice = 1,
				no_crouch = false,
				block_slow_vehicles = true,
				stop_at_player = false,
				announce_low_hp = true,
				hold_position = false,
				battle_cries = true,
				defend_reviving = true,
				secure_loot = true,
				combat_movement = false,
				follow_behavior = 1,
				revive_distance = 15,
				drop_bag_percentage = 0.25,
				targeting_priority = {
					base_priority = 1,
					player_aim = 1.5,
					critical = 2,
					marked = 1.5,
					domination = 2,
					defend = 1.5,
					turret = 0.5,
					enemies = { -- Additional targeting priority multipliers based on enemy tags
						spooc = 2,
						medic = 2,
						taser = 1.75,
						sniper = 1.5,
						tank = 1.5,
						shield = 1,
						city_shield = 1.25,
						city_sniper = 1.5,
						city_tank = 1.75,
						tank_medic = 2,
					},
				},
			},
		},
		loaded_elements = false,
	}

	function Eclipse:require(file)
		local path = self.mod_path .. "req/" .. file .. ".lua"
		return io.file_is_readable(path) and blt.vm.dofile(path)
	end

	function Eclipse:require_lua(file)
		local path = self.mod_path .. "lua/" .. file .. ".lua"
		return io.file_is_readable(path) and blt.vm.dofile(path)
	end

	-- Similar to Eclipse:require() but does all found files in a folder
	-- Supports only single returns for each file
	function Eclipse:require_all_in_folder(folder)
		local results = {}
		local path = self.mod_path .. "req/" .. folder .. "/"
		for _, file in pairs(file.GetFiles(path)) do
			local result = blt.vm.dofile(path .. file)
			table.insert(results, result)
		end
		return next(results) and results
	end

	function Eclipse:instance_script_patches()
		if self._instance_script_patches == nil then
			local level_id = Global.game_settings and Global.game_settings.level_id
			if level_id then
				self._instance_script_patches = self:require("instance_script/" .. level_id:gsub("_night$", ""):gsub("_day$", ""):gsub("_skip1$", ""):gsub("_skip2$", ""):gsub("_xmas$", "")) or false
			end
		end

		return self._instance_script_patches
	end

	function Eclipse:mission_script_patches()
		if self._mission_script_patches == nil then
			local level_id = Global.game_settings and Global.game_settings.level_id
			if level_id then
				self._mission_script_patches = self:require("mission_script/" .. level_id:gsub("_night$", ""):gsub("_day$", ""):gsub("_skip1$", ""):gsub("_skip2$", ""):gsub("_xmas$", "")) or false
			end
		end
		return self._mission_script_patches
	end

	function Eclipse:mission_script_add()
		-- Eclipse.loaded_elements = false -- Why is this here?
		if self._mission_script_add == nil then
			local level_id = Global.game_settings and Global.game_settings.level_id
			if level_id then
				self._mission_script_add = self:require("mission_script_add/" .. level_id:gsub("_night$", ""):gsub("_day$", ""):gsub("_skip1$", ""):gsub("_skip2$", ""):gsub("_xmas$", "")) or false
			end
		end
		return self._mission_script_add
	end

	function Eclipse:log_console(str, ...)
		if self.logging then
			log("[EclipseOverhaul] " .. str:format(...))
		end
	end

	function Eclipse:warn_console(str, ...)
		log("[EclipseOverhaul][Warning] " .. str:format(...))
	end

	function Eclipse:error_console(str, ...)
		log("[EclipseOverhaul][Error] " .. str:format(...))
	end

	function Eclipse:log_chat(...)
		managers.chat:_receive_message(managers.chat.GAME, "Eclipse Debug", table.concat({ ... }, " "), Color.green)
	end

	function Eclipse:log_chat_interval(int, ...)
		if not self._last_chat_t or (self._last_chat_t + int) < Application:time() then
			managers.chat:_receive_message(managers.chat.GAME, "Eclipse Debug", table.concat({ ... }, " "), Color.green)
			self._last_chat_t = Application:time()
		end
	end

	function Eclipse:log_chat_unique(...)
		local vals = { ... }
		if Eclipse._old_chat_vals then
			if #Eclipse._old_chat_vals == #vals then
				for i, msg in ipairs(vals) do
					if Eclipse._old_chat_vals[i] ~= msg then
						Eclipse:log_chat(unpack(vals))
						Eclipse._old_chat_vals = vals
						break
					end
				end
			else
				Eclipse:log_chat(unpack(vals))
				Eclipse._old_chat_vals = vals
			end
		else
			Eclipse:log_chat(unpack(vals))
			Eclipse._old_chat_vals = vals
		end
	end

	function Eclipse:play_early_control_music()
		if self.settings.early_control_music and managers.music then
			managers.music:post_event(tweak_data.levels:get_music_event("control"))
		end
	end

	-- Setup classes
	Eclipse:require("class/EclipseWeightedSelector")

	Eclipse.utils = Eclipse:require("utils")
	Eclipse.scripted_enemy = Eclipse:require("scripted_enemies")
	Eclipse.access_filter = Eclipse:require("access_filter_presets")
	Eclipse.preferred = Eclipse:require("preferred_groups")
	Eclipse.mission_elements = Eclipse:require("mission_elements")
	Eclipse.log = Eclipse:require("log")

	Eclipse:require("killbeardlib")

	Hooks:Add("LocalizationManagerPostInit", "LocalizationManagerPostInitEclipse", function(loc)
		local language_tbl = {
			[("english"):key()] = "en",
			[("schinese"):key()] = "schinese",
			[("russian"):key()] = "ru",
		}

		local language = language_tbl[SystemInfo:language():key()] or "en"
		local path = Eclipse.mod_path .. "loc/" .. language
		path = file.DirectoryExists(path) and path or Eclipse.mod_path .. "loc/en"
		local files = file.GetFiles(path .. "/")

		if files then
			for _, f in pairs(files) do
				loc:load_localization_file(path .. "/" .. f)
			end
		end
	end)

	-- Check for common mod conflicts
	Hooks:Add("MenuManagerOnOpenMenu", "MenuManagerOnOpenMenuEclipse", function()
		if Global.sh_mod_conflicts then
			return
		end

		Global.sh_mod_conflicts = {}
		local conflicting_mods = Eclipse:require("mod_conflicts") or {}
		for _, mod in pairs(BLT.Mods:Mods()) do
			if mod:IsEnabled() and conflicting_mods[mod:GetName()] then
				table.insert(Global.sh_mod_conflicts, mod:GetName())
			end
		end

		if #Global.sh_mod_conflicts > 0 then
			local message = "The following mod(s) are likely to cause unintended behavior or crashes in combination with Eclipse:\n\n"
			local buttons = {
				{
					text = "Disable conflicting mods",
					callback = function()
						for _, mod_name in pairs(Global.sh_mod_conflicts) do
							local mod = BLT.Mods:GetModByName(mod_name)
							if mod then
								mod:SetEnabled(false, true)
							end
						end
						MenuCallbackHandler:perform_blt_save()
					end,
				},
				{
					text = "Keep enabled (not recommended)",
				},
			}
			QuickMenu:new("Warning", message .. table.concat(Global.sh_mod_conflicts, "\n"), buttons, true)
		end
	end)

	-- Create settings menu
	Hooks:Add("MenuManagerBuildCustomMenus", "MenuManagerBuildCustomMenusEclipse", function(_, nodes)
		local menu_id = "eclipse_menu"
		MenuHelper:NewMenu(menu_id)

		function MenuCallbackHandler:eclipse_ponr_assault_text_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.ponr_assault_text = enabled
		end

		function MenuCallbackHandler:eclipse_faction_assault_text_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.faction_assault_text = enabled
		end

		function MenuCallbackHandler:eclipse_max_progression_infamy_edit(item)
			local value = math.floor(item:value() + 0.5)

			Eclipse.settings.max_progression_infamy = value
		end

		function MenuCallbackHandler:eclipse_always_old_hitflash_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.always_old_hitflash = enabled
		end

		function MenuCallbackHandler:eclipse_flavor_text_tips_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.flavor_text_tips = enabled
		end

		function MenuCallbackHandler:eclipse_disable_christmas_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.disable_christmas = enabled
		end

		function MenuCallbackHandler:eclipse_player_styles_setting(item)
			local value = item:value()

			Eclipse.settings.player_styles = value
		end

		function MenuCallbackHandler:eclipse_early_control_music_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.early_control_music = enabled
		end

		function MenuCallbackHandler:eclipse_force_color_grading_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.force_cg = enabled
		end

		function MenuCallbackHandler:eclipse_save()
			io.save_as_json(Eclipse.settings, Eclipse.save_path)
		end

		MenuHelper:AddToggle({
			id = "ponr_assault_text",
			title = "eclipse_menu_ponr_assault_text",
			desc = "eclipse_menu_ponr_assault_text_desc",
			callback = "eclipse_ponr_assault_text_toggle",
			value = Eclipse.settings.ponr_assault_text,
			menu_id = menu_id,
			priority = 100,
		})

		MenuHelper:AddToggle({
			id = "faction_assault_text",
			title = "eclipse_menu_faction_assault_text",
			desc = "eclipse_menu_faction_assault_text_desc",
			callback = "eclipse_faction_assault_text_toggle",
			value = Eclipse.settings.faction_assault_text,
			menu_id = menu_id,
			priority = 100,
		})

		MenuHelper:AddSlider({
			id = "max_progression_infamy",
			title = "eclipse_menu_max_progression_infamy",
			desc = "eclipse_menu_max_progression_infamy_desc",
			callback = "eclipse_max_progression_infamy_edit",
			value = Eclipse.settings.max_progression_infamy,
			menu_id = menu_id,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 500,
			step = 1,
			display_precision = 0,
			priority = 100,
		})

		MenuHelper:AddToggle({
			id = "always_old_hitflash",
			title = "eclipse_menu_always_old_hitflash",
			desc = "eclipse_menu_always_old_hitflash_desc",
			callback = "eclipse_always_old_hitflash_toggle",
			value = Eclipse.settings.always_old_hitflash,
			menu_id = menu_id,
			priority = 100,
		})

		MenuHelper:AddToggle({
			id = "flavor_text_tips",
			title = "eclipse_menu_flavor_text_tips",
			desc = "eclipse_menu_flavor_text_tips_desc",
			callback = "eclipse_flavor_text_tips_toggle",
			value = Eclipse.settings.flavor_text_tips,
			menu_id = menu_id,
			priority = 100,
		})

		MenuHelper:AddMultipleChoice({
			id = "player_styles",
			title = "eclipse_menu_player_styles",
			desc = "eclipse_menu_player_styles_desc",
			callback = "eclipse_player_styles_setting",
			items = {
				"eclipse_menu_player_styles_vanilla",
				"eclipse_menu_player_styles_expanded",
				"eclipse_menu_player_styles_none",
			},
			value = Eclipse.settings.player_styles,
			menu_id = menu_id,
			priority = 100,
		})

		MenuHelper:AddToggle({
			id = "disable_christmas",
			title = "eclipse_menu_disable_christmas",
			desc = "eclipse_menu_disable_christmas_desc",
			callback = "eclipse_disable_christmas_toggle",
			value = Eclipse.settings.disable_christmas,
			menu_id = menu_id,
			priority = 100,
		})

		MenuHelper:AddToggle({
			id = "early_control_music",
			title = "eclipse_menu_early_control_music",
			desc = "eclipse_menu_early_control_music_desc",
			callback = "eclipse_early_control_music_toggle",
			value = Eclipse.settings.early_control_music,
			menu_id = menu_id,
			priority = 100,
		})

		MenuHelper:AddToggle({
			id = "force_cg",
			title = "eclipse_menu_force_cg",
			desc = "eclipse_menu_force_cg_desc",
			callback = "eclipse_force_color_grading_toggle",
			value = Eclipse.settings.force_cg,
			menu_id = menu_id,
			priority = 100,
		})

		MenuHelper:AddDivider({
			id = "divider_1",
			size = 20,
			menu_id = menu_id,
			priority = 1,
		})

		nodes[menu_id] = MenuHelper:BuildMenu(menu_id, { back_callback = "eclipse_save" })
		MenuHelper:AddMenuItem(nodes["blt_options"], menu_id, "eclipse_menu_main")

		-- Team AI settings
		local menu_id_team_ai = "eclipse_menu_team_ai"
		MenuHelper:NewMenu(menu_id_team_ai)

		function MenuCallbackHandler:eclipse_team_ai_weapons_of_choice_setting(item)
			local value = item:value()

			Eclipse.settings.team_ai.weapons_of_choice = value
		end

		MenuHelper:AddMultipleChoice({
			id = "team_ai_weapons_of_choice",
			title = "eclipse_menu_team_ai_weapons_of_choice",
			desc = "eclipse_menu_team_ai_weapons_of_choice_desc",
			callback = "eclipse_team_ai_weapons_of_choice_setting",
			items = {
				"eclipse_menu_team_ai_weapons_of_choice_vanilla",
				"eclipse_menu_team_ai_weapons_of_choice_lorefriendly",
				"eclipse_menu_team_ai_weapons_of_choice_classic",
			},
			value = Eclipse.settings.team_ai.weapons_of_choice,
			menu_id = menu_id_team_ai,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_no_crouch_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.team_ai.no_crouch = enabled
		end

		MenuHelper:AddToggle({
			id = "team_ai_no_crouch",
			title = "eclipse_menu_team_ai_no_crouch",
			desc = "eclipse_menu_team_ai_no_crouch_desc",
			callback = "eclipse_team_ai_no_crouch_toggle",
			value = Eclipse.settings.team_ai.no_crouch,
			menu_id = menu_id_team_ai,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_block_slow_vehicles_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.team_ai.block_slow_vehicles = enabled
		end

		MenuHelper:AddToggle({
			id = "team_ai_block_slow_vehicles",
			title = "eclipse_menu_team_ai_block_slow_vehicles",
			desc = "eclipse_menu_team_ai_block_slow_vehicles_desc",
			callback = "eclipse_team_ai_block_slow_vehicles_toggle",
			value = Eclipse.settings.team_ai.block_slow_vehicles,
			menu_id = menu_id_team_ai,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_stop_at_player_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.team_ai.stop_at_player = enabled
		end

		MenuHelper:AddToggle({
			id = "team_ai_stop_at_player",
			title = "eclipse_menu_team_ai_stop_at_player",
			desc = "eclipse_menu_team_ai_stop_at_player_desc",
			callback = "eclipse_team_ai_stop_at_player_toggle",
			value = Eclipse.settings.team_ai.stop_at_player,
			menu_id = menu_id_team_ai,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_defend_reviving_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.team_ai.defend_reviving = enabled
		end

		MenuHelper:AddToggle({
			id = "team_ai_defend_reviving",
			title = "eclipse_menu_team_ai_defend_reviving",
			desc = "eclipse_menu_team_ai_defend_reviving_desc",
			callback = "eclipse_team_ai_defend_reviving_toggle",
			value = Eclipse.settings.team_ai.defend_reviving,
			menu_id = menu_id_team_ai,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_announce_low_hp_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.team_ai.announce_low_hp = enabled
		end

		MenuHelper:AddToggle({
			id = "team_ai_announce_low_hp",
			title = "eclipse_menu_team_ai_announce_low_hp",
			desc = "eclipse_menu_team_ai_announce_low_hp_desc",
			callback = "eclipse_team_ai_announce_low_hp_toggle",
			value = Eclipse.settings.team_ai.announce_low_hp,
			menu_id = menu_id_team_ai,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_hold_position_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.team_ai.hold_position = enabled
		end

		MenuHelper:AddToggle({
			id = "team_ai_hold_position",
			title = "eclipse_menu_team_ai_hold_position",
			desc = "eclipse_menu_team_ai_hold_position_desc",
			callback = "eclipse_team_ai_hold_position_toggle",
			value = Eclipse.settings.team_ai.hold_position,
			menu_id = menu_id_team_ai,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_battle_cries_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.team_ai.battle_cries = enabled
		end

		MenuHelper:AddToggle({
			id = "team_ai_battle_cries",
			title = "eclipse_menu_team_ai_battle_cries",
			desc = "eclipse_menu_team_ai_battle_cries_desc",
			callback = "eclipse_team_ai_battle_cries_toggle",
			value = Eclipse.settings.team_ai.battle_cries,
			menu_id = menu_id_team_ai,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_secure_loot_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.team_ai.secure_loot = enabled
		end

		MenuHelper:AddToggle({
			id = "team_ai_secure_loot",
			title = "eclipse_menu_team_ai_secure_loot ",
			desc = "eclipse_menu_team_ai_secure_loot_desc",
			callback = "eclipse_team_ai_secure_loot_toggle",
			value = Eclipse.settings.team_ai.secure_loot,
			menu_id = menu_id_team_ai,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_combat_movement_toggle(item)
			local enabled = (item:value() == "on")
			Eclipse.settings.team_ai.combat_movement = enabled
		end

		MenuHelper:AddToggle({
			id = "team_ai_combat_movement",
			title = "eclipse_menu_team_ai_combat_movement",
			desc = "eclipse_menu_team_ai_combat_movement_desc",
			callback = "eclipse_team_ai_combat_movement_toggle",
			value = Eclipse.settings.team_ai.combat_movement,
			menu_id = menu_id_team_ai,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_follow_behavior_setting(item)
			local value = item:value()
			Eclipse.settings.team_ai.follow_behavior = value
		end

		MenuHelper:AddMultipleChoice({
			id = "team_ai_follow_behavior",
			title = "eclipse_menu_team_ai_follow_behavior",
			desc = "eclipse_menu_team_ai_follow_behavior_desc",
			callback = "eclipse_team_ai_follow_behavior_setting",
			items = {
				"eclipse_menu_team_ai_follow_behavior_close",
				"eclipse_menu_team_ai_follow_behavior_medium",
				"eclipse_menu_team_ai_follow_behavior_far",
			},
			value = Eclipse.settings.team_ai.follow_behavior,
			menu_id = menu_id_team_ai,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_revive_distance_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.revive_distance = value
		end

		MenuHelper:AddSlider({
			id = "team_ai_revive_distance",
			title = "eclipse_menu_team_ai_revive_distance",
			desc = "eclipse_menu_team_ai_revive_distance_desc",
			callback = "eclipse_team_ai_revive_distance_edit",
			value = Eclipse.settings.team_ai.revive_distance,
			menu_id = menu_id_team_ai,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 50,
			step = 1,
			display_precision = 0,
			priority = 100,
		})

		function MenuCallbackHandler:eclipse_team_ai_drop_bag_percentage_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.drop_bag_percentage = value
		end

		MenuHelper:AddSlider({
			id = "team_ai_drop_bag_percentage",
			title = "eclipse_menu_team_ai_drop_bag_percentage",
			desc = "eclipse_menu_team_ai_drop_bag_percentage_desc",
			callback = "eclipse_team_ai_drop_bag_percentage_edit",
			value = Eclipse.settings.team_ai.drop_bag_percentage,
			menu_id = menu_id_team_ai,
			is_percentage = true,
			show_value = true,
			min = 0,
			max = 1,
			display_scale = 100,
			display_precision = 0,
			priority = 100,
		})

		MenuHelper:AddDivider({
			id = "divider_2",
			size = 20,
			menu_id = menu_id_team_ai,
			priority = 1,
		})

		nodes[menu_id_team_ai] = MenuHelper:BuildMenu(menu_id_team_ai, { back_callback = "eclipse_save" })
		MenuHelper:AddMenuItem(nodes[menu_id], menu_id_team_ai, "eclipse_menu_team_ai", "eclipse_menu_team_ai_desc")

		function MenuCallbackHandler:eclipse_team_ai_targeting_base_priority_setting(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.base_priority = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_player_aim_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.player_aim = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_critical_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.critical = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_marked_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.marked = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_domination_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.domination = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_defend_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.defend = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_turret_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.turret = value
		end

		local menu_id_team_ai_targeting = "eclipse_menu_team_ai_targeting"
		MenuHelper:NewMenu(menu_id_team_ai_targeting)

		MenuHelper:AddMultipleChoice({
			id = "team_ai_targeting_base_priority",
			title = "eclipse_menu_team_ai_targeting_base_priority",
			desc = "eclipse_menu_team_ai_targeting_base_priority_desc",
			callback = "eclipse_team_ai_targeting_base_priority_setting",
			items = {
				"eclipse_menu_team_ai_targeting_weapon_stats",
				"eclipse_menu_team_ai_targeting_distance",
				"eclipse_menu_team_ai_targeting_vanilla",
			},
			value = Eclipse.settings.team_ai.base_priority,
			menu_id = menu_id_team_ai_targeting,
			priority = 100,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_player_aim",
			title = "eclipse_menu_team_ai_targeting_player_aim",
			desc = "eclipse_menu_team_ai_targeting_player_aim_desc",
			callback = "eclipse_team_ai_targeting_player_aim_edit",
			value = Eclipse.settings.team_ai.targeting_priority.player_aim,
			menu_id = menu_id_team_ai_targeting,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 100,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_critical",
			title = "eclipse_menu_team_ai_targeting_critical",
			desc = "eclipse_menu_team_ai_targeting_critical_desc",
			callback = "eclipse_team_ai_targeting_critical_edit",
			value = Eclipse.settings.team_ai.targeting_priority.critical,
			menu_id = menu_id_team_ai_targeting,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 100,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_marked",
			title = "eclipse_menu_team_ai_targeting_marked",
			desc = "eclipse_menu_team_ai_targeting_marked_desc",
			callback = "eclipse_team_ai_targeting_marked_edit",
			value = Eclipse.settings.team_ai.targeting_priority.marked,
			menu_id = menu_id_team_ai_targeting,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 100,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_domination",
			title = "eclipse_menu_team_ai_targeting_domination",
			desc = "eclipse_menu_team_ai_targeting_domination_desc",
			callback = "eclipse_team_ai_targeting_domination_edit",
			value = Eclipse.settings.team_ai.targeting_priority.domination,
			menu_id = menu_id_team_ai_targeting,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 100,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_defend",
			title = "eclipse_menu_team_ai_targeting_defend",
			desc = "eclipse_menu_team_ai_targeting_defend_desc",
			callback = "eclipse_team_ai_targeting_defend_edit",
			value = Eclipse.settings.team_ai.targeting_priority.defend,
			menu_id = menu_id_team_ai_targeting,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 100,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_turret",
			title = "eclipse_menu_team_ai_targeting_turret",
			desc = "eclipse_menu_team_ai_targeting_turret_desc",
			callback = "eclipse_team_ai_targeting_turret_edit",
			value = Eclipse.settings.team_ai.targeting_priority.turret,
			menu_id = menu_id_team_ai_targeting,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 100,
		})

		nodes[menu_id_team_ai_targeting] = MenuHelper:BuildMenu(menu_id_team_ai_targeting, { back_callback = "eclipse_save" })
		MenuHelper:AddMenuItem(nodes[menu_id_team_ai], menu_id_team_ai_targeting, "eclipse_menu_team_ai_targeting", "eclipse_menu_team_ai_targeting_desc")

		function MenuCallbackHandler:eclipse_team_ai_targeting_enemies_spooc_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.enemies.spooc = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_enemies_medic_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.enemies.medic = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_enemies_taser_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.enemies.taser = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_enemies_sniper_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.enemies.sniper = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_enemies_tank_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.enemies.tank = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_enemies_shield_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.enemies.shield = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_enemies_city_shield_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.enemies.city_shield = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_enemies_city_sniper_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.enemies.city_sniper = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_enemies_city_tank_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.enemies.city_tank = value
		end

		function MenuCallbackHandler:eclipse_team_ai_targeting_enemies_tank_medic_edit(item)
			local value = item:value()
			Eclipse.settings.team_ai.targeting_priority.enemies.tank_medic = value
		end

		local menu_id_team_ai_targeting_enemies = "eclipse_menu_team_ai_targeting_enemies"
		MenuHelper:NewMenu(menu_id_team_ai_targeting_enemies)

		MenuHelper:AddSlider({
			id = "team_ai_targeting_enemies_spooc",
			title = "eclipse_menu_team_ai_targeting_enemies_spooc",
			desc = "eclipse_menu_team_ai_targeting_enemies_spooc_desc",
			callback = "eclipse_team_ai_targeting_enemies_spooc_edit",
			value = Eclipse.settings.team_ai.targeting_priority.enemies.spooc,
			menu_id = menu_id_team_ai_targeting_enemies,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 10,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_enemies_medic",
			title = "eclipse_menu_team_ai_targeting_enemies_medic",
			desc = "eclipse_menu_team_ai_targeting_enemies_medic_desc",
			callback = "eclipse_team_ai_targeting_enemies_medic_edit",
			value = Eclipse.settings.team_ai.targeting_priority.enemies.medic,
			menu_id = menu_id_team_ai_targeting_enemies,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 9,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_enemies_taser",
			title = "eclipse_menu_team_ai_targeting_enemies_taser",
			desc = "eclipse_menu_team_ai_targeting_enemies_taser_desc",
			callback = "eclipse_team_ai_targeting_enemies_taser_edit",
			value = Eclipse.settings.team_ai.targeting_priority.enemies.taser,
			menu_id = menu_id_team_ai_targeting_enemies,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 8,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_enemies_sniper",
			title = "eclipse_menu_team_ai_targeting_enemies_sniper",
			desc = "eclipse_menu_team_ai_targeting_enemies_sniper_desc",
			callback = "eclipse_team_ai_targeting_enemies_sniper_edit",
			value = Eclipse.settings.team_ai.targeting_priority.enemies.sniper,
			menu_id = menu_id_team_ai_targeting_enemies,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 7,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_enemies_tank",
			title = "eclipse_menu_team_ai_targeting_enemies_tank",
			desc = "eclipse_menu_team_ai_targeting_enemies_tank_desc",
			callback = "eclipse_team_ai_targeting_enemies_tank_edit",
			value = Eclipse.settings.team_ai.targeting_priority.enemies.tank,
			menu_id = menu_id_team_ai_targeting_enemies,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 6,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_enemies_shield",
			title = "eclipse_menu_team_ai_targeting_enemies_shield",
			desc = "eclipse_menu_team_ai_targeting_enemies_shield_desc",
			callback = "eclipse_team_ai_targeting_enemies_shield_edit",
			value = Eclipse.settings.team_ai.targeting_priority.enemies.shield,
			menu_id = menu_id_team_ai_targeting_enemies,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 5,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_enemies_city_shield",
			title = "eclipse_menu_team_ai_targeting_enemies_city_shield",
			desc = "eclipse_menu_team_ai_targeting_enemies_city_shield_desc",
			callback = "eclipse_team_ai_targeting_enemies_city_shield_edit",
			value = Eclipse.settings.team_ai.targeting_priority.enemies.city_shield,
			menu_id = menu_id_team_ai_targeting_enemies,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 4,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_enemies_city_sniper",
			title = "eclipse_menu_team_ai_targeting_enemies_city_sniper",
			desc = "eclipse_menu_team_ai_targeting_enemies_city_sniper_desc",
			callback = "eclipse_team_ai_targeting_enemies_city_sniper_edit",
			value = Eclipse.settings.team_ai.targeting_priority.enemies.city_sniper,
			menu_id = menu_id_team_ai_targeting_enemies,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 3,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_enemies_city_tank",
			title = "eclipse_menu_team_ai_targeting_enemies_city_tank",
			desc = "eclipse_menu_team_ai_targeting_enemies_city_tank_desc",
			callback = "eclipse_team_ai_targeting_enemies_city_tank_edit",
			value = Eclipse.settings.team_ai.targeting_priority.enemies.city_tank,
			menu_id = menu_id_team_ai_targeting_enemies,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 2,
		})

		MenuHelper:AddSlider({
			id = "team_ai_targeting_enemies_tank_medic",
			title = "eclipse_menu_team_ai_targeting_enemies_tank_medic",
			desc = "eclipse_menu_team_ai_targeting_enemies_tank_medic_desc",
			callback = "eclipse_team_ai_targeting_enemies_tank_medic_edit",
			value = Eclipse.settings.team_ai.targeting_priority.enemies.tank_medic,
			menu_id = menu_id_team_ai_targeting_enemies,
			is_percentage = false,
			show_value = true,
			min = 0,
			max = 5,
			step = 0.25,
			display_precision = 2,
			priority = 1,
		})

		nodes[menu_id_team_ai_targeting_enemies] = MenuHelper:BuildMenu(menu_id_team_ai_targeting_enemies, { back_callback = "eclipse_save" })
		MenuHelper:AddMenuItem(nodes[menu_id_team_ai_targeting], menu_id_team_ai_targeting_enemies, "eclipse_menu_team_ai_targeting_enemies", "eclipse_menu_team_ai_targeting_enemies_desc")
	end)

	-- Load settings
	if io.file_is_readable(Eclipse.save_path) then
		local data = io.load_as_json(Eclipse.save_path)
		if data then
			local function merge(tbl1, tbl2)
				for k, v in pairs(tbl2) do
					if type(tbl1[k]) == type(v) then
						if type(v) == "table" then
							merge(tbl1[k], v)
						else
							tbl1[k] = v
						end
					end
				end
			end
			merge(Eclipse.settings, data)
		end
	end

	-- Notify about required game restart
	Hooks:Add("MenuManagerPostInitialize", "MenuManagerPostInitializeEclipse", function()
		Hooks:PostHook(BLTViewModGui, "clbk_toggle_enable_state", "sh_clbk_toggle_enable_state", function(self)
			if self._mod:GetName() == "Eclipse" then
				QuickMenu:new("Information", "A game restart is required to fully " .. (self._mod:IsEnabled() and "enable" or "disable") .. " all parts of Eclipse!", {}, true)
			end
		end)
	end)

	-- Disable some of "The Fixes"
	TheFixesPreventer = TheFixesPreventer or {}
	TheFixesPreventer.crash_upd_aim_coplogicattack = true
	TheFixesPreventer.fix_copmovement_aim_state_discarded = true
	TheFixesPreventer.tank_remove_recoil_anim = true
	TheFixesPreventer.fix_ai_set_attention = true
	TheFixesPreventer.tank_walk_near_players = true
	TheFixesPreventer.fix_hostages_not_moving = true

	-- Remove this function cause it (somehow) causes crashes in a very convoluted way that's difficult to fix in a "sane" way
	function CoreDebug.class_name(...) end
end

if RequiredScript and not Eclipse.required[RequiredScript] then
	local fname = Eclipse.mod_path .. RequiredScript:gsub(".+/(.+)", "lua/%1.lua")
	if io.file_is_readable(fname) then
		dofile(fname)
	end

	Eclipse.required[RequiredScript] = true
end
