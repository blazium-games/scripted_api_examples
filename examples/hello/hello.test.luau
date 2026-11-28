return {
	defaults_to_world = function()
		local r = t.call("hello", { method = "GET" })
		t.eq(r.status, 200)
		t.eq(r.body.ok, true)
		t.eq(r.body.data.hello, "world")
	end,

	uses_query_name = function()
		local r = t.call("hello", { method = "GET", query = { name = "Ada" } })
		t.eq(r.status, 200)
		t.eq(r.body.data.hello, "Ada")
	end,

	rejects_post = function()
		local r = t.call("hello", { method = "POST" })
		t.eq(r.status, 405)
	end,
}
