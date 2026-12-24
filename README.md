# BigBlow_PoshTemplate

Reusable WinForms template (PowerShell 5.1) for small Windows 10/11 desktop utilities.
It contains no business logic.

## Features
- First launch installer, autostart, shortcuts, tray icon
- Languages and themes downloaded on demand from this repository
- Update check and automatic update from GitHub releases
- Works as `.ps1` or compiled `.exe`

## Run
```powershell
powershell -ExecutionPolicy Bypass -STA -File .\BigBlow_PoshTemplate.ps1
```

## Compile
```powershell
Install-Module ps2exe -Scope CurrentUser
Invoke-ps2exe .\BigBlow_PoshTemplate.ps1 .\BigBlow_PoshTemplate.exe -noConsole -STA -iconFile .\app.ico -title 'BigBlow_PoshTemplate' -product 'BigBlow_PoshTemplate' -company 'frbigblow' -version '1.0.0.0' -copyright '(c) 2026 frbigblow'
```

See [docs/DOCUMENTATION.md](docs/DOCUMENTATION.md).
