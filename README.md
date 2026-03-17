# numentext-git

Git integration plugin for [NumenText](https://github.com/numentech-co/numentext).

Provides diff gutter markers, a diff viewer, and merge conflict resolution.

## Features

- **Gutter markers**: Shows added/modified/deleted indicators in the editor gutter,
  refreshed automatically on file open and save.
- **Git Diff**: View unified diff output for the current file in a panel
  (View > Git Diff or command palette).
- **Merge View**: Parse and display merge conflict markers with resolution options
  (View > Merge View or command palette).
- **Git Blame**: Coming soon.

## Installation

```
numentext --plugin-install https://github.com/numentech-co/numentext-git
```

## Requirements

- NumenText >= 1.0.0
- `git` available on PATH

## Commands

| Command      | Description                              |
|--------------|------------------------------------------|
| `git.diff`   | Show unified diff for current file       |
| `git.merge`  | Show merge conflicts and resolution opts |
| `git.blame`  | Git blame (coming soon)                  |

## How It Works

The plugin uses the `numen.exec` host API to run git commands and
`numen.set_gutter_markers` to update the editor gutter. Diff parsing
and marker computation are done entirely in Lua.

## License

Apache License 2.0. See [LICENSE](LICENSE).
