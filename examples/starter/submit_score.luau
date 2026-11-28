-- POST /v1/{game}/submit_score  {"score": 1200, "mode": "classic"}
-- Needs a signed-in player (Authorization: Bearer <session token>).
local scores = require("lib.scores")

return {
    auth = "user",
    methods = { "POST" },
    uses = { "boards", "progress" },
    data = { read = { "user" }, write = { "user" } },
    rate = { per_user = 30, window = 60 },
    handler = function(req)
        local ok, err = std.validate(req.body, scores.schema)
        if not ok then
            return { status = 400, body = { error = err } }
        end
        local score = req.body.score
        local best = data.user:get("best") or 0
        if score > best then
            data.user:set("best", score)
        end
        local plays = data.user:incr("plays")
        board(scores.board_name(req.body.mode)):submit(score)
        if plays == 1 then
            progress.unlock("first_score")
        end
        progress.stat("total_score", score, { mode = "add" })
        return { best = math.max(best, score), plays = plays }
    end,
}
