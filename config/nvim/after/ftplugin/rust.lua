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

local opts = { buffer = true, silent = true }
vim.keymap.set("n", "<leader>oi", function()
    vim.lsp.buf.code_action({
        context = {
            only = { "source.organizeImports" },
            diagnostics = {},
        },
        apply = true,
    })
end, opts)
