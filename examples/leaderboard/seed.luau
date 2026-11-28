-- POST /v1/{game_uid}/seed  (service helper used by servers and tests to seed a board)

return {
	auth = "service",
	methods = { "POST" },
	uses = { "boards" },
	description = "Server-only helper to submit a score for a named user.",
	handler = function(req)
		local ok, err = std.validate(req.body or {}, {
			type = "object",
			fields = {
				board = { type = "string", enum = { "high", "speedrun" }, optional = true },
				user = { type = "string", min_len = 1, max_len = 64 },
				score = { type = "integer", min = 0 },
			},
			extra = false,
		})
		if not ok then
			return { status = 400, body = { ok = false, error = { key = "bad_request", message = err } } }
		end
		local bname = req.body.board or "high"
		board(bname):submit(req.body.score, { user = req.body.user })
		return { ok = true, data = { board = bname, user = req.body.user, score = req.body.score } }
	end,
}
