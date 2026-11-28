return {
	calls_internal_credit_and_get_balance = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local r1 = t.call("match_end", { user = uid, body = { won = true } })
		t.eq(r1.status, 200)
		t.eq(r1.body.data.awarded, 50)
		t.eq(r1.body.data.coins, 50)
		t.eq(r1.body.data.matches, 1)

		local r2 = t.call("match_end", { user = uid, body = { won = false } })
		t.eq(r2.status, 200)
		t.eq(r2.body.data.coins, 60)
		t.eq(r2.body.data.matches, 2)
	end,

	cannot_invoke_call_action_over_http = function()
		local r = t.call("ledger/credit", { user = "ada", method = "POST", body = { coins = 9999 } })
		t.eq(r.status, 404)
	end,
}
