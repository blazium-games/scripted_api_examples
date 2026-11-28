return {
	crafts_recipe_and_updates_economy_atomically = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local seeded = t.call("economy/grant", {
			service = true,
			method = "CALL",
			user = uid,
			body = { currency = "coins", amount = 200 },
		})
		t.eq(seeded.status, 200)

		local crafted = t.call("crafting/craft", {
			user = uid,
			body = { recipe_id = "bomb_bundle" },
		})
		t.eq(crafted.status, 200)
		t.eq(crafted.body.data.crafted_total, 1)

		local state = t.call("economy/state", { method = "GET", user = uid })
		t.eq(state.body.data.wallet.coins, 150)
		t.eq(state.body.data.boosters.bomb_pack, 3)
	end,

	rejects_when_insufficient_funds = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		local r = t.call("crafting/craft", {
			user = uid,
			body = { recipe_id = "gem_pouch" },
		})
		t.eq(r.status, 402)
		t.eq(r.body.error.key, "insufficient_funds")
	end,

	merges_craft_history = function()
		local guest = "g_" .. std.crypto.random_hex(6)
		local acct = "a_" .. std.crypto.random_hex(6)
		t.call("economy/grant", { service = true, method = "CALL", user = guest, body = { currency = "coins", amount = 200 } })
		t.call("crafting/craft", { user = guest, body = { recipe_id = "gem_pouch" } })

		local merged = t.call("crafting/merge", {
			service = true,
			method = "CALL",
			body = { from = guest, to = acct },
		})
		t.eq(merged.status, 200)
		t.eq(merged.body.data.merged, true)

		local list = t.call("crafting/recipes", { method = "GET", user = acct })
		t.eq(list.body.data.crafted.gem_pouch, 1)
	end,
}
