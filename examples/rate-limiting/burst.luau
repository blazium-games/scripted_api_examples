-- POST /v1/{game_uid}/burst  { "action": "ping" }
-- Combines manifest-level rate limits with per-action std.ratelimit throttling.

local schema = {
	type = "object",
	fields = {
		action = { type = "string", enum = { "ping", "reroll" } },
	},
	extra = false,
}

return {
	auth = "user",
	methods = { "POST" },
	data = { read = { "user" }, write = { "user" } },
	-- Platform-enforced per-logic limit (returns 429 code 4307 rate_limited with Retry-After before handler runs).
	rate = { per_user = 20, window = 60 },
	description = "Demonstrates manifest rate limits and custom std.ratelimit buckets.",
	handler = function(req)
		if req.user == nil then
			return { status = 401, body = { ok = false, error = { key = "unauthorized", message = "sign in required" } } }
		end

		local ok, err = std.validate(req.body or {}, schema)
		if not ok then
			return { status = 400, body = { ok = false, error = { key = "bad_request", message = err } } }
		end

		-- Fine-grained per-action window: at most 3 rerolls every 60 seconds per player.
		if req.body.action == "reroll" then
			local allowed = std.ratelimit("reroll:" .. req.user.id, 3, 60)
			if not allowed then
				return {
					status = 429,
					body = {
						ok = false,
						error = {
							key = "rate_limited",
							message = "too many rerolls; wait a minute",
							retry_after_sec = 60,
						},
					},
				}
			end
		end

		local count = data.user:incr("burst:" .. req.body.action)
		return {
			ok = true,
			data = { action = req.body.action, count = count },
			server_time = std.time.now(),
		}
	end,
}
