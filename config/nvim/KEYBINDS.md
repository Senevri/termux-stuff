# Neovim Keybinds

Leader: `Space`

## Core & Editing
| Key | Mode | Action |
| :--- | :--- | :--- |
| `ii` / `jj` | Insert | Exit to Normal mode |
| `Ctrl-s` | N / I / V | Save file |
| `Space /` | Normal | Clear search highlight |
| `<` / `>` | Visual | Indent and keep selection |
| `n` / `N` | Normal | Next / previous search match (centered) |
| `Ctrl-d` / `Ctrl-u` | Normal | Half-page down / up (centered) |

## Windows & Terminal
| Key | Mode | Action |
| :--- | :--- | :--- |
| `Alt-h / j / k / l` | Normal / Term | Move focus between splits |
| `Alt-H / J / K / L` | Normal | Resize split |
| `Space t` | Normal | Open terminal in bottom split |
| `Esc Esc` | Term | Exit terminal mode |

## Diagnostics
| Key | Mode | Action |
| :--- | :--- | :--- |
| `[d` / `]d` | Normal | Previous / next diagnostic |
| `Space d` | Normal | Show diagnostic float |
| `Space q` | Normal | Diagnostics to quickfix list |
| `Space Q` | Normal | Diagnostics to location list |

## LSP (buffer-local)
| Key | Mode | Action |
| :--- | :--- | :--- |
| `K` | Normal | Hover documentation |
| `gd` | Normal | Go to definition |
| `gr` | Normal | References |
| `gt` | Normal | Type definition |
| `gi` | Normal | Implementation |
| `Space rn` | Normal | Rename symbol |
| `Space ca` | Normal | Code action |
| `Space ws` | Normal | Workspace symbols |
| `Space ds` | Normal | Document symbols |
| `Space sh` | Normal | Signature help |
| `Ctrl-k` | Insert | Signature help |
| `Space f` | Normal | Format buffer (if supported) |
| `Space ih` | Normal | Toggle inlay hints *(helper)* |
| `Space li` | Normal | List attached LSP clients *(helper)* |

## Completion (Insert mode)
| Key | Action |
| :--- | :--- |
| `Ctrl-Space` | Trigger completion |
| `Tab` / `Shift-Tab` | Next / previous item (when menu open) |

