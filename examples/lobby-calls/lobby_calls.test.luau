return {
	handles_offline_lobby_service_gracefully_in_unit_tests = function()
		local r1 = t.call("matchmaker/list", { service = true, method = "GET" })
		t.eq(r1.status, 503)
		t.eq(r1.body.error.key, "not_available")

		local r2 = t.call("matchmaker/rpc", {
			service = true,
			body = { lobby_id = "lob_1", name = "grant_match_reward", body = { coins = 25 } },
		})
		t.eq(r2.status, 503)
		t.eq(r2.body.error.key, "not_available")
	end,

	validates_input_and_blocks_players = function()
		local denied = t.call("matchmaker/list", { user = "ada", method = "GET" })
		t.eq(denied.status, 403)

		local bad = t.call("matchmaker/broadcast", { service = true, body = {} })
		t.eq(bad.status, 400)
	end,
}
