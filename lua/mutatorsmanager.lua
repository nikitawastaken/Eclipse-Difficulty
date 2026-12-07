-- Overriding function for adding new mutators. New mutators added via extending "_mutators" table with PostHook don't appear in-game
Hooks:OverrideFunction(MutatorsManager, "init", function(self)
	managers.mutators = self
	self._message_system = MessageSystem:new()
	self._lobby_delay = -1

	if not Global.mutators then
		Global.mutators = {
			mutator_values = {},
			active_on_load = {},
		}
	end

	self._mutators = {
		-- Vanilla mutators (well, their remainings)
		MutatorFriendlyFire:new(self),
		-- New mutators
		MutatorGraceTroll:new(self),
		MutatorMedicDozers:new(self),
		MutatorMaxDiff:new(self),
		MutatorNoOutlines:new(self),
		MutatorOneDown:new(self),
		MutatorBoFlashbang:new(self),
		MutatorTearGas:new(self),
		MutatorTaser:new(self),
		MutatorJerome:new(self),
		MutatorFactionSwapper:new(self),
	}
	self._active_mutators = {}
	local activate = Global.mutators and Global.mutators.active_on_load

	if not self:can_mutators_be_active() then
		activate = false
	end

	if activate then
		for id, data in pairs(Global.mutators.active_on_load) do
			cat_print("jamwil", "[Mutators] Attempting to activate mutator: ", id)

			local mutator = self:get_mutator_from_id(id)

			if mutator then
				table.insert(self:active_mutators(), {
					mutator = mutator,
				})
				cat_print("jamwil", "[Mutators] Activated mutator: ", id)
			else
				cat_print("jamwil", "[Mutators] No mutator with id: ", id)
			end

			for key, value in pairs(data) do
				if Network:is_client() then
					mutator:set_host_value(key, value)
				end
			end
		end
	end

	local setup_mutators = {}

	for _, active_mutator in pairs(self:active_mutators()) do
		table.insert(setup_mutators, active_mutator.mutator)
	end

	table.sort(setup_mutators, function(a, b)
		return b.load_priority < a.load_priority
	end)

	for _, mutator in pairs(setup_mutators) do
		cat_print("jamwil", "[Mutators] Setting up active mutator: ", mutator:id())
		mutator:setup(self)
	end
end)

-- Disable stats + achievements block just in case
function MutatorsManager:should_disable_statistics()
	return false
end

function MutatorsManager:are_achievements_disabled()
	return false
end

-- Remove mutators confirm popup
function MutatorsManager:should_delay_game_start()
	return false
end

function MutatorsManager:send_mutators_notification_to_clients(countdown)
	
end
