return {
	allows_valid_actions_within_window = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local r1 = t.call("burst", { user = uid, body = { action = "ping" } })
		t.eq(r1.status, 200)
		t.eq(r1.body.data.count, 1)

		local r2 = t.call("burst", { user = uid, body = { action = "reroll" } })
		t.eq(r2.status, 200)
		t.eq(r2.body.data.count, 1)
	end,

	rejects_unknown_action = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local r = t.call("burst", { user = uid, body = { action = "spam" } })
		t.eq(r.status, 400)
	end,
}
