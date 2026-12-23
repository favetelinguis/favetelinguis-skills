# Modus Operandi Tinted Palette

Canonical light palette shared across terminal, editor, TUI tools, and prompt colors. Based on Protesilaos's Modus Operandi Tinted. When configuring any tool that supports theming (or substituting a tool on another OS), map its colors to this palette first, or pick its closest light theme.

| Role | Hex | Usage |
|---|---|---|
| Base background | `#fbf7f0` | Main canvas, editor bg, TUI panel bg |
| Subtle surface | `#efe9dd` | Sidebar, prompts, dialogs, dropdowns |
| Dim surface | `#e0d4ce` | Secondary surface |
| Active row | `#dfd5cf` | Highlighted row, crumbs bg |
| Selection background | `#c9b9b0` | Active selection, cursor line |
| Divider / empty meter | `#c2bcb5` | Dividers, unfilled bars |
| Muted / border | `#9f9690` | Borders, inactive items, disabled text |
| Secondary border | `#78706a` | Overlay text |
| Secondary text | `#595959` | Subtext, info, inactive tabs |
| Primary text | `#000000` | Main foreground |
| Heading / dark blue | `#193668` | Titles, table headers, section labels |
| Accent / blue | `#0031a9` | Primary accent, focused border, match highlight |
| Mid blue | `#3548cf` | Graph mid-gradient |
| Cyan / teal | `#005e8b` | Suggest text, markers, icons, downloads |
| Deep teal | `#005f5f` | Alternate teal, temp start |
| Green | `#006800` | Active/added status, default audio device |
| Deep green | `#00663f` | Meter active center |
| Yellow / ochre | `#6f5500` | Highlights, available start |
| Orange / peach | `#884900` | Pending, warnings, mid graphs |
| Rust | `#972500` | High-usage gradient |
| Red | `#a60000` | Errors, overload, kill, critical |
| Bright red | `#d00000` | fzf pointer |
| Magenta / maroon | `#721045` | Keys, marks, YAML keys, filters |
| Purple / mauve | `#531ab6` | Upload start, mauve accent |

## Ready-to-Use Theme Files

- Ghostty: built-in `theme = Modus Operandi Tinted`
- Emacs: built-in `modus-operandi-tinted`
- btop: [`btop.theme`](btop.theme)
- k9s: [`k9s-skin.yaml`](k9s-skin.yaml)
- Herdr, wiremix, netpala, fzf, `LS_COLORS`: inline in their respective modules, derived from this table.
- `bv` (`beads_viewer`): `theme: light` in `${XDG_CONFIG_HOME:-$HOME/.config}/bv/config.yaml`, launched from Herdr's `tui-launcher.sh` with `NO_COLOR=1` so the `?` help overlay renders in clean monochrome on `#fbf7f0`.
