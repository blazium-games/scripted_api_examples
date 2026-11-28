return {
	reads_top_rank_around_and_count = function()
		local p1 = "p1_" .. std.crypto.random_hex(4)
		local p2 = "p2_" .. std.crypto.random_hex(4)
		local p3 = "p3_" .. std.crypto.random_hex(4)

		t.call("seed", { service = true, body = { board = "high", user = p1, score = 100 } })
		t.call("seed", { service = true, body = { board = "high", user = p2, score = 950 } })
		t.call("seed", { service = true, body = { board = "high", user = p3, score = 450 } })

		local res = t.call("leaderboard", {
			method = "GET",
			query = { board = "high", limit = "2", user = p3, around = "1" },
		})
		t.eq(res.status, 200)
		t.eq(res.body.ok, true)
		t.ok(res.body.data.count >= 3, "count includes all submitted entries")
		t.eq(#res.body.data.top, 2)
		t.eq(res.body.data.top[1].user, p2)
		t.eq(res.body.data.player.rank, 2)
		t.eq(res.body.data.player.score, 450)
		t.ok(#res.body.data.around >= 1, "around returns nearby entries")
	end,

	rejects_unknown_board = function()
		local res = t.call("leaderboard", { method = "GET", query = { board = "missing" } })
		t.eq(res.status, 404)
	end,
}
