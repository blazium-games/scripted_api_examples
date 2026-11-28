-- POST /v1/{game_uid}/weather  { "city": "port-blazium", "target_url"?: "..." }
-- Demonstrates outbound HTTPS requests with http.allow and error handling.

return {
	auth = "user",
	methods = { "POST" },
	uses = { "http" },
	http = { allow = { "api.example.invalid" } },
	rate = { per_user = 10, window = 60 },
	description = "Calls an allowlisted HTTPS endpoint via api.http and handles transport errors.",
	handler = function(req)
		if req.user == nil then
			return { status = 401, body = { ok = false, error = { key = "unauthorized", message = "sign in required" } } }
		end

		local body = type(req.body) == "table" and req.body or {}
		local target = type(body.target_url) == "string" and body.target_url or "https://api.example.invalid/v1/forecast"

		-- api.http raises on non-HTTPS URLs (bad_value) or hosts missing from http.allow (not_declared).
		local called, res = pcall(api.http, {
			url = target,
			method = "POST",
			headers = { ["Accept"] = "application/json" },
			body = { city = body.city or "default", player = req.user.id },
			timeout_ms = 2000,
		})
		if not called then
			local err_code = type(res) == "table" and res.code or "http_rejected"
			local err_msg = type(res) == "table" and res.message or tostring(res)
			local status = err_code == "not_declared" and 403 or 400
			return {
				status = status,
				body = { ok = false, error = { key = err_code, message = err_msg } },
			}
		end

		if not res.ok then
			return {
				status = 502,
				body = {
					ok = false,
					error = {
						key = "upstream_failed",
						message = res.error or ("upstream HTTP " .. tostring(res.status)),
						upstream_status = res.status,
					},
				},
			}
		end

		return {
			ok = true,
			data = {
				status = res.status,
				payload = res.json or res.body,
			},
			server_time = std.time.now(),
		}
	end,
}
