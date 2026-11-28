-- Internal-only logic: reachable only via api.call("grant_bonus", ...) from another script in this pack.
-- Public clients cannot call it because auth = "service" and req.method ~= "CALL" returns 403.

return {
	auth = "service",
	methods = { "POST" },
	data = { read = { "user" }, write = { "user" } },
	description = "Internal-only bonus payout helper unreachable from external HTTP clients.",
	handler = function(req)
		if req.method ~= "CALL" then
			return {
				status = 403,
				body = { ok = false, error = { key = "forbidden", message = "this logic is internal-only (use api.call)" } },
			}
		end
		if req.user == nil then
			return {
				status = 400,
				body = { ok = false, error = { key = "bad_request", message = "missing target user" } },
			}
		end

		local amount = type(req.body) == "table" and req.body.amount or 0
		if type(amount) ~= "number" or amount < 1 or amount > 1000 or amount ~= math.floor(amount) then
			return {
				status = 400,
				body = { ok = false, error = { key = "bad_request", message = "amount must be an integer 1..1000" } },
			}
		end

		local total = data.user:incr("bonus_coins", amount)
		return { ok = true, data = { bonus_coins = total } }
	end,
}
