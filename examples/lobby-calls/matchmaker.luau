-- Demonstrates all lobby.* bridge methods from Scripted API (uses = { "lobby" }).
--   GET  /v1/{game_uid}/matchmaker/list
--   GET  /v1/{game_uid}/matchmaker/inspect?id=<lobby_id>
--   POST /v1/{game_uid}/matchmaker/broadcast   { "lobby_id": "...", "event": "round_start", "data": {...} }
--   POST /v1/{game_uid}/matchmaker/send_user   { "user_id": "...", "event": "invite", "data": {...} }
--   POST /v1/{game_uid}/matchmaker/set_data    { "lobby_id": "...", "key": "mode", "value": "ranked" }
--   POST /v1/{game_uid}/matchmaker/kick        { "lobby_id": "...", "user_id": "...", "ban_seconds": 60 }
--   POST /v1/{game_uid}/matchmaker/rpc         { "lobby_id": "...", "name": "grant_match_reward", "body": {...} }

local function call_lobby(fn, ...)
	local ok, res = pcall(fn, ...)
	if not ok then
		local code = type(res) == "table" and res.code or "lobby_error"
		local msg = type(res) == "table" and res.message or tostring(res)
		local status = code == "not_available" and 503 or 502
		return nil, { status = status, body = { ok = false, error = { key = code, message = msg } } }
	end
	return res, nil
end

return {
	auth = "service",
	methods = { "GET", "POST" },
	uses = { "lobby" },
	description = "Interacts with live games_slobby rooms and registered lobby RPC handlers.",
	handler = function(req)
		if req.caller ~= "service" and req.caller ~= "admin" and req.caller ~= "platform" then
			return { status = 403, body = { ok = false, error = { key = "forbidden", message = "matchmaker is for game servers" } } }
		end
		local body = type(req.body) == "table" and req.body or {}

		if req.method == "GET" and req.action == "list" then
			local lobbies, err = call_lobby(lobby.list)
			if err then
				return err
			end
			return { ok = true, data = { lobbies = lobbies } }
		end

		if req.method == "GET" and req.action == "inspect" then
			local id = req.query.id or ""
			if id == "" then
				return { status = 400, body = { ok = false, error = { key = "bad_request", message = "missing query id" } } }
			end
			local info, err = call_lobby(lobby.get, id)
			if err then
				return err
			end
			return { ok = true, data = { lobby = info } }
		end

		if req.method == "POST" and req.action == "broadcast" then
			if type(body.lobby_id) ~= "string" or type(body.event) ~= "string" then
				return { status = 400, body = { ok = false, error = { key = "bad_request", message = "lobby_id and event required" } } }
			end
			local res, err = call_lobby(lobby.broadcast, body.lobby_id, body.event, body.data)
			if err then
				return err
			end
			return { ok = true, data = res }
		end

		if req.method == "POST" and req.action == "send_user" then
			if type(body.user_id) ~= "string" or type(body.event) ~= "string" then
				return { status = 400, body = { ok = false, error = { key = "bad_request", message = "user_id and event required" } } }
			end
			local res, err = call_lobby(lobby.send_user, body.user_id, body.event, body.data)
			if err then
				return err
			end
			return { ok = true, data = res }
		end

		if req.method == "POST" and req.action == "set_data" then
			if type(body.lobby_id) ~= "string" or type(body.key) ~= "string" then
				return { status = 400, body = { ok = false, error = { key = "bad_request", message = "lobby_id and key required" } } }
			end
			local ok, err = call_lobby(lobby.set_data, body.lobby_id, body.key, body.value)
			if err then
				return err
			end
			return { ok = true, data = { updated = ok } }
		end

		if req.method == "POST" and req.action == "kick" then
			if type(body.lobby_id) ~= "string" or type(body.user_id) ~= "string" then
				return { status = 400, body = { ok = false, error = { key = "bad_request", message = "lobby_id and user_id required" } } }
			end
			local opts = type(body.ban_seconds) == "number" and { ban_seconds = body.ban_seconds } or nil
			local ok, err = call_lobby(lobby.kick, body.lobby_id, body.user_id, opts)
			if err then
				return err
			end
			return { ok = true, data = { kicked = ok } }
		end

		if req.method == "POST" and req.action == "rpc" then
			if type(body.lobby_id) ~= "string" or type(body.name) ~= "string" then
				return { status = 400, body = { ok = false, error = { key = "bad_request", message = "lobby_id and name required" } } }
			end
			local res, err = call_lobby(lobby.call, body.lobby_id, body.name, body.body)
			if err then
				return err
			end
			return { ok = true, data = { result = res } }
		end

		return { status = 404, body = { ok = false, error = { key = "unknown_action", message = "unknown matchmaker action" } } }
	end,
}
