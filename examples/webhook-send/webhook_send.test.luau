return {
	queues_webhook_on_allowlisted_host = function()
		local r = t.call("notify", {
			service = true,
			body = { event = "season_end", payload = { season = 4 } },
		})
		t.eq(r.status, 200)
		t.eq(r.body.data.queued, true)
	end,

	rejects_unallowlisted_webhook_host = function()
		local r = t.call("notify", {
			service = true,
			body = { event = "season_end", url = "https://other.example.invalid/hook" },
		})
		t.eq(r.status, 403)
		t.eq(r.body.error.key, "not_declared")
	end,

	rejects_missing_signing_secret_in_offline_tests = function()
		local r = t.call("notify", {
			service = true,
			body = { event = "season_end", signed = true },
		})
		t.eq(r.status, 400)
		t.eq(r.body.error.key, "bad_value")
	end,
}
