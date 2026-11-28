-- GET /v1/{game_uid}/settings
-- Reads live configuration via config.get and checks write-only secret presence via secrets.get.

return {
	auth = "user",
	methods = { "GET" },
	uses = { "secrets" },
	description = "Returns public config values with defaults and checks secret configuration without exposing secrets.",
	handler = function(req)
		if req.user == nil then
			return { status = 401, body = { ok = false, error = { key = "unauthorized", message = "sign in required" } } }
		end

		local maintenance = config.get("maintenance", false)
		local motd = config.get("motd", "Welcome to the arena!")
		local drop_rate = config.get("drop_rate_multiplier", 1.0)

		-- Never return or log the secret plaintext; check presence or pass it to outbound signing/auth headers.
		local partner_key = secrets.get("partner_api_key")

		return {
			ok = true,
			data = {
				maintenance = maintenance == true,
				motd = motd,
				drop_rate_multiplier = drop_rate,
				partner_integration_configured = partner_key ~= nil and partner_key ~= "",
			},
			server_time = std.time.now(),
		}
	end,
}
