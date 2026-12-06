-- Give festive heist reskins their respective tracks
MusicManager.festive_narrative_track_map = {
	["heist_hox_xmn1"] = "track_66",
	["heist_hox_xmn2"] = "track_67",
	["heist_tag_xmn"] = "music_xmn",
	["heist_fex_xmn"] = "track_71",
	["heist_arm"] = "track_09",
	["heist_branchbank_hl"] = "track_05",
}

Hooks:PostHook(MusicManager, "jukebox_set_defaults", "eclipse_jukebox_set_defaults", function(self)
	for name, track in pairs(self.festive_narrative_track_map) do
		self:track_attachment_add(name, track)
	end
end)

Hooks:PostHook(MusicManager, "_set_default_values", "eclipse__set_default_values", function(self)
	for name, track in pairs(self.festive_narrative_track_map) do
		if not Global.music_manager.track_attachment[name] then
			Global.music_manager.track_attachment[name] = track
		end
	end
end)
