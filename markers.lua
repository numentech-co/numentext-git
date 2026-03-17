-- markers.lua: Gutter marker computation from git diff

local diff = require("diff")
local M = {}

-- Compute gutter markers from diff hunks.
-- Returns a table of {[0-based-line] = "added"|"modified"|"deleted"}
function M.compute(hunks)
    local result = {}

    for _, hunk in ipairs(hunks) do
        local new_line = hunk.new_start -- 1-based line in new file
        local i = 1

        while i <= #hunk.lines do
            local dl = hunk.lines[i]

            if dl.type == " " then
                -- Context line
                new_line = new_line + 1
                i = i + 1

            elseif dl.type == "-" then
                -- Count consecutive removed lines
                local removed_count = 0
                while i + removed_count <= #hunk.lines and hunk.lines[i + removed_count].type == "-" do
                    removed_count = removed_count + 1
                end

                -- Count consecutive added lines following removed
                local added_count = 0
                while i + removed_count + added_count <= #hunk.lines and hunk.lines[i + removed_count + added_count].type == "+" do
                    added_count = added_count + 1
                end

                if added_count > 0 and removed_count > 0 then
                    -- Modified lines
                    local mod_count = math.min(removed_count, added_count)
                    for j = 1, mod_count do
                        result[new_line - 1] = "modified" -- 0-based
                        new_line = new_line + 1
                    end
                    -- Extra added lines beyond modifications
                    for j = mod_count + 1, added_count do
                        result[new_line - 1] = "added"
                        new_line = new_line + 1
                    end
                    -- Extra removed lines
                    if removed_count > mod_count then
                        result[new_line - 1] = "deleted"
                    end
                else
                    -- Pure deletion
                    local line_num = new_line - 1
                    if line_num < 0 then
                        line_num = 0
                    end
                    result[line_num] = "deleted"
                end

                i = i + removed_count + added_count

            elseif dl.type == "+" then
                -- Pure addition
                result[new_line - 1] = "added"
                new_line = new_line + 1
                i = i + 1
            else
                i = i + 1
            end
        end
    end

    return result
end

-- Refresh gutter markers for the given file path.
function M.refresh(file_path)
    if not file_path or file_path == "" then
        return
    end

    local diff_text, err = diff.run_diff(file_path)
    if err then
        if err == "untracked" then
            -- For untracked files, we could mark all lines as added,
            -- but we skip for now since we cannot know line count
            numen.set_gutter_markers(file_path, {})
        end
        return
    end

    if not diff_text or diff_text == "" then
        -- No changes, clear markers
        numen.set_gutter_markers(file_path, {})
        return
    end

    local hunks = diff.parse_hunks(diff_text)
    local gutter_markers = M.compute(hunks)
    numen.set_gutter_markers(file_path, gutter_markers)
end

return M
