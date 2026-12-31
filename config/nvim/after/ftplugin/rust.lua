--
-- Safe to run twice
-- Reload quickly
-- :unlet b:did_ftplugin_rust | luafile ~/.config/nvim/after/ftplugin/rust.lua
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

-- ================================================================================
-- Utilities
-- ================================================================================

local function string_join(a, b, sep)
    local is_a = a ~= nil and a ~= ""
    local is_b = b ~= nil and b ~= ""
    if not is_a and not is_b then
        return ""
    end

    local a_str = tostring(a)
    local b_str = tostring(b)

    if not is_a then
        return b_str
    end

    if not is_b then
        return a_str
    end

    return a_str .. sep .. b_str
end

local function string_not_found(a)
    if a ~= nil and a ~= "" then
        return a
    end

    return "?"
end

local function is_equal_action_key_to_val_and_resolve(map1, map2)
    if not map1 and not map2 then
        return true
    end

    if not map1 or not map2 then
        return false
    end

    for k, v in pairs(map2) do
        if not map1[k] then
            return false
        end

        if map1[k].val ~= v.val then
            return false
        end
        if map1[k].resolve ~= v.resolve then
            return false
        end
    end
    for k, v in pairs(map1) do
        if not map2[k] then
            return false
        end

        if map2[k].val ~= v.val then
            return false
        end
        if map2[k].resolve ~= v.resolve then
            return false
        end
    end
    return true
end

-- ================================================================================
-- The general idea is to fetch the available code actions. Then apply
-- the intended one. After that is applied, we keep querying for code actions
-- until it changes. That becomes the signal that the LSP has finished analyzing.
--
-- The function should be called until it returns false (i.e. while true). You can put a small wait
-- in between the function call to prevent unnecessary LSP calls.
-- ================================================================================
local function maybe_apply_code_action(target_kind, target_title, prev_call_cache)
    local bufnr = vim.api.nvim_get_current_buf()
    local client = vim.lsp.get_clients({ bufnr = bufnr, name = "rust-analyzer" })[1]
    if not client then
        return false
    end

    local last = vim.api.nvim_buf_line_count(bufnr)
    local params = vim.lsp.util.make_given_range_params({ 1, 0 }, { last, 0 }, bufnr, client.offset_encoding)
    params.context = { diagnostics = {}, triggerKind = 1 }

    local code_actions = client:request_sync("textDocument/codeAction", params, 5000, bufnr)
    -- print("res: " .. vim.inspect(res))
    if not code_actions or code_actions.err then
        print("failed: " .. vim.inspect(code_actions))
        return false
    end

    -- ================================================================================
    -- Builds up the available code action tables.
    -- ================================================================================
    local action_key_to_val_and_resolve = {}
    local action_key_to_action = {}

    for _, action in ipairs(code_actions.result or {}) do
        local kind = tostring(action.kind or "?")
        local title = tostring(action.title or "?")
        local from_line = ""
        local from_char = ""
        local to_line = ""
        local to_char = ""
        local file = ""

        local resolve = false

        if action.data then
            if action.data.codeActionParams then
                if action.data.codeActionParams.range then
                    if action.data.codeActionParams.range["start"] then
                        if action.data.codeActionParams.range["start"].line then
                            from_line = tostring(action.data.codeActionParams.range["start"].line)
                        end
                        if action.data.codeActionParams.range["start"].character then
                            from_char = tostring(action.data.codeActionParams.range["start"].character)
                        end
                    end
                    if action.data.codeActionParams.range["end"] then
                        if action.data.codeActionParams.range["end"].line then
                            to_line = tostring(action.data.codeActionParams.range["end"].line)
                        end
                        if action.data.codeActionParams.range["end"].character then
                            to_char = tostring(action.data.codeActionParams.range["end"].character)
                        end
                    end
                end
                if action.data.codeActionParams.textDocument then
                    if action.data.codeActionParams.textDocument.uri then
                        file = tostring(action.data.codeActionParams.textDocument.uri)
                    end
                end
            end

            resolve = true
        end

        if action.edit then
            for edit_file, edit_infos in pairs(action.edit.changes or {}) do
                file = string_join(file, edit_file, "_")

                for _, edit_info in ipairs(edit_infos or {}) do
                    if edit_info.range then
                        if edit_info.range["start"] then
                            if edit_info.range["start"].line then
                                from_line = string_join(from_line, edit_info.range["start"].line, "_")
                            end
                            if edit_info.range["start"].character then
                                from_char = string_join(from_char, edit_info.range["start"].character, "_")
                            end
                        end
                        if edit_info.range["end"] then
                            if edit_info.range["end"].line then
                                to_line = string_join(to_line, edit_info.range["end"].line, "_")
                            end
                            if edit_info.range["end"].character then
                                to_char = string_join(to_char, edit_info.range["end"].character, "_")
                            end
                        end
                    end
                end
            end
        end

        from_line = string_not_found(from_line)
        from_char = string_not_found(from_char)
        to_line = string_not_found(to_line)
        to_char = string_not_found(to_char)
        file = string_not_found(file)

        local action_key = string_join(kind, title, "_")

        local action_val = string.format(
            "%s | %s | %s | %s,%s | %s,%s | %s | %s",
            kind,
            title,
            tostring(action.isPreferred or false),
            from_line,
            from_char,
            to_line,
            to_char,
            file,
            tostring(resolve)
        )
        -- print("KEY = " .. action_key)
        -- print("VAL = " .. action_val)

        action_key_to_val_and_resolve[action_key] = {
            ["val"] = action_val,
            ["resolve"] = resolve,
        }
        action_key_to_action[action_key] = action
    end
    -- print(string.rep("-", 10))
    -- print(vim.inspect(action_key_to_val_and_resolve))
    -- print(string.rep("-", 10))
    -- print(vim.inspect(action_key_to_action))

    -- ================================================================================
    -- Compares the previous call cache for the analyzis done signal by
    -- waiting until returned actions have stabilized.
    -- ================================================================================

    local cached_action_key_to_val_and_resolve = prev_call_cache.prev
    if cached_action_key_to_val_and_resolve then
        print("cache exists for = " .. target_kind .. ", " .. target_title)
        local cache_equal = is_equal_action_key_to_val_and_resolve(cached_action_key_to_val_and_resolve, action_key_to_val_and_resolve)
        if cache_equal then
            -- print("cache is EQUAL")
            return true
        end

        -- print("cache DIFFER")
        return false
    end

    -- ================================================================================
    -- Finds the target action and applies it.
    -- ================================================================================

    local target_action_key = string_join(target_kind, target_title, "_")
    local target_action = action_key_to_action[target_action_key]
    if not target_action then
        -- print("missing target_action = " .. target_action_key)
        return false
    end
    local target_action_resolve = action_key_to_val_and_resolve[target_action_key]["resolve"]
    -- print("found target_action = " .. target_action_key)

    local resolved_target_action = target_action
    if target_action_resolve then
        local resolve_result = client:request_sync("codeAction/resolve", target_action, 5000, bufnr)
        if resolve_result and resolve_result.result then
            resolved_target_action = resolve_result.result
            -- print("resolved target_action = " .. target_action_key)
        end
    end

    if not resolved_target_action.edit then
        print("found nothing to apply for target_action = " .. target_action_key)
        return false
    end

    -- print("applying to workspace = " .. target_action_key)
    vim.lsp.util.apply_workspace_edit(resolved_target_action.edit, client.offset_encoding)

    -- ================================================================================
    -- Populate the cache and notify to keep calling.
    -- ================================================================================

    prev_call_cache.prev = action_key_to_val_and_resolve
    return true
