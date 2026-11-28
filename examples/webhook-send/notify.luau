-- POST /v1/{game_uid}/notify  { "event": "season_end", "signed"?: false, "url"?: "https://hooks.example.invalid/sapi" }
-- Queues an HTTPS webhook delivered after the handler commits.

local schema = {
	type = "object",
	fields = {
		event = { type = "string", min_len = 1, max_len = 64 },
		payload = { type = "table", optional = true },
		signed = { type = "boolean", optional = true },
		url = { type = "string", optional = true },
	},
	extra = false,
}

return {
	auth = "service",
	methods = { "POST" },
	uses = { "webhook", "secrets" },
	http = { allow = { "hooks.example.invalid" } },
	description = "Queues an outbound webhook via webhook.send with optional HMAC signing secret.",
	handler = function(req)
		local ok, err = std.validate(req.body or {}, schema)
		if not ok then
			return { status = 400, body = { ok = false, error = { key = "bad_request", message = err } } }
		end

		local target = req.body.url or "https://hooks.example.invalid/events"
		local opts: { [string]: any } = {
			headers = { ["X-Game-Event"] = req.body.event },
		}
		if req.body.signed == true then
			-- On a live game, set secret "webhook_signing_key" first via chauffeur sapi secrets set.
			opts.secret = "webhook_signing_key"
		end

		local body = {
			event = req.body.event,
			game = api.game,
			channel = api.channel,
			sent_at = std.time.iso(std.time.now()),
			payload = req.body.payload or {},
		}

		local queued, qerr = pcall(webhook.send, target, body, opts)
		if not queued then
			local code = type(qerr) == "table" and qerr.code or "webhook_error"
			local msg = type(qerr) == "table" and qerr.message or tostring(qerr)
			local status = code == "not_declared" and 403 or 400
			return { status = status, body = { ok = false, error = { key = code, message = msg } } }
		end

		return {
			ok = true,
			data = { queued = true, url = target, signed = req.body.signed == true },
			server_time = std.time.now(),
		}
	end,
}
