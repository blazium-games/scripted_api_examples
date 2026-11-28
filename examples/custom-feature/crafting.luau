-- Custom feature written alongside the base pack using base/lib/* conventions.
--
--   GET  /v1/{game_uid}/crafting/recipes   lists recipes and player craft counts
--   POST /v1/{game_uid}/crafting/craft     { "recipe_id": "bomb_bundle" }
--   CALL crafting/merge                    { "from": "...", "to": "..." }

local router = require("lib.router")
local guard = require("lib.guard")
local state = require("lib.state")
local reward = require("lib.reward")

local KEY = "craft:state"

local DEFAULTS = {
	recipes = {
		bomb_bundle = {
			cost = { coins = 50 },
			output = { items = { bomb_pack = 1 } },
		},
		gem_pouch = {
			cost = { coins = 120 },
			output = { gems = 2 },
		},
	},
}

local function conf()
	return state.config("crafting_config", DEFAULTS)
end

local function load()
	return state.load(KEY, { v = 0, crafted = {} })
end

local actions = {}

actions["GET:recipes"] = function(req)
	local denied = guard.user(req)
	if denied then
		return denied
	end
	local c = conf()
	local s = load()
	return router.ok({ recipes = c.recipes, crafted = s.crafted }, s.v)
end

actions["POST:craft"] = function(req)
	local denied = guard.user(req)
	if denied then
		return denied
	end
	local body, bad = router.body(req, {
		type = "object",
		fields = { recipe_id = { type = "string", min_len = 1, max_len = 32 } },
		extra = false,
	})
	if bad then
		return bad
	end

	local c = conf()
	local recipe = c.recipes[body.recipe_id]
	if recipe == nil then
		return router.fail(404, "unknown_recipe", "no such crafting recipe")
	end

	local charge_err = reward.charge(recipe.cost)
	if charge_err then
		return charge_err
	end
	local grant_err, missing = reward.give(recipe.output)
	if grant_err then
		return grant_err
	end

	local s = load()
	s.crafted[body.recipe_id] = (s.crafted[body.recipe_id] or 0) + 1
	progress.stat("items_crafted", 1, { mode = "add" })
	progress.event("recipe_crafted", { recipe_id = body.recipe_id })
	local version = state.save(KEY, s)

	return router.ok({
		recipe_id = body.recipe_id,
		crafted_total = s.crafted[body.recipe_id],
		output = recipe.output,
		missing = missing,
	}, version)
end

actions["CALL:merge"] = function(req)
	local denied = guard.internal(req)
	if denied then
		return denied
	end
	local from, to, bad = guard.merge(req)
	if bad then
		return bad
	end
	local merged = state.merge_user(KEY, from, to, function(a, b)
		return state.combine(a, b, { crafted = "summap" })
	end)
	return router.ok({ merged = merged })
end

return {
	auth = "user",
	methods = { "GET", "POST" },
	uses = { "progress" },
	data = { read = { "user" }, write = { "user" } },
	rate = { per_user = 30, window = 60 },
	description = "Custom crafting feature built on lib/router, lib/state, lib/reward, and economy.",
	handler = router.dispatch(actions),
}
