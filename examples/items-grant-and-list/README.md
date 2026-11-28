# `items-grant-and-list` — Platform Items (`items.grant` & `items.list`)

Demonstrates reading and granting catalog items registered on the game (`uses = { "items" }`):

- `items.list()` reads the player's current item instances from the platform inventory.
- `items.grant(item, quantity?)` queues a grant (`1..1000` whole units per call) on commit. Because granting items moves inventory state, the `POST` handler requires a `service` / `platform` caller acting on `X-Sapi-User`.

> Note: `items` is a sensitive capability; the game owner must enable it in **Scripted API → Features**.
