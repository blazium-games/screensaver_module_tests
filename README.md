# Screensaver module tests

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
