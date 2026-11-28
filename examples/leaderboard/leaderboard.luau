-- GET /v1/{game_uid}/leaderboard?board=high&limit=10&offset=0&user=ada&around=2
-- Reads top N, total entry count, optional player rank/score, and neighborhood slice.

local ALLOWED_BOARDS = {
	high = true,
	speedrun = true,
}

return {
	auth = "anonymous",
	methods = { "GET" },
	uses = { "boards" },
	description = "Reads leaderboard rankings (top, rank, around, and count).",
	handler = function(req)
		local name = req.query.board or "high"
		if not ALLOWED_BOARDS[name] then
			return { status = 404, body = { ok = false, error = { key = "unknown_board", message = "no such board" } } }
		end

		local ascending = name == "speedrun"
		local limit = math.max(1, math.min(100, math.floor(tonumber(req.query.limit) or 10)))
		local offset = math.max(0, math.floor(tonumber(req.query.offset) or 0))
		local b = board(name)

		local out: { [string]: any } = {
			board = name,
			ascending = ascending,
			count = b:count(),
			top = b:top(limit, { offset = offset, ascending = ascending }),
		}

		local target_user = req.query.user
		if type(target_user) == "string" and target_user ~= "" then
			local r, s = b:rank(target_user, { ascending = ascending })
			out.player = { user = target_user, rank = r, score = s }
			local around_n = tonumber(req.query.around)
			if around_n ~= nil and around_n > 0 then
				out.around = b:around(target_user, math.min(20, math.floor(around_n)))
			end
		end

		return {
			ok = true,
			data = out,
			server_time = std.time.now(),
		}
	end,
}
