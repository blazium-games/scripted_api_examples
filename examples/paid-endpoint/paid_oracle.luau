-- A paid Scripted API custom endpoint gated by HTTP 402 (MPP + x402 V2) and Payment Channels.
--
--   POST /v1/{game_uid}/paid_oracle   { "prompt": "weather in nexus" }   costs $0.05 (5 cents) per call
--
-- The Scripted API runtime verifies the MPP Authorization header, x402 PAYMENT-SIGNATURE header,
-- or X-Payment-Channel voucher headers BEFORE this Luau handler executes.
-- Use `mode = "channel"` instead of `"402"` to require a pre-funded Payment Channel voucher only.
local router = require("lib.router")

local actions = {}

actions["POST:"] = function(req)
	local body, bad = router.body(req, {
		type = "object",
		fields = {
			prompt = { type = "string", min_len = 1, max_len = 256 },
		},
		extra = false,
	})
	if bad then
		return bad
	end

	local calls = data.global:incr("paid_calls")
	local digest = std.crypto.sha256(body.prompt)

	return router.ok({
		call_number = calls,
		digest = digest,
		payment = {
			verified = req.headers["x-payment-verified"] == "true",
			protocol = req.headers["x-payment-protocol"] or "test",
			method = req.headers["x-payment-method"] or "test",
			tx_ref = req.headers["x-payment-ref"] or "",
			channel = req.headers["x-payment-channel"] or "",
		},
	})
end

return {
	auth = "anonymous",
	methods = { "POST" },
	data = { read = { "global" }, write = { "global" } },
	rate = { per_user = 60, per_ip = 120, window = 60 },
	payment = { price_cents = 5, mode = "402" },
	description = "Metered oracle endpoint charging 5 cents per call via MPP, x402 V2, or a Solana Payment Channel.",
	handler = router.dispatch(actions),
}
