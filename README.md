# OBS Soundboard

An [OBS Studio](https://obsproject.com/) plugin that adds a soundboard dock: a
grid or list of one-click sound buttons, each with its own hotkey, loop
setting, and playback controls — perfect for stream alerts, sound effects, or
a talk-show style soundboard.

This is a fork of [cg2121/obs-soundboard](https://github.com/cg2121/obs-soundboard)
with a few extra features layered on top (see below).

## Features

- **One-click sounds.** Add audio files to a grid/list dock; click (or use a
  hotkey) to play, pause, stop, restart, or mute/unmute each one.
- **Add multiple files at once.** A dedicated toolbar button opens a
  multi-select file picker and bulk-adds every file you choose, using each
  file's name as the sound's name.
- **Add sounds from a URL.** The sound editor has a "From URL" button —
  paste a direct link to an MP3/AAC/OGG/WAV/FLAC file (e.g. a MyInstants
  link) and it plays by streaming straight from the URL, with no download or
  local caching.
- **Drag & drop.** Drop local audio files or web audio links straight onto
  the dock to add them.
- **Per-sound hotkeys**, loop toggle, rename, duplicate, and grid/list view.
- **Localized** in English, Portuguese (Brazil), Spanish, and Russian.

## Installation

1. Grab the installer or portable zip from a build (see [Building](#building-from-source)
   below), or from this fork's [Releases](../../releases) page if one exists.
2. Run `obs-soundboard-<version>-windows-x64-Installer.exe`, or unzip the
   portable build into your OBS Studio install directory.
3. Start OBS Studio. The **Soundboard** dock is added automatically — enable
   it from `Docks` in the menu bar if it isn't visible.

## Usage

The Soundboard dock has a small toolbar at the bottom:

| Button | Action |
| --- | --- |
| **+** | Add a single sound — opens a dialog to set its name, pick a local file (Browse) or a direct URL (From URL), and toggle looping. |
| **Add Multiple** | Pick several audio files at once; each is added immediately using its filename as the sound name. |
| **–** | Remove the selected sound. |
| **Gear** | Edit the selected sound's name, source, and loop setting. |

Right-click a sound (or empty space in the list) for more options: **Rename**
(also `F2` / `Return`), **Duplicate**, **Filters**, and switching between
**List** and **Grid** view.

Assign a hotkey to any sound, or to the global Play/Pause/Stop/Restart/Mute
actions, under `Settings → Hotkeys`.

## Building from source

This project uses the standard [obs-plugintemplate](https://github.com/obsproject/obs-plugintemplate)
CMake workflow, with dependencies (obs-studio source, obs-deps, Qt6)
described in `buildspec.json` and fetched automatically on first configure.

### Windows

Requirements: Visual Studio (with the Desktop C++ workload) and a matching
Windows SDK, plus CMake ≥ 3.28 and [Inno Setup 6](https://jrsoftware.org/isdl.php)
if you want to build the installer.

```powershell
cmake --preset windows-x64
cmake --build --preset windows-x64 --config RelWithDebInfo
cmake --install build_x64 --prefix release\RelWithDebInfo --config RelWithDebInfo
```

> The `windows-x64` preset's generator/SDK version in `CMakePresets.json` is
> pinned to whatever toolchain is installed on the machine used for this
> fork's changes. If `cmake --preset windows-x64` fails with a Windows SDK or
> generator mismatch, adjust `generator`/`architecture` in that preset to
> match your own Visual Studio + SDK install.

To produce the same installer/portable zip that CI builds, see
`.github/scripts/Build-Windows.ps1` and `.github/scripts/Package-Windows.ps1`
(requires PowerShell 7+ and Inno Setup).

#### Fast local iteration

Rebuilding an installer for every change is slow. `scripts/Deploy-Local.ps1`
copies a fresh build straight into your local OBS plugins folder instead:

```powershell
# rebuild and deploy in one step
.\scripts\Deploy-Local.ps1 -Build

# just redeploy an already-built dll
.\scripts\Deploy-Local.ps1
```

It automatically closes OBS Studio first if it's running (the plugin `.dll`
can't be overwritten while loaded) and reopens it afterwards.

### macOS / Linux

Use the matching preset (`macos` or `ubuntu-x86_64`) with the same
`cmake --preset` / `cmake --build` / `cmake --install` flow. See
`.github/workflows/build-project.yaml` for the exact CI steps.

## Localization

UI strings live in `data/locale/<locale>.ini`. Currently shipped: `en-US`
(default/fallback), `pt-BR`, `es-ES`, `ru-RU`. To add a language, copy
`en-US.ini`, translate the values, and save it as `<locale>.ini` in the same
folder — OBS picks it automatically based on the language set in
`Settings → General`.

## Credits

- Original plugin: [cg2121](https://github.com/cg2121/obs-soundboard).
- Built on the official [obs-plugintemplate](https://github.com/obsproject/obs-plugintemplate).

## License

[GNU General Public License v2.0](LICENSE), matching OBS Studio's own license.
