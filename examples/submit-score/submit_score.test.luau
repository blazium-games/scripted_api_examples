return {
	records_first_and_keeps_personal_best = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local r1 = t.call("submit_score", { user = uid, body = { score = 500, mode = "classic" } })
		t.eq(r1.status, 200)
		t.eq(r1.body.data.best, 500)
		t.eq(r1.body.data.new_record, true)
		t.eq(r1.body.data.plays, 1)

		local r2 = t.call("submit_score", { user = uid, body = { score = 200, mode = "classic" } })
		t.eq(r2.status, 200)
		t.eq(r2.body.data.best, 500)
		t.eq(r2.body.data.new_record, false)
		t.eq(r2.body.data.plays, 2)
	end,

	rejects_negative_and_extra_fields = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local neg = t.call("submit_score", { user = uid, body = { score = -1 } })
		t.eq(neg.status, 400)

		local extra = t.call("submit_score", { user = uid, body = { score = 100, cheat = true } })
		t.eq(extra.status, 400)
	end,

	requires_user_auth = function()
		local r = t.call("submit_score", { body = { score = 100 } })
		t.eq(r.status, 401)
	end,
}
