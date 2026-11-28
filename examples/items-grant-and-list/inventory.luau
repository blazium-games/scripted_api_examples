-- GET  /v1/{game_uid}/inventory        list the signed-in player's platform items
-- POST /v1/{game_uid}/inventory        { "item": "starter_sword", "quantity": 1 }  (service caller with X-Sapi-User)

local grant_schema = {
	type = "object",
	fields = {
		item = { type = "string", min_len = 1, max_len = 64 },
		quantity = { type = "integer", min = 1, max = 1000, optional = true },
	},
	extra = false,
}

return {
	auth = "user",
	methods = { "GET", "POST" },
	uses = { "items" },
	rate = { per_user = 30, window = 60 },
	description = "Lists platform inventory items and lets game servers grant item copies.",
	handler = function(req)
		if req.user == nil then
			return { status = 401, body = { ok = false, error = { key = "unauthorized", message = "sign in required" } } }
		end

		if req.method == "GET" then
			local list = items.list()
			return {
				ok = true,
				data = {
					user = req.user.id,
					items = list,
					count = #list,
				},
				server_time = std.time.now(),
			}
		end

		if req.caller ~= "service" and req.caller ~= "admin" and req.caller ~= "platform" then
			return { status = 403, body = { ok = false, error = { key = "forbidden", message = "granting items requires a service caller" } } }
		end

		local ok, err = std.validate(req.body or {}, grant_schema)
		if not ok then
			return { status = 400, body = { ok = false, error = { key = "bad_request", message = err } } }
		end

		local qty = req.body.quantity or 1
		items.grant(req.body.item, qty)

		return {
			ok = true,
			data = {
				user = req.user.id,
				granted = { item = req.body.item, quantity = qty },
			},
			server_time = std.time.now(),
		}
	end,
}
