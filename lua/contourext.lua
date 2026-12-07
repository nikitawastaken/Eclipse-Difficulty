-- Helper function to look for matching ids
function ContourExt:find_id_match(id_match)
	for _, setup in ipairs(self._contour_list or {}) do
		if setup.type and setup.type:match(id_match) then
			return setup.type
		end
	end
end

-- custody hostage trade outline
ContourExt._types.hostage_trade_uncustody = {
	priority = 2,
	material_swap_required = true,
	color = tweak_data.contour.character.more_dangerous_color,
}

-- resources hostage trade outline
ContourExt._types.hostage_trade_resources = {
	priority = 2,
	material_swap_required = true,
	color = tweak_data.contour.character.heal_color,
}

-- resources + delay hostage trade outline
ContourExt._types.hostage_trade_resources_delay = {
	priority = 2,
	material_swap_required = true,
	color = Vector3(0.1, 0.1, 1),
}

-- extra damage ammobox outline
ContourExt._types.extra_damage_ammobox = {
	priority = 2,
	unique = true,
	color = tweak_data.contour.character.more_dangerous_color,
}

table.insert(ContourExt.indexed_types, hostage_trade_uncustody)
table.insert(ContourExt.indexed_types, hostage_trade_resources)
table.insert(ContourExt.indexed_types, extra_damage_ammobox)
table.insert(ContourExt.indexed_types, hostage_trade_resources_delay)

table.sort(ContourExt.indexed_types)

if #ContourExt.indexed_types > 128 then
	Application:error("[ContourExt] max # contour presets exceeded!")
end

--[[
local add_original = ContourExt.add
function ContourExt:add(...)
	local params = { ... }
	call_on_next_update(function()
		add_original(self, unpack(params))
	end)
end
]]
