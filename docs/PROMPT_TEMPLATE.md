# New app from BigBlow_PoshTemplate

> Attach `BigBlow_PoshTemplate_repo.zip` (script, `lang/`, `themes/`), fill in the "My app" section, then send everything.

---

I have a PowerShell 5.1 WinForms template script (attached). Use it to build a new app, described in "My app" below.

## What the template already does (do not rewrite it)
- First launch installer, autostart, shortcuts, tray icon
- Settings window, JSON configuration
- Languages and themes (English and dark built in, others downloaded from GitHub)
- Update check and automatic update from GitHub releases
- DPI scaling, hidden console, memory trimming
- Works as `.ps1` or compiled with ps2exe (`-noConsole -STA`)

## Rules
- Start from the attached script and keep the framework unchanged. If a framework change is really needed, tell me why first.
- Edit the `EDIT ME` zone (name, version, GitHub repo, defaults).
- Put the app in place of `New-MainWindow` (`YOUR APP STARTS HERE`), with its functions just above it.
- Reuse the existing helpers: `New-BaseForm`, `New-Zone`, `New-Label`, `New-Btn`, `New-Check`, `New-TextBox`, `New-Combo`, `New-CloseBtn`, `Show-Dialog`, `Show-Msg`, `T`, `Save-Config`, `Register-AppTimer`, `Start-Delayed`, `Import-LazyAssembly`, `TrimMemory`.
- New settings go in `$DefaultOptions`.
- Call `Invoke-AfterStart` when the main action starts.
- Replace the placeholder "Sub-window" button in Settings with what the app needs, or remove it.
- Every visible text uses `T 'key'`. Add each key to the English block in the script and to all `lang/*.json` files. Remove unused keys.
- Colors and fonts come only from the theme (`$script:Pal`).
- UTF-8 with BOM, CRLF, straight quotes only. Code and comments in English.
- No slow work on the UI thread.
- You cannot run Windows: do static checks and tell me clearly what was not tested.
- Ask me your questions before coding if something important is unclear.

## Deliverables
- The complete `.ps1` script
- A zip for the GitHub repo: script, `lang/`, `themes/`, short `README.md` and `docs/DOCUMENTATION.md`
- The ps2exe command
- Talk to me in French.

---

## My app

**Name:**

**GitHub repo (owner/name):**

**Goal (one or two sentences):**

**Main window (buttons, fields, lists):**

**What each action does:**

**Settings to add:**

**Needs administrator rights:** yes / no

**Other constraints:**
