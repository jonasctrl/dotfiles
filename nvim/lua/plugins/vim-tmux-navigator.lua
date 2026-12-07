-- In Rex without tmux, a move past the last split focuses the next Rex pane.
local function navigate(direction, wincmd, command)
    return function()
        if vim.env.TMUX or not vim.env.REX_BLOCK then
            vim.cmd(command)
            return
        end
        local win = vim.api.nvim_get_current_win()
        vim.cmd.wincmd(wincmd)
        if vim.api.nvim_get_current_win() == win then
            vim.system({ "rex", "focus", direction })
        end
    end
end

return {
    "christoomey/vim-tmux-navigator",
    init = function()
        vim.g.tmux_navigator_no_mappings = 1
    end,
    cmd = {
        "TmuxNavigateLeft",
        "TmuxNavigateDown",
        "TmuxNavigateUp",
        "TmuxNavigateRight",
        "TmuxNavigatePrevious",
        "TmuxNavigatorProcessList",
    },
    keys = {
        { "<C-h>", navigate("left", "h", "TmuxNavigateLeft"), desc = "Navigate left" },
        { "<C-j>", navigate("down", "j", "TmuxNavigateDown"), desc = "Navigate down" },
        { "<C-k>", navigate("up", "k", "TmuxNavigateUp"), desc = "Navigate up" },
        { "<C-l>", navigate("right", "l", "TmuxNavigateRight"), desc = "Navigate right" },
    },
}
