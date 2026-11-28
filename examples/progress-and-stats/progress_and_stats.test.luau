return {
	records_unlocks_stats_and_events = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local r1 = t.call("achievements", {
			user = uid,
			body = { damage = 500, kills = 4, clear_time_ms = 42000, boss_cleared = true },
		})
		t.eq(r1.status, 200)
		t.eq(r1.body.data.runs_completed, 1)
		t.eq(r1.body.data.unlocked[1], "first_run")
		t.eq(r1.body.data.unlocked[2], "boss_slayer")

		local r2 = t.call("achievements", {
			user = uid,
			body = { damage = 200, kills = 1 },
		})
		t.eq(r2.status, 200)
		t.eq(r2.body.data.runs_completed, 2)
		t.eq(#r2.body.data.unlocked, 0)
	end,

	rejects_invalid_damage = function()
		local r = t.call("achievements", { user = "ada", body = { damage = -10, kills = 1 } })
		t.eq(r.status, 400)
	end,
}
