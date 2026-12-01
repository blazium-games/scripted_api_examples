return {
	increments_paid_call_counter = function()
		local r1 = t.call("paid_oracle", {
			method = "POST",
			body = { prompt = "forecast" },
		})
		t.eq(r1.status, 200)
		t.eq(r1.body.ok, true)
		t.eq(r1.body.data.call_number, 1)
		t.eq(#r1.body.data.digest, 64)

		local r2 = t.call("paid_oracle", {
			method = "POST",
			body = { prompt = "route" },
		})
		t.eq(r2.status, 200)
		t.eq(r2.body.data.call_number, 2)
		t.ok(r1.body.data.digest ~= r2.body.data.digest, "distinct prompts yield distinct digests")
	end,

	rejects_invalid_prompt = function()
		local empty = t.call("paid_oracle", {
			method = "POST",
			body = { prompt = "" },
		})
		t.eq(empty.status, 400)

		local extra = t.call("paid_oracle", {
			method = "POST",
			body = { prompt = "ok", extra = true },
		})
		t.eq(extra.status, 400)
	end,

	rejects_unsupported_method = function()
		local r = t.call("paid_oracle", { method = "GET" })
		t.eq(r.status, 404)
		t.eq(r.body.error.key, "unknown_action")
	end,
}
