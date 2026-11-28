return {
	blocks_direct_http_calls = function()
		local user_post = t.call("grant_bonus", { user = "ada", method = "POST", body = { amount = 100 } })
		t.eq(user_post.status, 403)

		local service_post = t.call("grant_bonus", { service = true, user = "ada", method = "POST", body = { amount = 100 } })
		t.eq(service_post.status, 403)
		t.eq(service_post.body.error.key, "forbidden")
	end,

	allows_internal_api_call_through_trigger = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local r1 = t.call("trigger_bonus", { user = uid })
		t.eq(r1.status, 200)
		t.eq(r1.body.data.bonus_coins, 25)

		local r2 = t.call("trigger_bonus", { user = uid })
		t.eq(r2.status, 409)
	end,

	allows_direct_call_verb_in_tests = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local r = t.call("grant_bonus", { user = uid, method = "CALL", body = { amount = 50 } })
		t.eq(r.status, 200)
		t.eq(r.body.data.bonus_coins, 50)
	end,
}
