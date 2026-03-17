-- merge.lua: Conflict parsing and resolution

local M = {}

-- Check if content has git merge conflict markers
function M.has_conflicts(content)
    return content:find("<<<<<<<") and content:find("=======") and content:find(">>>>>>>")
end

-- Parse conflict markers from file content.
-- Returns a list of conflicts, each with:
--   local_content, base_content, remote_content,
--   start_line, end_line (1-based in original content)
function M.parse_conflicts(content)
    local conflicts = {}
    local lines = {}
    for line in content:gmatch("([^\n]*)\n?") do
        table.insert(lines, line)
    end

    local current = nil
    local region = "none" -- "none", "local", "base", "remote"

    for i, line in ipairs(lines) do
        local trimmed = line:match("^%s*(.-)%s*$")

        if trimmed:match("^<<<<<<<") then
            current = {
                start_line = i,
                local_lines = {},
                base_lines = {},
                remote_lines = {},
            }
            region = "local"

        elseif trimmed:match("^|||||||") and region == "local" then
            region = "base"

        elseif trimmed == "=======" and (region == "local" or region == "base") then
            region = "remote"

        elseif trimmed:match("^>>>>>>>") and region == "remote" then
            if current then
                current.end_line = i
                table.insert(conflicts, current)
                current = nil
            end
            region = "none"

        else
            if current then
                if region == "local" then
                    table.insert(current.local_lines, line)
                elseif region == "base" then
                    table.insert(current.base_lines, line)
                elseif region == "remote" then
                    table.insert(current.remote_lines, line)
                end
            end
        end
    end

    return conflicts
end

-- Format conflicts for display in a panel
function M.format_conflicts(conflicts)
    if #conflicts == 0 then
        return "No conflicts found"
    end

    local result = "Merge Conflicts: " .. #conflicts .. " found\n"
    result = result .. string.rep("=", 60) .. "\n\n"

    for i, c in ipairs(conflicts) do
        result = result .. "--- Conflict " .. i .. " (lines " .. c.start_line .. "-" .. c.end_line .. ") ---\n\n"

        result = result .. "LOCAL:\n"
        for _, line in ipairs(c.local_lines) do
            result = result .. "  " .. line .. "\n"
        end

        if #c.base_lines > 0 then
            result = result .. "\nBASE:\n"
            for _, line in ipairs(c.base_lines) do
                result = result .. "  " .. line .. "\n"
            end
        end

        result = result .. "\nREMOTE:\n"
        for _, line in ipairs(c.remote_lines) do
            result = result .. "  " .. line .. "\n"
        end

        result = result .. "\nResolution options:\n"
        result = result .. "  Use git.resolve_local, git.resolve_remote, or git.resolve_both\n"
        result = result .. string.rep("-", 40) .. "\n\n"
    end

    return result
end

-- Show merge view for the current file
function M.show_merge()
    local path = numen.active_file()
    if not path or path == "" then
        numen.status_message("No file open")
        return
    end

    local content = numen.active_content()
    if not content or content == "" then
        numen.status_message("File is empty")
        return
    end

    if not M.has_conflicts(content) then
        numen.status_message("No merge conflicts detected in this file")
        return
    end

    local conflicts = M.parse_conflicts(content)
    local formatted = M.format_conflicts(conflicts)

    numen.panel_set_content("git-diff", formatted)
    numen.panel_show("git-diff")
    numen.status_message(#conflicts .. " conflict(s) found -- see panel for details")
end

return M
