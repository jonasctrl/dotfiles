-- Lets Rex resume this Neovim after a server restart.
-- Rex only resumes `nvim -S <file>` when Neovim reports the session file, so the session is saved
-- and reported on a few events. The matching trust rule is in ~/.config/rex/init.lua.
local token = vim.env.OSC7577_TOKEN
vim.env.OSC7577_TOKEN = nil
if not token then
    return
end

local dir = vim.fn.stdpath("state") .. "/sessions"
vim.fn.mkdir(dir, "p")

vim.api.nvim_create_autocmd("SessionWritePost", {
    callback = function()
        local argv = { "nvim", "-S", vim.v.this_session }
        for i, arg in ipairs(argv) do
            argv[i] = vim.base64.encode(arg)
        end
        -- This process is Neovim's server. The terminal runs its parent, the TUI.
        local body = ("pid=%d:time=%d:argv=%s"):format(vim.uv.os_getppid(), os.time(), table.concat(argv, ","))
        local mac = vim.fn.sha256(body .. ":" .. token)
        io.stderr:write("\27]7577;", body, ":mac=", mac, "\27\\")
    end,
})

local function save()
    local name = vim.fn.getcwd():gsub("[/%s]", "%%")
    vim.cmd("silent! mksession! " .. vim.fn.fnameescape(dir .. "/" .. name .. ".vim"))
end

vim.api.nvim_create_autocmd({ "VimEnter", "BufWritePost", "DirChanged", "FocusLost", "VimLeavePre" }, {
    callback = save,
})
