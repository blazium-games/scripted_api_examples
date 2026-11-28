# `lobby-calls` — Scripted API ↔ Scripted Lobby (`lobby.*`)

Demonstrates every method on the Scripted API `lobby` bridge (`uses = { "lobby" }`):

- `lobby.list()`, `lobby.get(lobby_id)`
- `lobby.broadcast(lobby_id, event, data?)` — clients receive event `"sapi." .. event`
- `lobby.send_user(user_id, event, data?)` — sends `"sapi." .. event` directly to a connected user
- `lobby.set_data(lobby_id, key, value?)` — sets or removes public lobby metadata (32 keys max, 2 KiB each)
- `lobby.kick(lobby_id, user_id, { ban_seconds? })`
- `lobby.call(lobby_id, name, body?)` — invokes an RPC handler inside the active `games_slobby` room

## Corresponding Lobby Pack (`games_slobby` repository)

`lobby.*` calls talk to the game's **Scripted Lobby** pack in your lobby project:

1. **Manifest (`blazium.json`)**: enable the RPC / SAPI capabilities required by your lobby pack.
2. **Answering `lobby.call(...)` inside the lobby script**:

   ```lua
   lobby.rpc.register("grant_match_reward", function(ctx, body)
       -- Runs inside the live lobby room (50 ms RPC budget)
       return { acknowledged = true, lobby = ctx.lobby_id }
   end)
   ```

3. **Calling Scripted API from the lobby script**:
   - `sapi.call("economy/grant", { action = "grant", user = player_id, body = { currency = "coins", amount = 50 } }, callback)` executes a `games_sapi` logic as `platform` for a lobby member.
   - `sapi.read("user", "econ:state", player_id, callback)` reads a `games_sapi` data key directly (`{ found, value, version }`).

> **Note on `SapiServer --test`**: offline unit tests do not connect to a live `games_slobby` server, so `lobby.*` calls raise `{ ok = false, code = "not_available" }`. Wrap `lobby.*` in `pcall` as shown in [`matchmaker.luau`](./matchmaker.luau).
