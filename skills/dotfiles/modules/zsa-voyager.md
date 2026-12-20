# ZSA Voyager Keyboard (Oryx + Custom QMK + `zapp`)

## Platform scope

Any OS with USB access (Linux, macOS). Flashes the wired ZSA Voyager with custom QMK firmware built from `favetelinguis/voyager-keymap` so the board natively speaks the 3-layer keybinding contract (`Ctrl+Alt+Super` Hyper hold without stealing `Shift`, `Esc` tap, and `I`/`J`/`K`/`L` arrows matching Niri).

## Dependencies

- [`git-and-worktrees.md`](git-and-worktrees.md) for `git` and authenticated `gh` CLI (needed to trigger and download GitHub Actions firmware builds).
- [`terminal-and-keys.md`](terminal-and-keys.md) for the Ghostty/Herdr 3-layer keybinding contract.

## Install

Ask before installing software:
- **`zapp`** (CLI flasher, used instead of WebUSB because Zen Browser lacks WebUSB/WebHID):
  - **Arch Linux (AUR)**: `yay -S zsa-zapp` (upgrade via `yay -S zsa-zapp`, not `zapp upgrade`).
  - **macOS / other Linux**: install `zapp` from its upstream releases or Homebrew/Cargo package.
- **Linux USB / `hidraw` permissions**: on Arch, `zsa-zapp` installs `/usr/lib/udev/rules.d/50-zsa-zapp.rules`. On other Linux distros, ensure a udev rule grants `MODE:="0666"` for ZSA vendor `3297` and STM32 DFU `0483:df11`, then reload:
  ```sh
  sudo udevadm control --reload-rules && sudo udevadm trigger
  ```

## Configure, build, and flash

### Key architecture facts

- **Board and Oryx layout**: wired `voyager`, public Oryx layout ID `jvdDw` (`https://configure.zsa.io/voyager/layouts/jvdDw/latest`). Use Zen Browser only for editing and compiling in Oryx; flash locally with `zapp`.
- **Firmware repository**: `favetelinguis/voyager-keymap` (fork of `poulainpi/oryx-with-custom-qmk`). Clone into the user's preferred repos directory (`<repos-dir>/voyager-keymap`) if editing custom QMK locally.
  - `oryx` branch: fetched automatically from Oryx by CI; commit only to `main`.
  - `main` branch: holds custom QMK edits in `jvdDw/` (`keymap.c`, `config.h`, `rules.mk`).
  - CI workflow: `.github/workflows/fetch-and-build-layout.yml` (defaults to `layout_id: "jvdDw"`, `layout_geometry: "voyager"`, Actions workflow permissions set to Read and write).
  - Build artifact: `voyager_jvdDw` containing `zsa_voyager_jvdDw.bin`.
- **Custom QMK patch on `main` (`jvdDw/keymap.c`)**:
  - Right outer thumb is `MT(MOD_LCTL | MOD_LALT | MOD_LGUI, KC_ESCAPE)` (`Ctrl+Alt+Super` on hold, `Esc` on tap). Oryx's UI only offers 4-mod `Hyper` (`C+A+S+G`) and `Meh` (`C+A+S`), which would steal `Shift` and break Ghostty-to-Herdr `Shift` chords (`H-S-s`, `H-S-f`, `H-S-o`). Leave that key untouched in Oryx to avoid merge conflicts.
  - Layer 3 arrows map `I`/`J`/`K`/`L` to Up/Left/Down/Right (matching Niri).
  - Keep distinct Left Shift and Right Shift (for Niri `us,se` `grp:shifts_toggle`) and keep `Ins` on Layer 0 (for Ghostty/Voxtype `shift+insert` paste).
- **Coexistence with Linux `keyd`**: when `keyd` is installed ([`terminal-and-keys.md`](terminal-and-keys.md)), scope `/etc/keyd/default.conf`'s `[ids]` to the laptop's built-in keyboard (or exclude the Voyager USB ID) so `keyd` does not double-remap Voyager chords.

### Build and flash workflow

1. **Edit in Oryx (if changing keys/layers)**: update `jvdDw` in Oryx and click **Compile this layout**.
2. **Edit custom QMK (if needed)**: update `<repos-dir>/voyager-keymap/jvdDw/{keymap.c,config.h,rules.mk}`, commit, and push to `main`.
3. **Trigger and watch CI build**:
   ```sh
   gh workflow run fetch-and-build-layout.yml -R favetelinguis/voyager-keymap --ref main
   gh run list -R favetelinguis/voyager-keymap --limit 3
   gh run watch <run-id> -R favetelinguis/voyager-keymap --exit-status
   ```
   If `git merge origin/oryx` fails in CI, resolve locally (`git fetch && git merge origin/oryx`), push `main`, and re-run.
4. **Download the firmware artifact**:
   ```sh
   dl_dir="${TMPDIR:-/tmp}/voyager_jvdDw"
   rm -rf "$dl_dir" && mkdir -p "$dl_dir"
   gh run download <run-id> -R favetelinguis/voyager-keymap -n voyager_jvdDw -D "$dl_dir"
   ```
5. **Confirm the board is visible**: run `zapp devices` (add `--skip-bluetooth` for USB only) and verify the Voyager is listed.
6. **Flash the custom binary**:
   ```sh
   zapp flash "${TMPDIR:-/tmp}/voyager_jvdDw/zsa_voyager_jvdDw.bin"
   ```
   Never run `zapp update` or `zapp flash <oryx-url>` on this board: both pull Oryx's stock image and overwrite the custom QMK patch. Press the Voyager's reset button (or mapped bootloader key) when prompted and wait for `100% Done!`.

### Troubleshooting

- **USB / `hidraw` permission denied (Linux)**: verify udev rules cover vendor `3297` and DFU `0483:df11` with `MODE:="0666"`, reload udev rules, and reconnect the cable.
- **CI push fails**: verify `favetelinguis/voyager-keymap` Actions workflow permissions are set to **Read and write** and both `main` and `oryx` branches exist.

## Verify

- `zapp devices` detects the Voyager (when connected).
- After flashing: test normal typing, right-thumb `Esc` tap, right-thumb `Ctrl+Alt+Super` hold chords in Ghostty/Herdr (including `H-s`/`H-S-s`, `H-f`/`H-S-f`, `H-o`/`H-S-o`), Layer 3 `I`/`J`/`K`/`L` arrows, and `LShift+RShift` layout switching on Niri.
