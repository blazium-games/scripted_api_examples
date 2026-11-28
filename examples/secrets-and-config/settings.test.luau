return {
	returns_config_defaults_and_never_leaks_secret = function()
		local r = t.call("settings", { method = "GET", user = "ada" })
		t.eq(r.status, 200)
		t.eq(r.body.ok, true)
		t.eq(r.body.data.maintenance, false)
		t.eq(r.body.data.motd, "Welcome to the arena!")
		t.eq(r.body.data.drop_rate_multiplier, 1.0)
		-- Offline unit tests have no configured secrets; secrets.get returns nil cleanly.
		t.eq(r.body.data.partner_integration_configured, false)
	end,

	requires_user = function()
		local r = t.call("settings", { method = "GET" })
		t.eq(r.status, 401)
	end,
}
