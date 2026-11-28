-- POST /v1/{game_uid}/achievements  { "damage": 450, "kills": 3, "boss_cleared": true }
-- Uses progress.unlock, progress.stat (add/max/min/set), and progress.event.

local schema = {
	type = "object",
	fields = {
		damage = { type = "integer", min = 0, max = 10000000 },
		kills = { type = "integer", min = 0, max = 1000 },
		clear_time_ms = { type = "integer", min = 1, max = 86400000, optional = true },
		boss_cleared = { type = "boolean", optional = true },
	},
	extra = false,
}

return {
	auth = "user",
	methods = { "POST" },
	uses = { "progress" },
	data = { read = { "user" }, write = { "user" } },
	rate = { per_user = 30, window = 60 },
	description = "Reports player match milestones through progress.unlock, progress.stat, and progress.event.",
	handler = function(req)
		if req.user == nil then
			return { status = 401, body = { ok = false, error = { key = "unauthorized", message = "sign in required" } } }
		end

		local ok, err = std.validate(req.body or {}, schema)
		if not ok then
			return { status = 400, body = { ok = false, error = { key = "bad_request", message = err } } }
		end

		local body = req.body
		local runs = data.user:incr("runs_completed")

		progress.stat("runs_completed", runs, { mode = "set" })
		progress.stat("total_kills", body.kills, { mode = "add" })
		progress.stat("best_damage", body.damage, { mode = "max" })
		if body.clear_time_ms ~= nil then
			progress.stat("fastest_clear_ms", body.clear_time_ms, { mode = "min" })
		end

		local unlocked = {}
		if runs == 1 then
			progress.unlock("first_run")
			table.insert(unlocked, "first_run")
		end
		if body.boss_cleared == true then
			progress.unlock("boss_slayer")
			table.insert(unlocked, "boss_slayer")
		end

		progress.event("run_finished", {
			kills = body.kills,
			damage = body.damage,
			boss_cleared = body.boss_cleared == true,
		})

		return {
			ok = true,
			data = {
				runs_completed = runs,
				unlocked = unlocked,
			},
			server_time = std.time.now(),
		}
	end,
}
