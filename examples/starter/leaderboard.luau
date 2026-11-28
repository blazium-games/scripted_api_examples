-- GET /v1/{game}/leaderboard?mode=hard
local scores = require("lib.scores")

return {
    auth = "anonymous",
    methods = { "GET" },
    uses = { "boards" },
    handler = function(req)
        local b = board(scores.board_name(req.query.mode))
        return { top = b:top(10), players = b:count() }
    end,
}
