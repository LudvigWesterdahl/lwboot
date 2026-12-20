--
-- Safe to run twice
--
vim.bo.commentstring = "// %s"

--
-- Guard
--
if vim.b.did_ftplugin_rust then
    return
end
vim.b.did_ftplugin_rust = true

local root_markers = { "Cargo.toml", "rust-project.json", ".git" }
local root_dir = vim.fs.root(0, root_markers)
if not root_dir then
    print("not in a rust project")
    return
end

print("rust root_dir = " .. root_dir)

vim.lsp.start({
    name = "rust-analyzer",
    cmd = { "rust-analyzer" },
    root_dir = root_dir,
    capabilities = vim.lsp.protocol.make_client_capabilities(),
})

-- NOTE: quickfix because it doesn't have "source.organizeImports"
local opts = { buffer = true, silent = true }
vim.keymap.set("n", "<leader>oi", function()
    local last = vim.api.nvim_buf_line_count(0)
    vim.lsp.buf.code_action({
        context = {
            only = { "quickfix" },
            diagnostics = {},
        },
        range = {
            ["start"] = { 1, 0 },
            ["end"] = { last, 0 },
        },
        filter = function(action)
            return action.title == "Remove all unused imports"
        end,
        apply = true,
    })
end, opts)
