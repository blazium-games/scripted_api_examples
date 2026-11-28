-- POST /v1/{game_uid}/match_end  { "won": true }
-- Demonstrates calling another logic in the same pack via api.call(...).

return {
	auth = "user",
	methods = { "POST" },
	data = { read = { "user" }, write = { "user" } },
	description = "Settles a match and credits rewards through api.call(\"ledger/credit\").",
	handler = function(req)
		if req.user == nil then
			return { status = 401, body = { ok = false, error = { key = "unauthorized", message = "sign in required" } } }
		end

		local won = type(req.body) == "table" and req.body.won == true
		local reward = won and 50 or 10

		local credit = api.call("ledger/credit", { coins = reward })
		if type(credit) == "table" and credit.status ~= nil and credit.status >= 400 then
			return credit
		end

		local balance = api.call("ledger/balance", nil, { method = "GET" })
		local matches = data.user:incr("matches")

		return {
			ok = true,
			data = {
				won = won,
				awarded = reward,
				coins = balance.data.coins,
				matches = matches,
			},
			server_time = std.time.now(),
		}
	end,
}