end

-- To make this work properly we need a line modification check and possibly listening to vim
-- buffer changes, then make a decision if a given edit collides and if so poll until
-- the action changed.
-- local function loop_maybe_apply_code_action(target_kind, target_title, prev_call_cache)
--
--     if not maybe_apply_code_action(target_kind, target_title, prev_call_cache) then
--         return
--     end
--
--     vim.cmd.update()
--
--     vim.wait(1000)
--
--     local wait_ms = 100
--     local max_wait_ms = 1000
--     while maybe_apply_code_action(target_kind, target_title, prev_call_cache) do
--         vim.wait(wait_ms)
--         max_wait_ms = max_wait_ms - wait_ms
--
--         if max_wait_ms <= 0 then
--             print("loop_maybe_apply_code_action: time out")
--             return
--         end
--     end
-- end

-- Current solution just updates and forces user to run the command again.
local function loop_maybe_apply_code_action(target_kind, target_title, prev_call_cache)
    if not maybe_apply_code_action(target_kind, target_title, prev_call_cache) then
        return false
    end

    vim.cmd.update()
    return true
end

vim.keymap.set("n", "<leader>oi", function()
    local prev_call_cache = {}

    if loop_maybe_apply_code_action("quickfix", "Remove all unused imports", prev_call_cache) then
        return
    end
    prev_call_cache = {}

    if loop_maybe_apply_code_action("quickfix", "remove the unused import", prev_call_cache) then
        return
    end
    prev_call_cache = {}

    if loop_maybe_apply_code_action("quickfix", "remove the unused imports", prev_call_cache) then
        return
    end
    prev_call_cache = {}

    if loop_maybe_apply_code_action("quickfix", "remove the whole `use` item", prev_call_cache) then
        return
    end
    prev_call_cache = {}
end, { buffer = true, silent = true })
