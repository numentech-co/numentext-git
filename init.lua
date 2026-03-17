-- numentext-git: Git integration plugin for NumenText
-- Provides diff markers, diff view, and merge conflict resolution

local diff = require("diff")
local markers = require("markers")
local merge = require("merge")

-- Register commands
numen.register_command("git.diff", "Git Diff", function()
    diff.show_diff()
end)

numen.register_command("git.merge", "Merge View", function()
    merge.show_merge()
end)

numen.register_command("git.blame", "Git Blame", function()
    numen.status_message("Git Blame: coming soon")
end)

-- Register menu items
numen.register_menu_item("View", "Git Diff", function()
    diff.show_diff()
end)

numen.register_menu_item("View", "Merge View", function()
    merge.show_merge()
end)

-- Register panel for diff output
numen.register_panel("git-diff", "bottom")

-- On file open: compute and set gutter markers
numen.on("file_open", function(path)
    markers.refresh(path)
end)

-- On file save: refresh gutter markers
numen.on("file_save", function(path)
    markers.refresh(path)
end)
