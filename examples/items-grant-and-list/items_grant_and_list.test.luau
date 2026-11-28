return {
	lists_player_items = function()
		local r = t.call("inventory", { method = "GET", user = "ada" })
		t.eq(r.status, 200)
		t.eq(r.body.ok, true)
		t.eq(r.body.data.count, 0)
	end,

	grants_item_for_service_caller_and_blocks_player_grant = function()
		local denied = t.call("inventory", { method = "POST", user = "ada", body = { item = "starter_sword", quantity = 1 } })
		t.eq(denied.status, 403)

		local ok = t.call("inventory", { service = true, user = "ada", body = { item = "starter_sword", quantity = 2 } })
		t.eq(ok.status, 200)
		t.eq(ok.body.data.granted.item, "starter_sword")
		t.eq(ok.body.data.granted.quantity, 2)
	end,
}
