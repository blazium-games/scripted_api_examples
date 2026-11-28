-- GET /v1/{game}/hello?name=Ada
return {
    auth = "anonymous",
    methods = { "GET" },
    description = "Says hello. No sign-in needed.",
    handler = function(req)
        return { hello = req.query.name or "world", channel = req.channel }
    end,
}
