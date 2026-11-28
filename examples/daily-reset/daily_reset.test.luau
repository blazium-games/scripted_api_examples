return {
	resets_and_advances_season = function()
		t.clock.set(1764374400) -- 2025-11-29T00:00:00Z
		local r1 = t.call("daily_reset", { service = true })
		t.eq(r1.status, 200)
		t.eq(r1.body.data.season, 1)
		t.eq(r1.body.data.day, "2025-11-29T00:00:00Z")

		t.clock.advance(86400)
		local r2 = t.call("daily_reset", { service = true })
		t.eq(r2.status, 200)
		t.eq(r2.body.data.season, 2)
		t.eq(r2.body.data.day, "2025-11-30T00:00:00Z")
	end,

	blocks_player_caller = function()
		local r = t.call("daily_reset", { user = "ada" })
		t.eq(r.status, 403)
	end,
}
