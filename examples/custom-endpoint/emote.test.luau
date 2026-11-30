local function who()
	return "u_" .. std.crypto.random_hex(6)
end

return {
	counts_waves_per_player = function()
		local ada = who()
		t.eq(t.call("emote", { method = "GET", user = ada }).body.data.waves, 0)
		local r = t.call("emote/wave", { user = ada, body = { target = "grace" } })
		t.eq(r.status, 200)
		t.eq(r.body.data.waves, 1)
		t.eq(r.body.data.target, "grace")
		t.eq(t.call("emote", { method = "GET", user = ada }).body.data.waves, 1)
		t.eq(t.call("emote", { method = "GET", user = who() }).body.data.waves, 0)
	end,

	rejects_a_bad_body = function()
		local r = t.call("emote/wave", { user = who(), body = { target = "" } })
		t.eq(r.status, 400)
		local extra = t.call("emote/wave", { user = who(), body = { target = "x", more = 1 } })
		t.eq(extra.status, 400)
	end,

	needs_a_signed_in_player = function()
		local r = t.call("emote", { method = "GET" })
		t.eq(r.status, 401)
	end,

	unknown_action_is_404 = function()
		local r = t.call("emote/dance", { user = who(), body = {} })
		t.eq(r.status, 404)
		t.eq(r.body.error.key, "unknown_action")
	end,

	reset_is_for_servers_only = function()
		local ada = who()
		t.call("emote/wave", { user = ada, body = { target = "grace" } })
		local denied = t.call("emote/reset", { user = ada, body = {} })
		t.eq(denied.status, 403)
		local ok = t.call("emote/reset", { service = true, user = ada, body = {} })
		t.eq(ok.status, 200)
		t.eq(t.call("emote", { method = "GET", user = ada }).body.data.waves, 0)
	end,
}