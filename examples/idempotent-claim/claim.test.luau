return {
	claims_once_and_rejects_duplicate = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local r1 = t.call("claim", { user = uid, body = { reward_id = "welcome_pack" } })
		t.eq(r1.status, 200)
		t.eq(r1.body.data.total_coins, 100)

		local r2 = t.call("claim", { user = uid, body = { reward_id = "welcome_pack" } })
		t.eq(r2.status, 409)
		t.eq(r2.body.error.key, "already_claimed")

		local r3 = t.call("claim", { user = uid, body = { reward_id = "tutorial_clear" } })
		t.eq(r3.status, 200)
		t.eq(r3.body.data.total_coins, 350)
	end,

	rejects_unknown_reward = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local r = t.call("claim", { user = uid, body = { reward_id = "nope" } })
		t.eq(r.status, 404)
	end,
}
