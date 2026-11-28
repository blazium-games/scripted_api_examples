-- Runs every day at 00:00 UTC. Schedules run on the stable channel unless schedule.channel says otherwise.
return {
    auth = "service",
    schedule = { cron = "0 0 * * *" },
    uses = { "boards" },
    data = { read = { "global" }, write = { "global" } },
    handler = function(req)
        board("high"):reset()
        local season = data.global:incr("season")
        log.info("new season", { season = season, at = std.time.iso(std.time.now()) })
        return { season = season }
    end,
}
