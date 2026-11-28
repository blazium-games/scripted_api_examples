-- POST /v1/{game_uid}/claim  { "reward_id": "welcome_pack" }
-- Combines platform Idempotency-Key retries with data.user:cas one-time grant protection.

local REWARDS = {
	welcome_pack = { coins = 100 },
	tutorial_clear = { coins = 250 },
}

local schema = {
	type = "object",
	fields = {
		reward_id = { type = "string", min_len = 1, max_len = 32 },
	},
	extra = false,
}

return {
	auth = "user",
	methods = { "POST" },
	uses = { "progress" },
	data = { read = { "user" }, write = { "user" } },
	rate = { per_user = 20, window = 60 },
	description = "Claims a named one-time reward using CAS and supports Idempotency-Key retries.",
	handler = function(req)
		if req.user == nil then
			return { status = 401, body = { ok = false, error = { key = "unauthorized", message = "sign in required" } } }
		end

		local ok, err = std.validate(req.body or {}, schema)
		if not ok then
			return { status = 400, body = { ok = false, error = { key = "bad_request", message = err } } }
		end

		local reward_id = req.body.reward_id
		local grant = REWARDS[reward_id]
		if grant == nil then
			return { status = 404, body = { ok = false, error = { key = "unknown_reward", message = "no such reward" } } }
		end

		local state, ver = data.user:get_versioned("claims")
		local claims = type(state) == "table" and state or { claimed = {}, coins = 0 }
		claims.claimed = type(claims.claimed) == "table" and claims.claimed or {}

		if claims.claimed[reward_id] ~= nil then
			return {
				status = 409,
				body = { ok = false, error = { key = "already_claimed", message = "reward already claimed" } },
			}
		end

		claims.claimed[reward_id] = std.time.now()
		claims.coins = (claims.coins or 0) + grant.coins

		local committed = data.user:cas("claims", ver, claims)
		if not committed then
			return { status = 409, body = { ok = false, error = { key = "conflict", message = "concurrent claim conflict; retry" } } }
		end

		progress.unlock("claimed_" .. reward_id)

		return {
			ok = true,
			data = {
				reward_id = reward_id,
				granted = grant,
				total_coins = claims.coins,
			},
			server_time = std.time.now(),
		}
	end,
}
