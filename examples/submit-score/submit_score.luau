-- POST /v1/{game_uid}/submit_score  { "score": 1200, "mode": "classic" }
-- Requires a signed-in player (Authorization: Bearer <token>).

local schema = {
	type = "object",
	fields = {
		score = { type = "integer", min = 0, max = 1000000000 },
		mode = { type = "string", enum = { "classic", "hard" }, optional = true },
	},
	extra = false,
}

local function board_name(mode)
	return mode == "hard" and "scores_hard" or "scores_classic"
end

return {
	auth = "user",
	methods = { "POST" },
	uses = { "boards", "progress" },
	data = { read = { "user" }, write = { "user" } },
	rate = { per_user = 30, window = 60 },
	description = "Validates and records a player's score on the mode board.",
	handler = function(req)
		if req.user == nil then
			return { status = 401, body = { ok = false, error = { key = "unauthorized", message = "sign in required" } } }
		end

		local ok, err = std.validate(req.body or {}, schema)
		if not ok then
			return { status = 400, body = { ok = false, error = { key = "bad_request", message = err } } }
		end

		local body = req.body
		local mode = body.mode or "classic"
		local key = "best:" .. mode
		local prev = data.user:get(key) or 0
		local best = math.max(prev, body.score)
		if body.score > prev then
			data.user:set(key, body.score)
		end

		local plays = data.user:incr("plays")
		board(board_name(mode)):submit(body.score)

		if plays == 1 then
			progress.unlock("first_score")
		end
		progress.stat("total_score", body.score, { mode = "add" })
		progress.stat("best_" .. mode, body.score, { mode = "max" })

		return {
			ok = true,
			data = {
				mode = mode,
				score = body.score,
				best = best,
				new_record = body.score > prev,
				plays = plays,
			},
			server_time = std.time.now(),
		}
	end,
}
