return {
	pays_overridden_ladder_and_exposes_ladder_route = function()
		local uid = "u_" .. std.crypto.random_hex(6)
		t.clock.set(1764374400)

		local ladder = t.call("daily/ladder", { method = "GET", user = uid })
		t.eq(ladder.status, 200)
		t.eq(ladder.body.data.ladder[1].coins, 100)
		t.eq(ladder.body.data.ladder[7].coins, 1000)

		local c1 = t.call("daily/claim", { user = uid })
		t.eq(c1.status, 200)
		t.eq(c1.body.data.reward.coins, 100)

		t.clock.advance(86400)
		local c2 = t.call("daily/claim", { user = uid })
		t.eq(c2.status, 200)
		t.eq(c2.body.data.reward.coins, 150)

		local wallet = t.call("economy/state", { method = "GET", user = uid })
		t.eq(wallet.status, 200)
		t.eq(wallet.body.data.wallet.coins, 250)
	end,
}
