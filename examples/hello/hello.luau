-- GET /v1/{game_uid}/hello?name=Ada
-- Minimal anonymous Scripted API route.

return {
	auth = "anonymous",
	methods = { "GET" },
	description = "Returns a greeting without requiring player login.",
	handler = function(req)
		if req.method ~= "GET" then
			return { status = 405, body = { ok = false, error = { key = "method_not_allowed", message = "hello only accepts GET" } } }
		end
		local name = req.query.name
		if type(name) ~= "string" or name == "" then
			name = "world"
		end
		return {
			ok = true,
			data = {
				hello = name,
				channel = req.channel,
				plan = req.plan,
			},
			server_time = std.time.now(),
		}
	end,
}
