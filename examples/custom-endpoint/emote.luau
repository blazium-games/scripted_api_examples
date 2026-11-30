-- A custom endpoint, written the way `chauffeur sapi logic add emote` scaffolds it. The file name is the route.
--
--   GET  /v1/{game_uid}/emote                 how many times this player has waved
--   POST /v1/{game_uid}/emote/wave            { "target": "ada" }   wave at someone
--   POST /v1/{game_uid}/emote/reset           a game server only: clear one player's count (X-Sapi-User names the player)
--
-- Do not name a custom file after a feature (daily, wheel, ...). A file with a feature's name runs only while the
-- game owner has that feature on. `chauffeur sapi logics` lists which files are features and which are custom.
local router = require("lib.router")
local guard = require("lib.guard")

local actions = {}

actions["GET:"] = function(req)
	local denied = guard.user(req)
	if denied then
		return denied
	end
	return router.ok({ waves = data.user:get("waves") or 0 })
end

actions["POST:wave"] = function(req)
	local denied = guard.user(req)
	if denied then
		return denied
	end
	local body, bad = router.body(req, {
		type = "object",
		fields = { target = { type = "string", min_len = 1, max_len = 32 } },
		extra = false,
	})
	if bad then
		return bad
	end
	local waves = data.user:incr("waves")
	return router.ok({ waves = waves, target = body.target })
end

actions["POST:reset"] = function(req)
	local denied = guard.server(req)
	if denied then
		return denied
	end
	if req.user == nil then
		return router.bad_request("name the player with X-Sapi-User")
	end
	data.user:set("waves", 0)
	return router.ok({ waves = 0 })
end

return {
	auth = "user",
	methods = { "GET", "POST" },
	data = { read = { "user" }, write = { "user" } },
	rate = { per_user = 30, window = 60 },
	description = "Custom endpoint with a read action, a validated player action and a server-only action.",
	handler = router.dispatch(actions),
}