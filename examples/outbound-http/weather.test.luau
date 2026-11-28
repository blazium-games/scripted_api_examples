return {
	allowlisted_invalid_host_handles_dns_failure_gracefully = function()
		local r = t.call("weather", { user = "ada", body = { city = "harbor" } })
		t.eq(r.status, 502)
		t.eq(r.body.ok, false)
		t.eq(r.body.error.key, "upstream_failed")
	end,

	rejects_unallowlisted_host_with_not_declared = function()
		local r = t.call("weather", { user = "ada", body = { target_url = "https://other.example.invalid/test" } })
		t.eq(r.status, 403)
		t.eq(r.body.error.key, "not_declared")
	end,

	rejects_plain_http = function()
		local r = t.call("weather", { user = "ada", body = { target_url = "http://api.example.invalid/test" } })
		t.eq(r.status, 400)
		t.eq(r.body.error.key, "bad_value")
	end,
}
