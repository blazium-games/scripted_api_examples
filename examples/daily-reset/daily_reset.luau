-- Runs every day at 00:00 UTC on the stable channel (unless schedule.channel is set).

return {
	auth = "service",
	methods = { "POST" },
	schedule = { cron = "0 0 * * *" },
	uses = { "boards" },
	data = { read = { "global" }, write = { "global" } },
	description = "Resets the daily leaderboard and advances the UTC season counter.",
	handler = function(req)
		if req.caller ~= "schedule" and req.caller ~= "service" and req.caller ~= "admin" and req.caller ~= "platform" then
			return { status = 403, body = { ok = false, error = { key = "forbidden", message = "service or schedule only" } } }
		end

		local now = std.time.now()
		local day_key = std.time.iso(std.time.start_of_day(now))

		board("daily_high"):reset()
		local season = data.global:incr("daily_season")
		data.global:set("daily_last_reset", day_key)

		log.info("daily leaderboard reset", { season = season, day = day_key })
		return {
			ok = true,
			data = {
				season = season,
				day = day_key,
			},
			server_time = now,
		}
	end,
}
