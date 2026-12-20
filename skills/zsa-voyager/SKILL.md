---
name: zsa-voyager
description: Update, build (Oryx + custom QMK), and flash the wired ZSA Voyager with zapp.
disable-model-invocation: true
---

# ZSA Voyager (Oryx + custom QMK + `zapp`)

Edit the layout visually in [Oryx](https://configure.zsa.io/voyager/layouts/jvdDw/latest), merge and compile custom QMK changes in **`favetelinguis/voyager-keymap`** (`~/repos/voyager-keymap`), and flash the `.bin` with `zapp`. Zen Browser lacks WebUSB/WebHID, so use Zen only for editing and compiling in Oryx.

## Key facts

- **Board & Oryx layout:** wired `voyager`, public layout ID **`jvdDw`**
- **GitHub repo:** `favetelinguis/voyager-keymap` (fork of `poulainpi/oryx-with-custom-qmk`, cloned at `~/repos/voyager-keymap`)
  - `oryx` branch: fetched automatically from Oryx by CI; commit only to **`main`**
  - `main` branch: holds custom QMK edits in `jvdDw/` (`keymap.c`, `config.h`, `rules.mk`)
  - Workflow: `.github/workflows/fetch-and-build-layout.yml` (defaults to `layout_id: "jvdDw"`, `layout_geometry: "voyager"`, Actions workflow permissions set to read/write)
  - Artifact: **`voyager_jvdDw`** → `zsa_voyager_jvdDw.bin`
- **Custom QMK patch on `main` (`jvdDw/keymap.c`):** right outer thumb is `MT(MOD_LCTL | MOD_LALT | MOD_LGUI, KC_ESCAPE)` (`Ctrl+Alt+Super` on hold, `Esc` on tap). Oryx's UI only offers 4-mod `Hyper` (`C+A+S+G`) and `Meh` (`C+A+S`), which would steal `Shift` and break Ghostty→Herdr `Shift` chords (`H-S-s`, `H-S-f`, `H-S-o`). Keep that key untouched in Oryx to avoid merge conflicts.
- **Layer 3 arrows:** `I/J/K/L` → `↑/←/↓/→` (matches Niri).

## Workflow

1. **Edit in Oryx (if changing keys/layers):** update `jvdDw` in Oryx and click **Compile this layout** (optional notes become the `oryx` branch commit message).
2. **Edit custom QMK (if needed):** edit `~/repos/voyager-keymap/jvdDw/{keymap.c,config.h,rules.mk}`, commit, and push to `main`.
3. **Build in GitHub Actions:**
   ```bash
   gh workflow run fetch-and-build-layout.yml -R favetelinguis/voyager-keymap --ref main
   gh run list -R favetelinguis/voyager-keymap --limit 3
   gh run watch <run-id> -R favetelinguis/voyager-keymap --exit-status
   ```
   Done when the run reports success. If `git merge origin/oryx` fails in CI, resolve locally (`git fetch && git merge origin/oryx`), push `main`, and re-run.
4. **Download the firmware artifact:**
   ```bash
   mkdir -p ~/Downloads/voyager_jvdDw && rm -f ~/Downloads/voyager_jvdDw/*
   gh run download <run-id> -R favetelinguis/voyager-keymap -n voyager_jvdDw -D ~/Downloads/voyager_jvdDw
   ```
   Done when `~/Downloads/voyager_jvdDw/zsa_voyager_jvdDw.bin` exists.
5. **Check the board is visible:** run `zapp devices` (add `--skip-bluetooth` for USB only). Done when the Voyager appears in the output.
6. **Flash the custom binary:**
   ```bash
   zapp flash ~/Downloads/voyager_jvdDw/zsa_voyager_jvdDw.bin
   ```
   Avoid `zapp update` or `zapp flash <oryx-url>` on this board: they pull Oryx's stock prebuilt image and overwrite the custom QMK patch. Press the Voyager's reset button (or mapped bootloader key) when prompted. Done when `zapp` reports `100% Done!` and the board reconnects for typing.
7. **Verify on this machine:** test typing, right-thumb `Esc` tap and `Ctrl+Alt+Super` hold chords in Ghostty/Herdr (including `H-s`/`H-S-s`, `H-f`/`H-S-f`, `H-o`/`H-S-o`), and `us,se` switching (`LShift+RShift`).

## Machine caveats

- **`keyd` (`/etc/keyd/default.conf`)** is scoped strictly to the built-in laptop keyboard (`[ids] 0001:0001`, `AT Translated Set 2 keyboard`), where it maps `capslock = overload(control, esc)` and `rightalt = layer(hyper)` (`C-A-M`). It ignores the Voyager and all other peripherals.
- **`niri` (`~/.config/niri/config.kdl`)** uses `layout "us,se"` (`grp:shifts_toggle`) and binds `Mod+H` / `Mod+Shift+H` for Voxtype dictation. Keep distinct left and right `Shift` keys for `grp:shifts_toggle`.
- **`ghostty` (`~/.config/ghostty/config`)** uses `keybind = clear`, expects `ctrl+alt+super+...` (without `Shift`) for Herdr chords, and binds `shift+insert` for clipboard paste (keep `Ins` on Layer 0).

## Troubleshooting

- **USB / `hidraw` permission denied:** verify `/usr/lib/udev/rules.d/50-zsa-zapp.rules` grants `MODE:="0666"` for vendor `3297` and DFU `0483:df11`, then run:
  ```bash
  sudo udevadm control --reload-rules && sudo udevadm trigger
  ```
- **CI push fails:** confirm `favetelinguis/voyager-keymap` has Actions workflow permissions set to **Read and write** and both `main` and `oryx` branches exist.
- **Upgrading `zapp` itself:** run `yay -S zsa-zapp` (avoid `zapp upgrade` for AUR installs).
