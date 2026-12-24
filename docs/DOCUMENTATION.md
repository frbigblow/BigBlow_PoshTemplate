# Documentation

## Build a new app
1. Edit the `EDIT ME` zone at the top of the script (name, version, GitHub repo, defaults, icons).
2. Replace `New-MainWindow`, at the end of the script (`YOUR APP STARTS HERE`).
3. Call `Invoke-AfterStart` when your main action starts.

## Data folder
`<AppName>Data`, next to the program.

| Item | Content |
|---|---|
| `config.json` | Settings |
| `lang\`, `themes\` | Installed languages and themes |
| `.base\` (inside both) | Original copies used for updates. Do not edit. |
| `remote.json` | Cached list of the files available on GitHub |

## Languages and themes
- Only English and the dark theme are built in.
- Add one for everybody: push `lang/xx.json` or `themes/xx.json` to the `main` branch, then use the refresh button in Settings.
- Add one locally: drop the JSON file in the data folder.
- New text: add the key to the English block in the script and to every `lang/*.json`.
- Updates keep the values you edited.

## Release
1. Increase `$Version`.
2. Create a GitHub release tagged `vX.Y.Z`.
3. Attach `BigBlow_PoshTemplate.ps1` and/or `BigBlow_PoshTemplate.exe`.
4. Optional: attach `<file>.sha256`.

The repository must be public.
