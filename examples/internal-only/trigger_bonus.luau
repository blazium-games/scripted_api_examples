-- POST /v1/{game_uid}/trigger_bonus
-- Public user route that internally delegates to the internal-only grant_bonus logic.

return {
	auth = "user",
	methods = { "POST" },
	data = { read = { "user" }, write = { "user" } },
	description = "User-facing route that invokes internal-only grant_bonus via api.call.",
	handler = function(req)
		if req.user == nil then
			return { status = 401, body = { ok = false, error = { key = "unauthorized", message = "sign in required" } } }
		end
		if data.user:get("welcome_bonus_claimed") then
			return { status = 409, body = { ok = false, error = { key = "already_claimed", message = "bonus already claimed" } } }
		end
		data.user:set("welcome_bonus_claimed", true)
		return api.call("grant_bonus", { amount = 25 })
	end,
}
