local M = {}

M.schema = {
    type = "object",
    fields = {
        score = { type = "integer", min = 0, max = 1000000000 },
        mode = { type = "string", enum = { "classic", "hard" }, optional = true },
    },
    extra = false,
}

function M.board_name(mode)
    return mode == "hard" and "high_hard" or "high"
end

return M
