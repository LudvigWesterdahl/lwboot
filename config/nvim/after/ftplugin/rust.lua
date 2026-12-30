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

local applied_cache = {}

-- An improvement could be to loop and check if there are any preferred actions for a given <leader>oi call.
-- If there are, run those with the applied_cache state and skip non-preferred.
function code_action_for_title(kind, title)
    local bufnr = vim.api.nvim_get_current_buf()
    local client = vim.lsp.get_clients({ bufnr = bufnr, name = "rust-analyzer" })[1]
    if not client then
        return false
    end

    local last = vim.api.nvim_buf_line_count(bufnr)
    local params = vim.lsp.util.make_given_range_params({ 1, 0 }, { last, 0 }, bufnr, client.offset_encoding)
    params.context = { diagnostics = {}, triggerKind = 1 }

    local res = client:request_sync("textDocument/codeAction", params, 5000, bufnr)
    -- print("res: " .. vim.inspect(res))
    if not res or res.err then
        print("failed: " .. vim.inspect(res))
        return false
    end

    local target_action = nil
    for _, action in ipairs(res.result or {}) do
        -- print("action: " .. vim.inspect(action))
        -- print("action_simple: [title=" .. title .. ", kind=" .. kind .. ", preferred= " .. tostring((action.isPreferred or false)) .. "]")
        if action.kind == kind and action.title == title then
            target_action = action
            break
        end
    end

    if not target_action then
        -- print("found no target action")
        return false
    end

    -- print("target_action: " .. vim.inspect(target_action))
    -- print("target_action simple: [title=" .. title .. ", kind=" .. kind .. ", preferred= " .. tostring((target_action.isPreferred or false)) .. "]")
    -- require another roundtrip to get the edit
    if not target_action.edit then
        local resolved = client:request_sync("codeAction/resolve", target_action, 5000, bufnr)
        if resolved and resolved.result then
            target_action = resolved.result
        end
    end

    if not target_action.edit then
        return false
    end

    -- Build a stable key from title + kind + ranges
    local key_parts = { title, kind }
    for uri, changes in pairs(target_action.edit.changes or {}) do
        for _, change in ipairs(changes) do
            local r = change.range
            table.insert(key_parts, string.format("%s:%d:%d-%d:%d", uri, r.start.line, r.start.character, r["end"].line, r["end"].character))
        end
    end
    local cache_key = table.concat(key_parts, "|")

    -- skip
    if applied_cache[cache_key] then
        -- print("apply skipped [title=" .. title .. ", kind=" .. kind .. "]")
        return false
    end

    -- apply
    print("apply [title=" .. title .. ", kind=" .. kind .. "]")
    vim.lsp.util.apply_workspace_edit(target_action.edit, client.offset_encoding)
    applied_cache[cache_key] = true
    return true
end

vim.keymap.set("n", "<leader>oi", function()
    applied_cache = {} -- reset for this run

    -- while code_action_for_title("quickfix", "Remove all unused imports") do
    --     vim.cmd.update()
    --     vim.wait(100)
    -- end

    while code_action_for_title("quickfix", "remove the unused import") do
        -- vim.cmd.update()
        vim.wait(100)
    end

    while code_action_for_title("quickfix", "remove the unused imports") do
        -- vim.cmd.update()
        vim.wait(100)
    end

    while code_action_for_title("quickfix", "remove the whole `use` item") do
        -- vim.cmd.update()
        vim.wait(100)
    end

    vim.cmd.update()
end, { buffer = true, silent = true })
