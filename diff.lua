-- diff.lua: Git diff execution and display

local M = {}

-- Run git diff for the current file and return raw output.
-- Returns diff_text, error_string
function M.run_diff(file_path)
    if not file_path or file_path == "" then
        return nil, "no file path"
    end

    -- Extract directory from file path
    local dir = file_path:match("(.*/)")
    if not dir then
        dir = "."
    end

    -- Check if git is available
    local git_check, err = numen.exec("git", {"--version"}, dir)
    if not git_check then
        return nil, "git not available"
    end

    -- Check if inside a git repo
    local repo_check, err = numen.exec("git", {"-C", dir, "rev-parse", "--is-inside-work-tree"}, dir)
    if not repo_check then
        return nil, "not a git repository"
    end

    -- Check if file is tracked
    local tracked, err = numen.exec("git", {"-C", dir, "ls-files", "--error-unmatch", file_path}, dir)
    if not tracked then
        return nil, "untracked"
    end

    -- Run git diff HEAD -- <file>
    local output, err = numen.exec("git", {"-C", dir, "diff", "HEAD", "--", file_path}, dir)
    if not output then
        -- git diff can return exit code 1 with valid output
        return "", nil
    end

    return output, nil
end

-- Parse unified diff into structured hunks.
-- Each hunk: {old_start, old_count, new_start, new_count, lines}
-- Each line: {type="+"/"-"/" ", content=string}
function M.parse_hunks(diff_text)
    if not diff_text or diff_text == "" then
        return {}
    end

    local hunks = {}
    local current_hunk = nil

    for line in diff_text:gmatch("[^\n]*") do
        if line:match("^@@") then
            -- Parse hunk header: @@ -oldStart,oldCount +newStart,newCount @@
            local old_start, old_count, new_start, new_count =
                line:match("@@ %-(%d+),?(%d*) %+(%d+),?(%d*) @@")
            if old_start then
                current_hunk = {
                    old_start = tonumber(old_start),
                    old_count = tonumber(old_count) or 1,
                    new_start = tonumber(new_start),
                    new_count = tonumber(new_count) or 1,
                    lines = {}
                }
                table.insert(hunks, current_hunk)
            end
        elseif current_hunk then
            if #line > 0 then
                local ch = line:sub(1, 1)
                if ch == "+" or ch == "-" or ch == " " then
                    table.insert(current_hunk.lines, {
                        type = ch,
                        content = line:sub(2)
                    })
                end
                -- Ignore lines starting with "\" (no newline at end)
            end
        end
    end

    return hunks
end

-- Show the git diff for the current file in the git-diff panel.
function M.show_diff()
    local path = numen.active_file()
    if not path or path == "" then
        numen.status_message("No file open")
        return
    end

    local diff_text, err = M.run_diff(path)
    if err then
        if err == "untracked" then
            numen.status_message("File is not tracked by git")
        else
            numen.status_message("Git diff error: " .. err)
        end
        return
    end

    if not diff_text or diff_text == "" then
        numen.panel_set_content("git-diff", "No changes detected")
        numen.panel_show("git-diff")
        numen.status_message("No changes")
        return
    end

    -- Format diff with simple markers
    local formatted = "Git Diff: " .. path .. "\n"
    formatted = formatted .. string.rep("-", 60) .. "\n"
    formatted = formatted .. diff_text

    numen.panel_set_content("git-diff", formatted)
    numen.panel_show("git-diff")
    numen.status_message("Git diff shown in panel")
end

return M
