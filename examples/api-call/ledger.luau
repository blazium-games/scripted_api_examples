-- Internal + user wallet logic invoked via api.call("ledger/credit", ...) and GET /ledger/balance.

return {
	auth = "user",
	methods = { "GET" },
	data = { read = { "user" }, write = { "user" } },
	description = "User balance route with an internal CALL:credit action for other scripts.",
	handler = function(req)
		if req.user == nil then
			return { status = 401, body = { ok = false, error = { key = "unauthorized", message = "sign in required" } } }
		end

		if req.method == "CALL" and req.action == "credit" then
			local amount = type(req.body) == "table" and req.body.coins or 0
			if type(amount) ~= "number" or amount < 1 or amount ~= math.floor(amount) then
				return { status = 400, body = { ok = false, error = { key = "bad_request", message = "coins must be >= 1" } } }
			end
			local balance = data.user:incr("coins", amount)
			return { ok = true, data = { coins = balance } }
		end

		if req.method == "GET" and (req.action == "" or req.action == "balance") then
			local balance = data.user:get("coins") or 0
			return { ok = true, data = { coins = balance } }
		end

		return { status = 404, body = { ok = false, error = { key = "unknown_action", message = "unknown ledger action" } } }
	end,
}
