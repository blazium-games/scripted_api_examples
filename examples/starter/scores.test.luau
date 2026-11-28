return {
    first_score_is_best = function()
        local r = t.call("submit_score", { user = "ada", body = { score = 50 } })
        t.eq(r.status, 200)
        t.eq(r.body.best, 50)
        t.eq(r.body.plays, 1)
    end,

    lower_score_keeps_best = function()
        t.call("submit_score", { user = "bob", body = { score = 80 } })
        local r = t.call("submit_score", { user = "bob", body = { score = 10 } })
        t.eq(r.body.best, 80)
        t.eq(r.body.plays, 2)
    end,

    rejects_bad_input = function()
        local r = t.call("submit_score", { user = "eve", body = { score = -5 } })
        t.eq(r.status, 400)
    end,

    leaderboard_orders_scores = function()
        t.call("submit_score", { user = "p1", body = { score = 5 } })
        t.call("submit_score", { user = "p2", body = { score = 500 } })
        local r = t.call("leaderboard", { method = "GET" })
        t.eq(r.status, 200)
        t.eq(r.body.top[1].user, "p2")
    end,

    daily_reset_starts_a_season = function()
        local r = t.call("daily_reset", { service = true })
        t.eq(r.status, 200)
        t.ok(r.body.season >= 1, "season counter should advance")
    end,
}
