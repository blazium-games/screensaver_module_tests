# Screensaver module tests

<p align="center"><img src=".github/readme/card.png" width="100%" alt="Screensaver module tests for Blazium Engine"></p>

**Screensaver:** Exports a project as a Windows screensaver (.scr).

Main classes: `Screensaver`, `EditorExportPlatformWindowsScreensaver`.

## Watch it run

<a href="https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-screensaver-walkthrough.mp4"><img src=".github/readme/results.png" width="100%" alt="The Screensaver tests running on Blazium 0.9.83"></a>

Recorded on 2026-12-19 with the released Blazium 0.9.83 editor for Windows (Godot 4.8 line): **15 tests, 81 checks, none failing.** [Watch the walkthrough](https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-screensaver-walkthrough.mp4) (27 s). It shows the test files, the code of one test and the real run, with nothing typed by hand.

Run the same tests yourself from this folder. The [Blazium CLI](https://blazium.app/download/cli) downloads the exact editor version and gives you its path, so you test on the same build as the recording:

```bash
blazium-cli install 0.9.83
"$(blazium-cli editors path 0.9.83)" --headless --path . -s run_tests.gd
```

In PowerShell:

```powershell
blazium-cli install 0.9.83
& (blazium-cli editors path 0.9.83) --headless --path . -s run_tests.gd
```

To try another build, install it by version number (`blazium-cli install <version>`) and pass that number to `editors path`. `blazium-cli editors` lists what you have installed.

Standalone Autowork + PowerShell gate for the Blazium `screensaver` module. This repository is not the engine module.

## Requirements

- Windows
- Blazium editor built with `module_screensaver_enabled=yes`, `module_autowork_enabled=yes`, and `tests=yes`
- Flavored export template built with `screensaver_template=yes` (`blazium.windows.template_release.x86_64.screensaver.exe`)
- Use the editor tests console binary: `blazium.windows.editor.tests.x86_64.console.exe`

## Environment

| Variable | Used for |
|---|---|
| `BLAZIUM_EXE` | Editor / tests binary (required) |
| `BLAZIUM_TEMPLATE` | Flavored screensaver export template (required for export) |
| `TEST_PROJECT` | Optional override of this suite root |

Scripts error with the variable name if a required tool is unset. They do not assume a sibling engine checkout. Committed export presets leave `custom_template` empty; `validate_all.ps1` injects `BLAZIUM_TEMPLATE` into a temporary copy.

## How to run

```powershell
$env:BLAZIUM_EXE = "blazium.windows.editor.tests.x86_64.console.exe"
$env:BLAZIUM_TEMPLATE = "blazium.windows.template_release.x86_64.screensaver.exe"
& $env:BLAZIUM_EXE --headless --path . --script res://run_tests.gd
.\tools\validate_all.ps1
```

`tools/run_s.ps1` is a manual helper that CreateProcess-launches an exported `.scr` with `/s`. It is not part of the automated gate.

## Coverage

- **C++ doctest** (`--test-case=*[Screensaver]*`): `/s` `/p` `/c` `/a` parse, cover modes, `apply_recorded`.
- **Autowork**: class registration, `Screensaver` singleton, setting values (`cover_mode`, `screen`), `MODE_*` enum, password set/verify/clear, `unlock_succeeded` / `unlock_failed` from `examples/unlock.gd`.
- **PowerShell**: export `.scr` / `.zip` (or Desktop pack + flavored template fallback), packed setting/scene scan, `/c` and `/p` smoke.

## License

MIT License. See `LICENSE`.
