<#
  BigBlow_PoshTemplate.ps1 - Reusable WinForms template for small Windows desktop utilities (ps1 or ps2exe).

  # --- Properties ---
  Title       : BigBlow_PoshTemplate
  Description : Reusable WinForms template for small Windows desktop utilities (ps1 or ps2exe).
  Version     : 1.0.0					# File and product version (1 to 4 numbers)
  Product     :							# Product name (empty = Title)
  Author      :	frbigblow				# fills Company and Copyright when they are empty
  Company     :							# Publisher / company
  Copyright   :							# empty = (c) year + Author
  Trademark   :							# Legal trademarks
  Repository  : https://github.com/frbigblow/BigBlow_PoshTemplate

  # --- Files (paths relative to the script folder) ---
  Icon        :							# .ico (empty = MyScript.ico if present)
  Output      :							# exe name or path (empty = MyScript.exe)
  EmbedFiles  :							# target=source ; target=source  (extracted at startup)

  # --- Options yes / no (empty = no) ---
  NoConsole       :	yes						# no console window (GUI scripts)
  ConHost         :							# force conhost instead of Windows Terminal
  RequireAdmin    :							# ask for elevation (UAC) at startup
  DPIAware        :							# sharp display with Windows scaling
  LongPaths       :							# paths longer than 260 characters
  SupportOS       :							# declare support for recent Windows versions
  Virtualize      :							# registry/file virtualization (not with RequireAdmin)
  NoOutput        :							# no standard output
  NoError         :							# no error output
  NoVisualStyles  :							# classic Windows style (with NoConsole)
  ExitOnCancel    :							# exit when Cancel is clicked on an input prompt
  ConfigFile      :							# generate an .exe.config file
  UnicodeEncoding :							# Unicode console output
  CredentialGUI   :							# Get-Credential as a window (console mode)
  PrepareDebug    :							# data needed to debug the exe

  # --- Misc ---
  Arch        :							# x64, x86 or empty (automatic)
  Thread      : STA						# STA (default, required by WinForms) or MTA
  LCID        :							# exe language, e.g. 1033 = English, 1036 = French
 
  # --- Description ---
  What the template already does :
	- First launch installer, autostart, shortcuts, tray icon
	- Settings window, JSON configuration
	- Languages and themes (English and dark built in, others downloaded from GitHub)
	- Update check and automatic update from GitHub releases
	- DPI scaling, hidden console, memory trimming
	- Works as .ps1 or compiled with ps2exe (-noConsole -STA)
	
#>

# param() must be the first statement of a PowerShell script, so it sits above the EDIT ME zone.
param(
    [switch]$Relaunched,
    [switch]$Updated
)

# ######################################################################
#                               EDIT ME
# ######################################################################

# Identity (keep $Version in sync with the GitHub release tags)
$AppName     = 'BigBlow_PoshTemplate'     # program file name, window titles, release asset name
$Version     = '1.0.0'                    # x.y.z
$Author      = 'frbigblow'
$GithubOwner = 'frbigblow'
$GithubRepo  = 'BigBlow_PoshTemplate'
$RepoUrl     = "https://github.com/$GithubOwner/$GithubRepo"
$GithubBranch = 'main'                    # branch holding the lang\ and themes\ folders

# Files and Windows integration
$DataFolderName = "${AppName}Data"        # data subfolder next to the program
$RunValueName   = $AppName                # value name in HKCU\...\Run
$StartMenuName  = $AppName                # Start menu shortcut name (without .lnk)
$DesktopName    = $AppName                # desktop shortcut name (without .lnk)

# Defaults
$DefaultLang  = ''                        # '' = detect from the Windows UI language, or 'en', 'fr'...
$DefaultTheme = 'dark'                    # file name (without .json) in the themes folder
# Add a new setting here: it is loaded, type-checked and saved automatically.
$DefaultOptions = [ordered]@{
    AutoStart         = $false
    StartMenuShortcut = $false
    DesktopShortcut   = $false
    MinToTray         = $true
    MinimizeWindow    = $false
    CloseAfterStart   = $false
    CheckUpdates      = $false
}

# ======================================================================
#  ICONS - BASE64
#   - App icon : shortcuts (desktop / Start menu), window and taskbar
#   - Tray icon: notification area
# ======================================================================
$AppIconBase64 = @'
'@

$TrayIconBase64 = @'
'@

# ######################################################################
#                           END OF EDIT ME
# ######################################################################


# ======================================================================
#  BUILT-IN LANGUAGE (English only; other languages come from the GitHub repo)
# ======================================================================
$BuiltinLang = [ordered]@{}

$BuiltinLang['en'] = @'
{
  "_name": "English",
  "app_title": "Lorem ipsum - template script",
  "lorem1": "Lorem ipsum dolor sit amet, consectetur adipiscing elit.",
  "lorem2": "Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.",
  "lorem3": "Ut enim ad minim veniam, quis nostrud exercitation ullamco.",
  "run": "Run",
  "run_message": "This is a placeholder action.",
  "settings": "Settings",
  "close": "Close",
  "ok": "OK",
  "yes": "Yes",
  "no": "No",
  "browse": "Browse...",
  "open_folder": "Open folder",
  "tray_show": "Show window",
  "tray_quit": "Quit",
  "first_title": "First launch",
  "first_intro": "Choose where the program should live and how it should behave.",
  "first_folder": "Install folder",
  "lbl_language": "Language",
  "lbl_theme": "Theme",
  "opt_autostart": "Start with Windows",
  "opt_startmenu": "Start menu shortcut",
  "opt_desktop": "Desktop shortcut",
  "opt_tray": "Minimize to the system tray",
  "opt_delete_old": "Delete the old file after copying",
  "opt_minimize": "Minimize the window (taskbar)",
  "opt_close_after": "Close the app after the main action starts",
  "btn_install": "Install in this folder",
  "btn_stay": "Stay in the current folder",
  "risky_warning": "Warning: this folder is not recommended for a program.",
  "risky_confirm": "This folder is not recommended. Are you sure?",
  "exists_confirm": "The program already exists in this folder. Replace it?",
  "install_failed": "Installation failed: {0}",
  "action_failed": "The operation failed: {0}",
  "settings_title": "Settings",
  "sub_window": "Sub-window",
  "sub_message": "Placeholder for your own window.",
  "updates": "Updates",
  "upd_author": "Author: {0}",
  "upd_kind_script": "Type: script (.ps1)",
  "upd_kind_exe": "Type: program (.exe)",
  "upd_startup": "Check for updates at startup",
  "upd_check": "Check for updates",
  "upd_manual": "Manual update",
  "upd_ask": "Version {0} is available. Update automatically now?",
  "upd_latest": "You already have the latest version.",
  "upd_error": "Unable to check for updates: {0}",
  "upd_downloading": "Downloading the update...",
  "upd_failed": "Update failed: {0}",
  "upd_done": "The program has been updated to version {0}.",
  "upd_no_asset": "The release has no file named {0}.",
  "upd_bad_link": "The download link is not a GitHub link.",
  "upd_bad_hash": "The checksum does not match.",
  "upd_bad_file": "The downloaded file is not valid.",
  "icon_warning": "The {0} could not be loaded: {1} The default icon is used.",
  "icon_app": "app icon",
  "icon_tray": "tray icon",
  "icon_not_base64": "the text is not valid base64.",
  "icon_is_png": "it is a PNG image, an .ico file is required.",
  "icon_unreadable": "the icon cannot be read.",
  "refresh": "Refresh list",
  "dl_running": "Downloading...",
  "dl_failed": "Download failed: {0}"
}
'@

# ======================================================================
#  BUILT-IN THEME (dark only; other themes come from the GitHub repo)
# ======================================================================
$BuiltinTheme = [ordered]@{}

$BuiltinTheme['dark'] = @'
{
  "_name": "Dark",
  "Back": "#1E1E1E",
  "Panel": "#252526",
  "Control": "#333337",
  "ControlHover": "#3E3E44",
  "Text": "#F1F1F1",
  "Muted": "#A0A0A0",
  "Accent": "#0A64AD",
  "AccentText": "#FFFFFF",
  "Border": "#4A4A50",
  "Warning": "#FF6B6B",
  "DarkTitleBar": true,
  "FontName": "Segoe UI",
  "FontSize": 9.5
}
'@


# ######################################################################
#                              FRAMEWORK
# ######################################################################

# ---------------------------------------------------------------- Host
$ProcessPath = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName
$IsExe = @('powershell', 'pwsh', 'powershell_ise') -notcontains [System.IO.Path]::GetFileNameWithoutExtension($ProcessPath)
$IsIse = $Host.Name -like '*ISE*'
if ($IsExe) { $SelfPath = $ProcessPath } else { $SelfPath = $PSCommandPath }
if (-not $SelfPath) { $SelfPath = Join-Path (Get-Location).Path "$AppName.ps1" }   # unsaved script
$PowerShellExe = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"

# Command line arguments used to start a .ps1 copy of the app
function Get-ScriptArguments([string]$Path) {
    '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -STA -File "{0}" -Relaunched' -f $Path
}

# Start a copy of the app (.ps1 or .exe)
function Start-App([string]$Path, [switch]$AfterUpdate) {
    $extra = ''
    if ($AfterUpdate) { $extra = '-Updated' }
    $dir = Split-Path -Parent $Path
    if ([System.IO.Path]::GetExtension($Path) -eq '.ps1') {
        Start-Process -FilePath $PowerShellExe -ArgumentList "$(Get-ScriptArguments $Path) $extra" -WorkingDirectory $dir -WindowStyle Hidden
    } elseif ($extra) {
        Start-Process -FilePath $Path -ArgumentList $extra -WorkingDirectory $dir
    } else {
        Start-Process -FilePath $Path -WorkingDirectory $dir
    }
}

# Relaunch once without a visible console
if (-not $Relaunched -and -not $IsIse -and -not $IsExe) {
    Start-App -Path $SelfPath -AfterUpdate:$Updated
    exit
}

# ---------------------------------------------------------------- Assemblies and native helpers
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

if (-not ('TemplateNative' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class TemplateNative {
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int cmd);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr hWnd, int attr, ref int value, int size);
    [DllImport("kernel32.dll")] public static extern bool SetProcessWorkingSetSize(IntPtr process, IntPtr min, IntPtr max);
    [DllImport("shell32.dll", CharSet = CharSet.Unicode)] public static extern int SetCurrentProcessExplicitAppUserModelID(string appId);
}
'@
}

[void][TemplateNative]::SetProcessDPIAware()
[void][TemplateNative]::SetCurrentProcessExplicitAppUserModelID($AppName)   # own taskbar icon for .ps1
[System.Windows.Forms.Application]::EnableVisualStyles()
try { [System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false) } catch { }

$graphics = [System.Drawing.Graphics]::FromHwnd([IntPtr]::Zero)
$DpiScale = $graphics.DpiX / 96.0
$graphics.Dispose()

# Scale a 96-DPI value to the system DPI
function S([double]$Value) { [int][math]::Round($Value * $DpiScale) }

# Load a rarely used assembly on first use only
$script:LoadedAssemblies = @{}
function Import-LazyAssembly([string]$Name) {
    if (-not $script:LoadedAssemblies[$Name]) {
        Add-Type -AssemblyName $Name
        $script:LoadedAssemblies[$Name] = $true
    }
}

function Invoke-TrimMemory {
    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
    [GC]::Collect()
    $process = [System.Diagnostics.Process]::GetCurrentProcess()
    [void][TemplateNative]::SetProcessWorkingSetSize($process.Handle, [IntPtr](-1), [IntPtr](-1))
    $process.Dispose()
}
Set-Alias -Name TrimMemory -Value Invoke-TrimMemory

# Run a script block once after a delay
function Start-Delayed([int]$Milliseconds, [scriptblock]$Action) {
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = $Milliseconds
    $timer.Tag = $Action
    $timer.Add_Tick({ $this.Stop(); $todo = $this.Tag; $this.Dispose(); & $todo })
    $timer.Start()
}

# Periodic timers: register them here so they slow down while the window is hidden
$script:AppTimers = New-Object System.Collections.Generic.List[object]
function Register-AppTimer([int]$ActiveMs, [int]$HiddenMs, [scriptblock]$OnTick) {
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = $ActiveMs
    $timer.Tag = @{ Active = $ActiveMs; Hidden = $HiddenMs }
    $timer.Add_Tick($OnTick)
    $timer.Start()
    $script:AppTimers.Add($timer)
    return $timer
}

function Set-TimerPace([bool]$Hidden) {
    foreach ($timer in $script:AppTimers) {
        if ($Hidden) { $timer.Interval = $timer.Tag.Hidden } else { $timer.Interval = $timer.Tag.Active }
    }
}

# ---------------------------------------------------------------- Files and data folder
$Utf8 = New-Object System.Text.UTF8Encoding($false)

function Read-Json([string]$Path) {
    [System.IO.File]::ReadAllText($Path, $Utf8) | ConvertFrom-Json
}

function Write-TextFile([string]$Path, [string]$Text) {
    [System.IO.File]::WriteAllText($Path, $Text, $Utf8)
}

function Get-Sha256([string]$Path) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $stream = [System.IO.File]::OpenRead($Path)
    try { ([BitConverter]::ToString($sha.ComputeHash($stream))) -replace '-', '' }
    finally { $stream.Dispose(); $sha.Dispose() }
}

function Set-DataDir([string]$ProgramDir) {
    $script:DataDir    = Join-Path $ProgramDir $DataFolderName
    $script:ConfigPath = Join-Path $script:DataDir 'config.json'
    $script:IconPath   = Join-Path $script:DataDir "$AppName.ico"
    $script:CleanupPath = Join-Path $script:DataDir 'cleanup.json'
    $script:RemotePath  = Join-Path $script:DataDir 'remote.json'
}

# Original copy of a shipped file, kept to tell user edits from old defaults
function Get-ResourcePath([string]$Folder, [string]$Code, [switch]$Base) {
    $dir = Join-Path $script:DataDir $Folder
    if ($Base) { $dir = Join-Path $dir '.base' }
    Join-Path $dir "$Code.json"
}

function ConvertTo-JsonText($Object) {
    # PowerShell 5.1 escapes ' & < > : restore them so the file stays easy to edit
    $json = $Object | ConvertTo-Json
    [regex]::Replace($json, '(?<!\\)((?:\\\\)*)\\u00(27|26|3c|3e)', {
        param($m) $m.Groups[1].Value + [char][Convert]::ToInt32($m.Groups[2].Value, 16)
    })
}

# Install or update a file key by key: user edits are kept, untouched values follow the new version
function Update-ResourceFile([string]$Folder, [string]$Code, [string]$NewText) {
    $file = Get-ResourcePath $Folder $Code
    $baseFile = Get-ResourcePath $Folder $Code -Base
    [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $baseFile))
    $normal = { param($t) ([string]$t).Replace("`r`n", "`n").Trim() }
    $new = $NewText | ConvertFrom-Json

    $baseText = $null
    if (Test-Path -LiteralPath $baseFile) { $baseText = [System.IO.File]::ReadAllText($baseFile, $Utf8) }

    if (-not (Test-Path -LiteralPath $file)) {
        Write-TextFile $file $NewText
    } elseif ($null -eq $baseText -or (& $normal $baseText) -cne (& $normal $NewText)) {
        $currentText = [System.IO.File]::ReadAllText($file, $Utf8)
        if ($null -ne $baseText -and (& $normal $currentText) -ceq (& $normal $baseText)) {
            Write-TextFile $file $NewText   # never edited
        } else {
            try {
                $current = $currentText | ConvertFrom-Json
                $base = $null
                if ($baseText) { $base = $baseText | ConvertFrom-Json }
                $changed = $false
                foreach ($prop in $new.PSObject.Properties) {
                    $mine = $current.PSObject.Properties[$prop.Name]
                    if ($null -eq $mine) {
                        $current | Add-Member -MemberType NoteProperty -Name $prop.Name -Value $prop.Value
                        $changed = $true
                    } elseif ($base -and $base.PSObject.Properties[$prop.Name] -and
                              [string]$mine.Value -ceq [string]$base.PSObject.Properties[$prop.Name].Value -and
                              [string]$mine.Value -cne [string]$prop.Value) {
                        $mine.Value = $prop.Value
                        $changed = $true
                    }
                }
                if ($changed) { Write-TextFile $file (ConvertTo-JsonText $current) }
            } catch { return }   # corrupt user file: left untouched
        }
    }
    Write-TextFile $baseFile $NewText
}

# Create the data folders and the built-in files. User edits are never overwritten.
function Initialize-DataFiles {
    foreach ($set in @(@{ Folder = 'lang'; Data = $BuiltinLang }, @{ Folder = 'themes'; Data = $BuiltinTheme })) {
        [void][System.IO.Directory]::CreateDirectory((Join-Path $script:DataDir $set.Folder))
        foreach ($code in $set.Data.Keys) { Update-ResourceFile $set.Folder $code $set.Data[$code] }
    }
}

# Merge a JSON object over a base table; only valid values are taken
function Merge-Table($Base, $Json, [string]$DefaultName) {
    $table = @{}
    foreach ($key in $Base.Keys) { $table[$key] = $Base[$key] }
    $table['_name'] = $DefaultName
    foreach ($key in @($table.Keys)) {
        $prop = $Json.PSObject.Properties[$key]
        if ($null -eq $prop) { continue }
        $value = $prop.Value
        $valid = switch ($key) {
            'DarkTitleBar' { $value -is [bool] }
            'FontSize'     { ($value -is [int] -or $value -is [long] -or $value -is [double] -or $value -is [decimal]) -and $value -ge 7 -and $value -le 14 }
            default {
                if ($value -isnot [string] -or -not $value.Trim()) { $false }
                elseif ($Base[$key] -is [string] -and $Base[$key].StartsWith('#')) { $value -match '^#[0-9A-Fa-f]{6}$' }
                else { $true }
            }
        }
        if ($valid) { $table[$key] = $value }
    }
    return $table
}

function ConvertTo-Table($Json) {
    $table = @{}
    foreach ($prop in $Json.PSObject.Properties) { $table[$prop.Name] = $prop.Value }
    return $table
}

# Load every <data>\<folder>\*.json. $Fallback is the built-in entry used for missing keys.
function Import-Tables([string]$Folder, $Builtin, [string]$Fallback) {
    $base = ConvertTo-Table ($Builtin[$Fallback] | ConvertFrom-Json)
    $result = [ordered]@{}
    $path = Join-Path $script:DataDir $Folder
    if (Test-Path -LiteralPath $path) {
        foreach ($file in (Get-ChildItem -LiteralPath $path -Filter '*.json' -File | Sort-Object Name)) {
            try {
                $json = Read-Json $file.FullName
                if ($json -isnot [System.Management.Automation.PSCustomObject]) { continue }
                $code = $file.BaseName.ToLowerInvariant()
                $result[$code] = Merge-Table $base $json $code
            } catch { }   # corrupt file: ignored
        }
    }
    if ($result.Count -eq 0) {   # nothing on disk yet: use the built-ins in memory
        foreach ($code in $Builtin.Keys) { $result[$code] = Merge-Table $base ($Builtin[$code] | ConvertFrom-Json) $code }
    }
    if (-not $result.Contains($Fallback)) { $result[$Fallback] = $base }
    return $result
}

function Import-Resources {
    $script:Languages = Import-Tables 'lang' $BuiltinLang 'en'
    $script:Themes    = Import-Tables 'themes' $BuiltinTheme 'dark'
}

# Translated text. Optional values fill {0}, {1}...
function T([string]$Key, [object[]]$Values) {
    $text = $script:Strings[$Key]
    if ($null -eq $text) { return $Key }
    if ($Values) {
        try { return ($text -f $Values) } catch { return $text }   # bad braces in an edited file
    }
    return $text
}

# Apply the current language and theme ($script:Strings and $script:Pal)
function Set-Theme {
    $script:Strings = $script:Languages[$script:Cfg.Lang]
    $theme = $script:Themes[$script:Cfg.Theme]
    $pal = @{}
    foreach ($key in $theme.Keys) {
        $value = $theme[$key]
        if ($value -is [string] -and $value -match '^#[0-9A-Fa-f]{6}$') { $pal[$key] = [System.Drawing.ColorTranslator]::FromHtml($value) }
        else { $pal[$key] = $value }
    }
    $script:Pal = $pal
    $script:UiFont    = New-Object System.Drawing.Font([string]$pal.FontName, [single]$pal.FontSize)
    $script:TitleFont = New-Object System.Drawing.Font([string]$pal.FontName, [single]($pal.FontSize + 4), [System.Drawing.FontStyle]::Bold)
}

# ---------------------------------------------------------------- Configuration
function Get-DefaultLanguage {
    if ($DefaultLang -and $script:Languages.Contains($DefaultLang)) { return $DefaultLang }
    $ui = [System.Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName
    if ($script:Languages.Contains($ui)) { return $ui }
    return 'en'
}

function Import-Config {
    $theme = 'dark'
    if ($script:Themes.Contains($DefaultTheme)) { $theme = $DefaultTheme }
    $config = [ordered]@{ Lang = (Get-DefaultLanguage); Theme = $theme }
    foreach ($key in $DefaultOptions.Keys) { $config[$key] = $DefaultOptions[$key] }

    if (Test-Path -LiteralPath $script:ConfigPath) {
        try {
            $json = Read-Json $script:ConfigPath
            foreach ($key in @($config.Keys)) {
                $prop = $json.PSObject.Properties[$key]
                if ($null -eq $prop -or $null -eq $prop.Value) { continue }
                $value = $prop.Value
                if ($key -eq 'Lang')      { if ($script:Languages.Contains([string]$value)) { $config[$key] = [string]$value } }
                elseif ($key -eq 'Theme') { if ($script:Themes.Contains([string]$value)) { $config[$key] = [string]$value } }
                elseif ($config[$key] -is [bool])   { if ($value -is [bool]) { $config[$key] = $value } }
                elseif ($config[$key] -is [int])    { if ($value -is [int] -or $value -is [long]) { $config[$key] = [int]$value } }
                elseif ($config[$key] -is [string]) { if ($value -is [string]) { $config[$key] = $value } }
            }
        } catch { }   # corrupt file: defaults
    }
    $script:Cfg = $config
}
Set-Alias -Name Load-Config -Value Import-Config

# Nothing is written before the first-launch window is completed ($script:CanSave)
function Save-Config {
    if (-not $script:CanSave) { return }
    try {
        [void][System.IO.Directory]::CreateDirectory($script:DataDir)
        Write-TextFile $script:ConfigPath ($script:Cfg | ConvertTo-Json)
    } catch {
        [void](Show-Msg (T 'action_failed' $_.Exception.Message) -Warn)
    }
}

# ---------------------------------------------------------------- Icons
$script:IconWarnings = New-Object System.Collections.Generic.List[string]

# Returns @{ Icon; Bytes } or $null. Adds a warning when the base64 text is unusable.
function ConvertFrom-IconBase64([string]$Base64, [string]$Label, [System.Drawing.Size]$Size) {
    $clean = ($Base64 -replace '^\s*data:[^,]*,', '') -replace '\s', ''
    if (-not $clean) { return $null }
    $reason = $null
    try { $bytes = [Convert]::FromBase64String($clean) } catch { $reason = T 'icon_not_base64' }
    if (-not $reason) {
        if ($bytes.Length -ge 4 -and $bytes[0] -eq 0x89 -and $bytes[1] -eq 0x50 -and $bytes[2] -eq 0x4E -and $bytes[3] -eq 0x47) {
            $reason = T 'icon_is_png'
        } elseif ($bytes.Length -lt 22 -or $bytes[0] -ne 0 -or $bytes[1] -ne 0 -or $bytes[2] -ne 1 -or $bytes[3] -ne 0) {
            $reason = T 'icon_unreadable'
        } else {
            try {
                $stream = New-Object System.IO.MemoryStream(, $bytes)
                $icon = New-Object System.Drawing.Icon($stream, $Size)
                return @{ Icon = $icon; Bytes = $bytes }
            } catch { $reason = T 'icon_unreadable' }
        }
    }
    $script:IconWarnings.Add((T 'icon_warning' $Label, $reason))
    return $null
}

function Import-Icons {
    $script:IconWarnings.Clear()
    $app = ConvertFrom-IconBase64 $AppIconBase64 (T 'icon_app') ([System.Windows.Forms.SystemInformation]::IconSize)
    $tray = ConvertFrom-IconBase64 $TrayIconBase64 (T 'icon_tray') ([System.Windows.Forms.SystemInformation]::SmallIconSize)
    $script:AppIconBytes = $null
    if ($app) {
        $script:AppIcon = $app.Icon
        $script:AppIconBytes = $app.Bytes
    } elseif ($IsExe) {
        $script:AppIcon = [System.Drawing.Icon]::ExtractAssociatedIcon($SelfPath)   # ps2exe -iconFile
    } else {
        $script:AppIcon = [System.Drawing.SystemIcons]::Application
    }
    if ($tray) { $script:TrayIcon = $tray.Icon } else { $script:TrayIcon = $script:AppIcon }
}

# Write the .ico used by the shortcuts
function Save-IconFile {
    if (-not $script:AppIconBytes) { return }
    try {
        [void][System.IO.Directory]::CreateDirectory($script:DataDir)
        [System.IO.File]::WriteAllBytes($script:IconPath, $script:AppIconBytes)
    } catch { }
}

# ---------------------------------------------------------------- Languages and themes from GitHub
$script:Remote = @{ lang = @(); themes = @(); SyncedVersion = '' }

function Test-ResourceCode([string]$Code) { $Code -match '^[A-Za-z0-9_-]{1,32}$' }

# Cached list of the files available in the repository
function Import-RemoteList {
    $script:Remote = @{ lang = @(); themes = @(); SyncedVersion = '' }
    if (-not (Test-Path -LiteralPath $script:RemotePath)) { return }
    try {
        $json = Read-Json $script:RemotePath
        foreach ($folder in 'lang', 'themes') {
            $script:Remote[$folder] = @($json.$folder | Where-Object { Test-ResourceCode $_ })
        }
        $script:Remote.SyncedVersion = [string]$json.SyncedVersion
    } catch { }
}

function Save-RemoteList {
    if (-not $script:CanSave) { return }
    try {
        [void][System.IO.Directory]::CreateDirectory($script:DataDir)
        Write-TextFile $script:RemotePath ($script:Remote | ConvertTo-Json)
    } catch { }
}

# Download several texts in parallel; a failed download gives $null
function Get-RemoteTexts([string[]]$Urls) {
    $client = New-HttpClient 10
    try {
        $tasks = @(foreach ($url in $Urls) { $client.GetStringAsync($url) })
        try { $null = Wait-Task ([System.Threading.Tasks.Task]::WhenAll([System.Threading.Tasks.Task[]]$tasks)) (T 'dl_running') } catch { }
        $texts = @(foreach ($task in $tasks) {
            if ($task.Status -eq 'RanToCompletion') { $task.Result } else { $null }
        })
        return , $texts
    } finally { $client.Dispose() }
}

# Read the repository folders; returns $false when GitHub cannot be reached
function Update-RemoteList {
    $folders = 'lang', 'themes'
    $urls = foreach ($folder in $folders) { "https://api.github.com/repos/$GithubOwner/$GithubRepo/contents/$($folder)?ref=$GithubBranch" }
    $texts = Get-RemoteTexts $urls
    $ok = $true
    for ($i = 0; $i -lt $folders.Count; $i++) {
        if (-not $texts[$i]) { $ok = $false; continue }
        try {
            $items = $texts[$i] | ConvertFrom-Json
            $script:Remote[$folders[$i]] = @($items | Where-Object { $_.type -eq 'file' -and $_.name -like '*.json' } |
                ForEach-Object { [System.IO.Path]::GetFileNameWithoutExtension($_.name).ToLowerInvariant() } |
                Where-Object { Test-ResourceCode $_ })
        } catch { $ok = $false }
    }
    return $ok
}

# Download and install (or merge) the given files; returns $true when all succeeded
function Install-Resources([string]$Folder, [string[]]$Codes) {
    if (-not $Codes) { return $true }
    $urls = foreach ($code in $Codes) { "https://raw.githubusercontent.com/$GithubOwner/$GithubRepo/$GithubBranch/$Folder/$code.json" }
    $texts = Get-RemoteTexts $urls
    $ok = $true
    for ($i = 0; $i -lt $Codes.Count; $i++) {
        try {
            if (-not $texts[$i]) { throw 'no data' }
            $text = $texts[$i].TrimStart([char]0xFEFF)
            if (($text | ConvertFrom-Json) -isnot [System.Management.Automation.PSCustomObject]) { throw 'not an object' }
            Update-ResourceFile $Folder $Codes[$i] $text
        } catch { $ok = $false }
    }
    return $ok
}

# Codes of the files previously downloaded from GitHub
function Get-DownloadedCodes([string]$Folder, $Builtin) {
    $dir = Join-Path (Join-Path $script:DataDir $Folder) '.base'
    if (-not (Test-Path -LiteralPath $dir)) { return }
    Get-ChildItem -LiteralPath $dir -Filter '*.json' -File | ForEach-Object { $_.BaseName } |
        Where-Object { -not $Builtin.Contains($_) -and (Test-Path -LiteralPath (Get-ResourcePath $Folder $_)) }
}

# Refresh the remote list and update the downloaded files
function Sync-Resources([switch]$ShowErrors) {
    $ok = Update-RemoteList
    foreach ($set in @(@{ Folder = 'lang'; Builtin = $BuiltinLang }, @{ Folder = 'themes'; Builtin = $BuiltinTheme })) {
        $codes = @(Get-DownloadedCodes $set.Folder $set.Builtin | Where-Object { $script:Remote[$set.Folder] -contains $_ })
        if (-not (Install-Resources $set.Folder $codes)) { $ok = $false }
    }
    if ($ok) { $script:Remote.SyncedVersion = $Version }
    Save-RemoteList
    if (-not $ok -and $ShowErrors) { [void](Show-Msg (T 'dl_failed' 'GitHub') -Warn) }
}

# Installed entries plus the downloadable ones (marked with an arrow)
function Get-Choices([string]$Folder, $Installed) {
    $choices = [ordered]@{}
    foreach ($code in $Installed.Keys) { $choices[$code] = $Installed[$code] }
    foreach ($code in $script:Remote[$Folder]) {
        if ($choices.Contains($code)) { continue }
        $name = $code
        if ($Folder -eq 'lang') {
            try { $name = [System.Globalization.CultureInfo]::GetCultureInfo($code).NativeName } catch { }
        }
        $name = $name.Substring(0, 1).ToUpper() + $name.Substring(1)
        $choices[$code] = @{ _name = "$name  $([char]0x2193)" }
    }
    return $choices
}

# ---------------------------------------------------------------- UI factories
function New-BaseForm([string]$Title, [int]$Width, [int]$Height) {
    $form = New-Object System.Windows.Forms.Form
    $form.Text = $Title
    $form.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::None
    $form.ClientSize = New-Object System.Drawing.Size((S $Width), (S $Height))
    $form.FormBorderStyle = 'FixedSingle'
    $form.MaximizeBox = $false
    $form.StartPosition = 'CenterScreen'
    $form.BackColor = $script:Pal.Back
    $form.ForeColor = $script:Pal.Text
    $form.Font = $script:UiFont
    $form.Icon = $script:AppIcon
    $form.Add_HandleCreated({
        if ($script:Pal.DarkTitleBar) {
            $on = 1
            if ([TemplateNative]::DwmSetWindowAttribute($this.Handle, 20, [ref]$on, 4) -ne 0) {
                [void][TemplateNative]::DwmSetWindowAttribute($this.Handle, 19, [ref]$on, 4)
            }
        }
    })
    $form.Add_Shown({
        if ($script:NeedRestore) {   # first window after a hidden relaunch
            $script:NeedRestore = $false
            [void][TemplateNative]::ShowWindow($this.Handle, 9)   # SW_RESTORE
            [void][TemplateNative]::SetForegroundWindow($this.Handle)
        }
    })
    return $form
}

# Common placement for every control (values are 96-DPI units)
function Add-Control($Parent, $Control, [int]$X, [int]$Y, [int]$Width, [int]$Height) {
    $Control.Location = New-Object System.Drawing.Point((S $X), (S $Y))
    $Control.Size = New-Object System.Drawing.Size((S $Width), (S $Height))
    $Parent.Controls.Add($Control)
    return $Control
}

function New-Zone($Parent, [int]$X, [int]$Y, [int]$Width, [int]$Height) {
    $zone = New-Object System.Windows.Forms.Panel
    $zone.BackColor = $script:Pal.Panel
    Add-Control $Parent $zone $X $Y $Width $Height
}

function New-Label($Parent, [string]$Text, [int]$X, [int]$Y, [int]$Width, [int]$Height = 22, [switch]$Muted, [switch]$Title) {
    $label = New-Object System.Windows.Forms.Label
    $label.Text = $Text
    $label.UseMnemonic = $false
    $label.AutoEllipsis = $true
    if ($Muted) { $label.ForeColor = $script:Pal.Muted }
    if ($Title) { $label.Font = $script:TitleFont; $label.ForeColor = $script:Pal.Text }
    Add-Control $Parent $label $X $Y $Width $Height
}

function New-Btn($Parent, [string]$Text, [int]$X, [int]$Y, [int]$Width, [int]$Height, [scriptblock]$OnClick, [switch]$Primary) {
    $button = New-Object System.Windows.Forms.Button
    $button.Text = $Text
    $button.UseMnemonic = $false
    $button.FlatStyle = 'Flat'
    $button.FlatAppearance.BorderColor = $script:Pal.Border
    if ($Primary) {
        $button.BackColor = $script:Pal.Accent
        $button.ForeColor = $script:Pal.AccentText
    } else {
        $button.BackColor = $script:Pal.Control
        $button.ForeColor = $script:Pal.Text
        $button.FlatAppearance.MouseOverBackColor = $script:Pal.ControlHover
    }
    if ($OnClick) { $button.Add_Click($OnClick) }
    Add-Control $Parent $button $X $Y $Width $Height
}

function New-Check($Parent, [string]$Text, [int]$X, [int]$Y, [int]$Width, [bool]$Checked) {
    $check = New-Object System.Windows.Forms.CheckBox
    $check.Text = $Text
    $check.UseMnemonic = $false
    $check.Checked = $Checked
    $check.ForeColor = $script:Pal.Text
    Add-Control $Parent $check $X $Y $Width 24
}

function New-CloseBtn($Form, $Parent, [int]$X, [int]$Y, [int]$Width = 96) {
    $button = New-Btn $Parent (T 'close') $X $Y $Width 30 { $this.FindForm().Close() }
    $Form.CancelButton = $button
    return $button
}

function New-TextBox($Parent, [string]$Text, [int]$X, [int]$Y, [int]$Width, [switch]$ReadOnly) {
    $box = New-Object System.Windows.Forms.TextBox
    $box.Text = $Text
    $box.ReadOnly = [bool]$ReadOnly
    $box.BorderStyle = 'FixedSingle'
    $box.BackColor = $script:Pal.Control
    $box.ForeColor = $script:Pal.Text
    Add-Control $Parent $box $X $Y $Width 24
}

# Combo filled from a table of tables (uses the _name of each entry); Tag holds the codes
function New-Combo($Parent, $Table, [string]$Selected, [int]$X, [int]$Y, [int]$Width) {
    $combo = New-Object System.Windows.Forms.ComboBox
    $combo.DropDownStyle = 'DropDownList'
    $combo.FlatStyle = 'Flat'
    $combo.BackColor = $script:Pal.Control
    $combo.ForeColor = $script:Pal.Text
    $codes = @($Table.Keys)
    foreach ($code in $codes) { [void]$combo.Items.Add([string]$Table[$code]['_name']) }
    $combo.Tag = $codes
    $combo.SelectedIndex = [array]::IndexOf($codes, $Selected)
    Add-Control $Parent $combo $X $Y $Width 24
}

function Show-Dialog($Form) {
    if ($script:MainForm -and $script:MainForm.Visible) { $Form.StartPosition = 'CenterParent' }
    [void]$Form.ShowDialog()
}

# Themed message box. With -YesNo, returns $true when the user picks Yes.
function Show-Msg([string]$Text, [switch]$YesNo, [switch]$Warn) {
    $form = New-BaseForm $AppName 400 160
    $form.MinimizeBox = $false
    $label = New-Object System.Windows.Forms.Label
    $label.UseMnemonic = $false
    $label.Text = $Text
    $label.AutoSize = $true
    $label.MaximumSize = New-Object System.Drawing.Size((S 368), 0)
    $label.Location = New-Object System.Drawing.Point((S 16), (S 18))
    if ($Warn) { $label.ForeColor = $script:Pal.Warning }
    $form.Controls.Add($label)
    $top = [int][math]::Ceiling($label.PreferredHeight / $DpiScale) + 36
    $form.ClientSize = New-Object System.Drawing.Size((S 400), (S ($top + 46)))
    if ($YesNo) {
        $yes = New-Btn $form (T 'yes') 184 $top 96 30 -Primary
        $yes.DialogResult = 'Yes'
        $no = New-Btn $form (T 'no') 288 $top 96 30
        $no.DialogResult = 'No'
        $form.AcceptButton = $yes
        $form.CancelButton = $no
    } else {
        $ok = New-Btn $form (T 'ok') 288 $top 96 30 -Primary
        $ok.DialogResult = 'OK'
        $form.AcceptButton = $ok
        $form.CancelButton = $ok
    }
    Show-Dialog $form
    $answer = $form.DialogResult -eq 'Yes'
    $form.Dispose()
    return $answer
}

# Close every window, main window last
function Stop-App {
    $script:Reopen = $false
    $forms = @([System.Windows.Forms.Application]::OpenForms)
    [array]::Reverse($forms)
    foreach ($form in $forms) { $form.Close() }
}

function Open-ProgramFolder {
    Start-Process -FilePath 'explorer.exe' -ArgumentList ('/select,"{0}"' -f $SelfPath)
}

# ---------------------------------------------------------------- Windows integration
function Set-Shortcut([string]$LinkPath, [string]$Program) {
    $shell = New-Object -ComObject WScript.Shell
    $link = $shell.CreateShortcut($LinkPath)
    if ([System.IO.Path]::GetExtension($Program) -eq '.ps1') {
        $link.TargetPath = $PowerShellExe
        $link.Arguments = Get-ScriptArguments $Program
        $link.WindowStyle = 7   # minimized: no console flash
    } else {
        $link.TargetPath = $Program
        $link.Arguments = ''
    }
    $link.WorkingDirectory = Split-Path -Parent $Program
    if (Test-Path -LiteralPath $script:IconPath) { $link.IconLocation = "$($script:IconPath),0" }
    $link.Save()
    [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($shell)
}

# Write the enabled autostart value and shortcuts; -RemoveDisabled also deletes the others
function Update-Integration([string]$Program, [switch]$RemoveDisabled) {
    try {
        Save-IconFile
        $runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
        if ($script:Cfg.AutoStart) {
            if ([System.IO.Path]::GetExtension($Program) -eq '.ps1') {
                $command = '"{0}" {1}' -f $PowerShellExe, (Get-ScriptArguments $Program)
            } else {
                $command = '"{0}"' -f $Program
            }
            if (-not (Test-Path $runKey)) { $null = New-Item -Path $runKey -Force }
            $null = New-ItemProperty -Path $runKey -Name $RunValueName -Value $command -PropertyType String -Force -ErrorAction Stop
        } elseif ($RemoveDisabled) {
            Remove-ItemProperty -Path $runKey -Name $RunValueName -ErrorAction SilentlyContinue
        }

        $links = @(
            @{ On = $script:Cfg.StartMenuShortcut; Path = Join-Path ([Environment]::GetFolderPath('Programs')) "$StartMenuName.lnk" }
            @{ On = $script:Cfg.DesktopShortcut; Path = Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) "$DesktopName.lnk" }
        )
        foreach ($link in $links) {
            if ($link.On) { Set-Shortcut $link.Path $Program }
            elseif ($RemoveDisabled -and (Test-Path -LiteralPath $link.Path)) { Remove-Item -LiteralPath $link.Path -Force -ErrorAction Stop }
        }
    } catch {
        [void](Show-Msg (T 'action_failed' $_.Exception.Message) -Warn)
    }
}

# ---------------------------------------------------------------- First launch and install
function Test-RiskyFolder([string]$Folder) {
    try { $full = [System.IO.Path]::GetFullPath($Folder).TrimEnd('\') } catch { return $true }
    $under = { param($root) $root -and ($full -eq $root.TrimEnd('\') -or $full.StartsWith($root.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) }

    foreach ($safe in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramW6432, $env:ProgramData)) {
        if (& $under $safe) { return $false }
    }
    if ($full -eq [System.IO.Path]::GetPathRoot($full + '\').TrimEnd('\')) { return $true }
    if ((& $under $env:SystemRoot) -or (& $under ([System.IO.Path]::GetTempPath()))) { return $true }

    $exact = @('UserProfile', 'DesktopDirectory', 'MyDocuments', 'MyPictures', 'MyVideos', 'MyMusic') |
        ForEach-Object { [Environment]::GetFolderPath($_) }
    $exact += Join-Path $env:USERPROFILE 'Downloads'
    foreach ($path in $exact) {
        if ($path -and $full -eq $path.TrimEnd('\')) { return $true }
    }
    if (Test-Path -LiteralPath $full) {
        $others = @(Get-ChildItem -LiteralPath $full -File -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -ne $SelfPath })
        if ($others.Count -ge 5) { return $true }
    }
    return $false
}

# Copy the program, prepare its data, apply the options and start it. Returns $true on success.
function Install-App([string]$Folder, [bool]$DeleteOld, [string]$Lang) {
    try {
        $Folder = [System.IO.Path]::GetFullPath($Folder)
        [void][System.IO.Directory]::CreateDirectory($Folder)
        $target = Join-Path $Folder ($AppName + [System.IO.Path]::GetExtension($SelfPath))
        if ($target -ne $SelfPath) {
            if ((Test-Path -LiteralPath $target) -and -not (Show-Msg (T 'exists_confirm') -YesNo)) { return $false }
            Copy-Item -LiteralPath $SelfPath -Destination $target -Force -ErrorAction Stop
            if ((Get-Sha256 $target) -ne (Get-Sha256 $SelfPath)) { throw (T 'upd_bad_hash') }
        }
        Set-DataDir $Folder
        Initialize-DataFiles
        $script:CanSave = $true
        Use-Language $Lang
        Save-Config
        $script:Remote.SyncedVersion = $Version
        Save-RemoteList
        Update-Integration -Program $target -RemoveDisabled
        if ($DeleteOld -and $target -ne $SelfPath) {
            $info = @{ Path = $SelfPath; Hash = (Get-Sha256 $SelfPath) }
            Write-TextFile $script:CleanupPath ($info | ConvertTo-Json)
        }
        Start-App -Path $target
        return $true
    } catch {
        $script:CanSave = $false
        Set-DataDir (Split-Path -Parent $SelfPath)
        [void](Show-Msg (T 'install_failed' $_.Exception.Message) -Warn)
        return $false
    }
}

# Switch to a language, downloading it first if needed (stays in English on failure)
function Use-Language([string]$Code) {
    Import-Resources
    if (-not $script:Languages.Contains($Code)) {
        if (Install-Resources 'lang' @($Code)) { Import-Resources }
    }
    if ($script:Languages.Contains($Code)) { $script:Cfg.Lang = $Code }
    else { [void](Show-Msg (T 'dl_failed' $Code) -Warn) }
}

# Returns @{ Result = 'stay' | 'installed' | 'cancel'; Lang }. The installer is always in English.
function Show-FirstLaunch {
    $current = Split-Path -Parent $SelfPath
    $default = $current
    if (Test-RiskyFolder $current) { $default = Join-Path $env:USERPROFILE $AppName }
    $script:Cfg.Lang = 'en'
    Set-Theme
    $null = Update-RemoteList   # offline: only English is offered

    $choices = Get-Choices 'lang' $script:Languages
    $lang = [System.Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName
    if (-not $choices.Contains($lang)) { $lang = 'en' }
    $state = @{ Result = 'cancel'; Lang = $lang; Boxes = @{} }

    $form = New-BaseForm "$AppName - $(T 'first_title')" 480 420
    [void](New-Label $form (T 'first_intro') 16 12 448 40)
    [void](New-Label $form (T 'first_folder') 16 56 448)
    $state.Text = New-TextBox $form $default 16 80 336
    [void](New-Btn $form (T 'browse') 360 78 104 28 {
        $picker = New-Object System.Windows.Forms.FolderBrowserDialog
        $picker.SelectedPath = $state.Text.Text
        if ($picker.ShowDialog() -eq 'OK') { $state.Text.Text = $picker.SelectedPath }
        $picker.Dispose()
    })
    $state.Warning = New-Label $form (T 'risky_warning') 16 108 448 36
    $state.Warning.ForeColor = $script:Pal.Warning
    $state.Warning.Visible = Test-RiskyFolder $default
    $state.Text.Add_TextChanged({ $state.Warning.Visible = Test-RiskyFolder $this.Text })

    [void](New-Label $form (T 'lbl_language') 16 150 140)
    $state.Combo = New-Combo $form $choices $lang 160 147 200

    $options = @(
        @{ Key = 'AutoStart'; Text = T 'opt_autostart' }
        @{ Key = 'StartMenuShortcut'; Text = T 'opt_startmenu' }
        @{ Key = 'DesktopShortcut'; Text = T 'opt_desktop' }
        @{ Key = 'MinToTray'; Text = T 'opt_tray' }
    )
    $y = 184
    foreach ($option in $options) {
        $state.Boxes[$option.Key] = New-Check $form $option.Text 16 $y 448 $script:Cfg[$option.Key]
        $y += 28
    }
    $state.Delete = New-Check $form (T 'opt_delete_old') 16 $y 448 $false

    # Copy the window values into the state and the config
    $state.Read = {
        $state.Folder = $state.Text.Text.Trim()
        $state.DeleteOld = $state.Delete.Checked
        $state.Lang = $state.Combo.Tag[$state.Combo.SelectedIndex]
        foreach ($key in $state.Boxes.Keys) { $script:Cfg[$key] = $state.Boxes[$key].Checked }
    }

    [void](New-Btn $form (T 'btn_install') 16 364 220 40 {
        & $state.Read
        if (-not $state.Folder) { return }
        if ((Test-RiskyFolder $state.Folder) -and -not (Show-Msg (T 'risky_confirm') -YesNo -Warn)) { return }
        if (Install-App $state.Folder $state.DeleteOld $state.Lang) {
            $state.Result = 'installed'
            $this.FindForm().Close()
        }
    } -Primary)
    [void](New-Btn $form (T 'btn_stay') 244 364 220 40 {
        & $state.Read
        $state.Result = 'stay'
        $this.FindForm().Close()
    })
    Show-Dialog $form
    $form.Dispose()
    return @{ Result = $state.Result; Lang = $state.Lang }
}

# Delete the old file left by the installer (a few retries, only if unchanged)
function Start-Cleanup {
    if (-not (Test-Path -LiteralPath $script:CleanupPath)) { return }
    try { $info = Read-Json $script:CleanupPath } catch { $info = $null }
    $valid = $info -and $info.Path -and $info.Hash -and
        (@('.ps1', '.exe') -contains [System.IO.Path]::GetExtension([string]$info.Path)) -and
        ([string]$info.Path -ne $SelfPath)
    if (-not $valid) { Remove-Item -LiteralPath $script:CleanupPath -Force -ErrorAction SilentlyContinue; return }

    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 2000
    $timer.Tag = @{ Path = [string]$info.Path; Hash = [string]$info.Hash; Tries = 0 }
    $timer.Add_Tick({
        $job = $this.Tag
        $job.Tries++
        $done = $false
        try {
            if (-not (Test-Path -LiteralPath $job.Path)) { $done = $true }
            elseif ((Get-Sha256 $job.Path) -ne $job.Hash) { $done = $true }   # changed: keep it
            else { Remove-Item -LiteralPath $job.Path -Force -ErrorAction Stop; $done = $true }
        } catch { }
        if ($done -or $job.Tries -ge 8) {
            $this.Stop(); $this.Dispose()
            Remove-Item -LiteralPath $script:CleanupPath -Force -ErrorAction SilentlyContinue
        }
    })
    $timer.Start()
}

# ---------------------------------------------------------------- Updates
$script:Check = $null   # pending check: @{ Task; Client; Silent; Timer }

function New-HttpClient([int]$TimeoutSeconds) {
    Import-LazyAssembly 'System.Net.Http'
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor [System.Net.SecurityProtocolType]::Tls12
    $client = New-Object System.Net.Http.HttpClient
    $client.Timeout = [TimeSpan]::FromSeconds($TimeoutSeconds)
    $client.DefaultRequestHeaders.Add('User-Agent', $AppName)
    return $client
}

function ConvertTo-Version([string]$Text) {
    if ($Text -notmatch '^\s*[vV]?(\d+)\.(\d+)\.(\d+)\s*$') { return $null }
    New-Object System.Version([int]$Matches[1], [int]$Matches[2], [int]$Matches[3])
}

# Asynchronous check of the latest GitHub release
function Start-UpdateCheck([switch]$Silent) {
    if ($script:Check) {
        if (-not $Silent) { $script:Check.Silent = $false }
        return
    }
    try {
        $client = New-HttpClient 10
        $task = $client.GetStringAsync("https://api.github.com/repos/$GithubOwner/$GithubRepo/releases/latest")
    } catch {
        if (-not $Silent) { [void](Show-Msg (T 'upd_error' $_.Exception.Message) -Warn) }
        return
    }
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 250
    $script:Check = @{ Task = $task; Client = $client; Silent = [bool]$Silent; Timer = $timer }
    $timer.Add_Tick({ if ($script:Check -and $script:Check.Task.IsCompleted) { Complete-UpdateCheck } })
    $timer.Start()
}

function Complete-UpdateCheck {
    $check = $script:Check
    $script:Check = $null
    $check.Timer.Stop(); $check.Timer.Dispose()
    try {
        $release = $check.Task.GetAwaiter().GetResult() | ConvertFrom-Json
        $latest = ConvertTo-Version $release.tag_name
        if (-not $latest) { throw "Invalid tag: $($release.tag_name)" }
        if ($latest -gt (ConvertTo-Version $Version)) {
            if ($script:MainForm -and -not $script:MainForm.Visible) { Restore-MainWindow }
            if (Show-Msg (T 'upd_ask' "$latest") -YesNo) { Install-Update $release }
        } elseif (-not $check.Silent) {
            [void](Show-Msg (T 'upd_latest'))
        }
    } catch {
        if (-not $check.Silent) { [void](Show-Msg (T 'upd_error' $_.Exception.Message) -Warn) }
    } finally {
        $check.Client.Dispose()
    }
}

# Small waiting window until an async task ends, then returns its result
function Wait-Task($Task, [string]$Text) {
    $script:WaitTask = $Task
    $form = New-BaseForm $AppName 360 80
    $form.ControlBox = $false
    [void](New-Label $form $Text 16 28 328)
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 200
    $timer.Tag = $form
    $timer.Add_Tick({ if ($script:WaitTask.IsCompleted) { $this.Stop(); $this.Tag.Close() } })
    $form.Add_FormClosing({ if (-not $script:WaitTask.IsCompleted) { $_.Cancel = $true } })
    $timer.Start()
    Show-Dialog $form
    $timer.Dispose()
    $form.Dispose()
    return , ($Task.GetAwaiter().GetResult())   # keep byte[] as one object
}

# Release asset with this exact name; only GitHub links are accepted
function Get-AssetUrl($Release, [string]$Name) {
    $asset = @($Release.assets) | Where-Object { $_.name -ceq $Name } | Select-Object -First 1
    if (-not $asset) { return $null }
    $url = [string]$asset.browser_download_url
    if (-not $url.StartsWith('https://github.com/', [StringComparison]::OrdinalIgnoreCase)) { throw (T 'upd_bad_link') }
    return $url
}

# Throws when the downloaded program is not usable
function Test-Download([string]$Path) {
    if ([System.IO.Path]::GetExtension($SelfPath) -eq '.ps1') {
        $tokens = $null; $errors = $null
        $code = [System.IO.File]::ReadAllText($Path, $Utf8)
        $null = [System.Management.Automation.Language.Parser]::ParseInput($code, [ref]$tokens, [ref]$errors)
        if (-not $code.Trim() -or $errors.Count -gt 0) { throw (T 'upd_bad_file') }
    } else {
        $bytes = [System.IO.File]::ReadAllBytes($Path)
        if ($bytes.Length -lt 2 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) { throw (T 'upd_bad_file') }
    }
}

# Exe: a hidden helper waits for this process to exit, swaps the files and restarts
function Start-SwapHelper([string]$NewFile, [string]$BackupFile) {
    $q = { param($s) "'" + [System.Management.Automation.Language.CodeGeneration]::EscapeSingleQuotedStringContent($s) + "'" }
    $helper = @"
Wait-Process -Id $PID -Timeout 60 -ErrorAction SilentlyContinue
`$swapped = `$false
for (`$i = 0; `$i -lt 30 -and -not `$swapped; `$i++) {
    try { [System.IO.File]::Replace($(& $q $NewFile), $(& $q $SelfPath), $(& $q $BackupFile)); `$swapped = `$true }
    catch { Start-Sleep -Milliseconds 500 }
}
if (`$swapped) { Start-Process -FilePath $(& $q $SelfPath) -ArgumentList '-Updated' }
else { Start-Process -FilePath $(& $q $SelfPath) }
"@
    $encoded = [Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes($helper))
    Start-Process -FilePath $PowerShellExe -ArgumentList "-NoProfile -WindowStyle Hidden -EncodedCommand $encoded" -WindowStyle Hidden
}

function Install-Update($Release) {
    $client = $null
    $newFile = "$SelfPath.new"
    try {
        $assetName = $AppName + [System.IO.Path]::GetExtension($SelfPath)
        $url = Get-AssetUrl $Release $assetName
        if (-not $url) { throw (T 'upd_no_asset' $assetName) }
        $client = New-HttpClient 120
        $bytes = Wait-Task $client.GetByteArrayAsync($url) (T 'upd_downloading')
        [System.IO.File]::WriteAllBytes($newFile, $bytes)

        $hashUrl = Get-AssetUrl $Release "$assetName.sha256"
        if ($hashUrl) {
            $hashText = Wait-Task $client.GetStringAsync($hashUrl) (T 'upd_downloading')
            if ($hashText -notmatch '\b[0-9A-Fa-f]{64}\b' -or $Matches[0] -ne (Get-Sha256 $newFile)) { throw (T 'upd_bad_hash') }
        }
        Test-Download $newFile

        $backup = "$SelfPath.bak"
        if ($IsExe) {
            Start-SwapHelper $newFile $backup
        } else {
            [System.IO.File]::Replace($newFile, $SelfPath, $backup)
            Start-App -Path $SelfPath -AfterUpdate
        }
        Stop-App
    } catch {
        Remove-Item -LiteralPath $newFile -Force -ErrorAction SilentlyContinue
        [void](Show-Msg (T 'upd_failed' $_.Exception.Message) -Warn)
    } finally {
        if ($client) { $client.Dispose() }
    }
}

function Show-Updates {
    $form = New-BaseForm "$AppName - $(T 'updates')" 440 320
    [void](New-Label $form "$AppName v$Version" 16 12 408 30 -Title)
    [void](New-Label $form (T 'upd_author' $Author) 16 48 408)
    $link = New-Object System.Windows.Forms.LinkLabel
    $link.Text = $RepoUrl
    $link.LinkColor = $script:Pal.Text
    $link.ActiveLinkColor = $script:Pal.Accent
    $link.Add_LinkClicked({ Start-Process $RepoUrl })
    [void](Add-Control $form $link 16 72 408 22)
    if ($IsExe) { $kind = T 'upd_kind_exe' } else { $kind = T 'upd_kind_script' }
    [void](New-Label $form $kind 16 98 408 -Muted)
    [void](New-TextBox $form $SelfPath 16 124 272 -ReadOnly)
    [void](New-Btn $form (T 'open_folder') 296 122 128 28 { Open-ProgramFolder })
    $startup = New-Check $form (T 'upd_startup') 16 162 408 $script:Cfg.CheckUpdates
    $startup.Add_CheckedChanged({ $script:Cfg.CheckUpdates = $this.Checked; Save-Config })
    [void](New-Btn $form (T 'upd_check') 16 202 200 36 { Start-UpdateCheck } -Primary)
    [void](New-Btn $form (T 'upd_manual') 224 202 200 36 { Start-Process "$RepoUrl/releases" })
    [void](New-CloseBtn $form $form 328 274)
    Show-Dialog $form
    $form.Dispose()
}

# ---------------------------------------------------------------- Settings
function Show-Settings {
    $form = New-BaseForm "$AppName - $(T 'settings_title')" 440 412
    $ui = @{ Reopen = $false }

    # Zone 1: language and theme
    $zone = New-Zone $form 12 12 416 82
    [void](New-Label $zone (T 'lbl_language') 12 15 140)
    $langCombo = New-Combo $zone (Get-Choices 'lang' $script:Languages) $script:Cfg.Lang 160 12 204
    [void](New-Label $zone (T 'lbl_theme') 12 49 140)
    $themeCombo = New-Combo $zone (Get-Choices 'themes' $script:Themes) $script:Cfg.Theme 160 46 204
    $langCombo.Add_SelectedIndexChanged({
        Use-Language $this.Tag[$this.SelectedIndex]
        Save-Config; $ui.Reopen = $true; $this.FindForm().Close()
    })
    $themeCombo.Add_SelectedIndexChanged({
        $code = $this.Tag[$this.SelectedIndex]
        if (-not $script:Themes.Contains($code)) {
            if (Install-Resources 'themes' @($code)) { Import-Resources }
        }
        if ($script:Themes.Contains($code)) { $script:Cfg.Theme = $code }
        else { [void](Show-Msg (T 'dl_failed' $code) -Warn) }
        Save-Config; $ui.Reopen = $true; $this.FindForm().Close()
    })
    $refresh = New-Btn $zone ([string][char]0xE72C) 374 26 30 30 {
        Sync-Resources -ShowErrors
        Import-Resources   # also picks up files added by hand
        if (-not $script:Languages.Contains($script:Cfg.Lang)) { $script:Cfg.Lang = 'en' }
        if (-not $script:Themes.Contains($script:Cfg.Theme)) { $script:Cfg.Theme = 'dark' }
        $ui.Reopen = $true; $this.FindForm().Close()
    }
    $refresh.Font = New-Object System.Drawing.Font('Segoe MDL2 Assets', 10)
    $tip = New-Object System.Windows.Forms.ToolTip
    $tip.SetToolTip($refresh, (T 'refresh'))

    # Zone 2: big buttons (add your own sub-windows here)
    $zone = New-Zone $form 12 104 416 68
    [void](New-Btn $zone (T 'sub_window') 12 12 192 44 { [void](Show-Msg (T 'sub_message')) })
    [void](New-Btn $zone (T 'open_folder') 212 12 192 44 { Open-ProgramFolder })

    # Zone 3: options
    $zone = New-Zone $form 12 182 416 172
    $rows = @(
        @{ Key = 'AutoStart'; Text = T 'opt_autostart' }
        @{ Key = 'StartMenuShortcut'; Text = T 'opt_startmenu' }
        @{ Key = 'DesktopShortcut'; Text = T 'opt_desktop' }
        @{ Key = 'MinToTray'; Text = T 'opt_tray' }
        @{ Key = 'MinimizeWindow'; Text = T 'opt_minimize' }
        @{ Key = 'CloseAfterStart'; Text = T 'opt_close_after' }
    )
    $y = 8
    foreach ($row in $rows) {
        $box = New-Check $zone $row.Text 12 $y 392 $script:Cfg[$row.Key]
        $box.Tag = $row.Key
        $ui[$row.Key] = $box
        $y += 26
        $box.Add_CheckedChanged({
            $key = [string]$this.Tag
            $script:Cfg[$key] = $this.Checked
            Save-Config
            if (@('AutoStart', 'StartMenuShortcut', 'DesktopShortcut') -contains $key) {
                Update-Integration -Program $SelfPath -RemoveDisabled
            }
            if ($key -eq 'MinToTray') {
                $ui.MinimizeWindow.Enabled = -not $this.Checked
                if ($script:Tray) { $script:Tray.Visible = $this.Checked }
            }
        })
    }
    $ui.MinimizeWindow.Enabled = -not $script:Cfg.MinToTray

    # Zone 4: footer
    [void](New-Label $form "$AppName v$Version" 12 375 204 -Muted)
    [void](New-Btn $form (T 'updates') 220 370 108 30 { Show-Updates })
    [void](New-CloseBtn $form $form 332 370)

    Show-Dialog $form
    $tip.Dispose()
    $form.Dispose()
    TrimMemory
    if ($ui.Reopen -and $script:MainForm) {   # apply language / theme: reopen the windows
        $script:Reopen = $true
        $script:ReopenSettings = $true
        $script:MainForm.Close()
    }
}

# ---------------------------------------------------------------- Main window plumbing
function Restore-MainWindow {
    $script:MainForm.Show()
    $script:MainForm.WindowState = 'Normal'
    $script:MainForm.Activate()
    [void][TemplateNative]::SetForegroundWindow($script:MainForm.Handle)
    Set-TimerPace $false
}

function New-TrayIcon {
    $menu = New-Object System.Windows.Forms.ContextMenuStrip
    $show = $menu.Items.Add((T 'tray_show'))
    $show.Add_Click({ Restore-MainWindow })
    $quit = $menu.Items.Add((T 'tray_quit'))
    $quit.Add_Click({ Stop-App })
    $tray = New-Object System.Windows.Forms.NotifyIcon
    $tray.Icon = $script:TrayIcon
    $tray.Text = $AppName.Substring(0, [math]::Min(63, $AppName.Length))
    $tray.ContextMenuStrip = $menu
    $tray.Add_DoubleClick({ Restore-MainWindow })
    $tray.Visible = $script:Cfg.MinToTray
    return $tray
}

# Call this when your main action has started: close, else tray, else minimize
function Invoke-AfterStart {
    if ($script:Cfg.CloseAfterStart) { Stop-App }
    elseif ($script:Cfg.MinToTray -or $script:Cfg.MinimizeWindow) { $script:MainForm.WindowState = 'Minimized' }
}

# Actions done once, when the first main window is shown
function Invoke-Startup {
    foreach ($warning in $script:IconWarnings) { [void](Show-Msg $warning -Warn) }
    if ($Updated) { [void](Show-Msg (T 'upd_done' $Version)) }
    Start-Cleanup
    Start-Delayed 4000 { TrimMemory }
    if ($script:Cfg.CheckUpdates -and -not $Updated) { Start-UpdateCheck -Silent }
}

# Show the main window until it closes; reopens after a language or theme change
function Start-MainLoop {
    $script:StartupDone = $false
    do {
        $script:Reopen = $false
        Set-Theme
        $script:MainForm = New-MainWindow
        $script:Tray = New-TrayIcon
        $script:MainForm.Add_Resize({
            if ($this.WindowState -eq 'Minimized') {
                if ($script:Cfg.MinToTray) { $this.Hide() }
                Set-TimerPace $true
                TrimMemory
            } else {
                Set-TimerPace $false
            }
        })
        $script:MainForm.Add_Shown({
            if (-not $script:StartupDone) {
                $script:StartupDone = $true
                Invoke-Startup
            } elseif ($script:ReopenSettings) {
                $script:ReopenSettings = $false
                Show-Settings
            }
        })
        [System.Windows.Forms.Application]::Run($script:MainForm)
        $script:Tray.Visible = $false
        $script:Tray.Dispose()
        $script:MainForm.Dispose()
        $script:MainForm = $null
    } while ($script:Reopen)
    if ($script:Check) { $script:Check.Timer.Stop(); $script:Check.Client.Dispose(); $script:Check = $null }
    foreach ($timer in $script:AppTimers) { $timer.Stop(); $timer.Dispose() }
    $script:AppTimers.Clear()
}

# ---------------------------------------------------------------- Startup
function Start-Framework {
    $script:NeedRestore = [bool]$Relaunched -and -not $IsExe
    $script:MainForm = $null
    $script:Tray = $null
    $script:ReopenSettings = $false

    Set-DataDir (Split-Path -Parent $SelfPath)
    $firstLaunch = -not $IsIse -and -not $Updated -and -not (Test-Path -LiteralPath $script:ConfigPath)
    $script:CanSave = -not $firstLaunch

    if (-not $firstLaunch) { try { Initialize-DataFiles } catch { } }   # read-only folder: built-ins
    Import-Resources
    Import-RemoteList
    Import-Config
    Set-Theme
    Import-Icons

    if ($firstLaunch) {
        $choice = Show-FirstLaunch
        if ($choice.Result -ne 'stay') { return }
        $script:CanSave = $true
        try { Initialize-DataFiles } catch { [void](Show-Msg (T 'action_failed' $_.Exception.Message) -Warn) }
        Use-Language $choice.Lang
        Set-Theme
        Import-Icons
        Save-Config
        $script:Remote.SyncedVersion = $Version
        Save-RemoteList
        Update-Integration -Program $SelfPath -RemoveDisabled
    } else {
        if (-not (Test-Path -LiteralPath $script:ConfigPath)) { Save-Config }
        Save-IconFile
        if (-not $IsIse) { Update-Integration -Program $SelfPath }   # follow a moved file
        # New program version: update the downloaded files (retried next start on failure)
        if ($script:Remote.SyncedVersion -ne $Version) {
            if (@(Get-DownloadedCodes 'lang' $BuiltinLang) + @(Get-DownloadedCodes 'themes' $BuiltinTheme)) {
                Sync-Resources
                Import-Resources
                Set-Theme
            } else {
                $script:Remote.SyncedVersion = $Version
                Save-RemoteList
            }
        }
    }
    Start-MainLoop
}


# ######################################################################
#                          YOUR APP STARTS HERE
#  Replace New-MainWindow with your own window. It must return the form.
#  Available: New-Label, New-Btn, New-Check, New-TextBox, New-Combo,
#  New-Zone, New-CloseBtn, Show-Msg, T, $script:Cfg, $script:Pal,
#  Save-Config, Invoke-AfterStart, Register-AppTimer, TrimMemory.
#  New text: add the key to the English block above and to lang\*.json in the repo.
# ######################################################################
function New-MainWindow {
    $form = New-BaseForm $AppName 440 230
    [void](New-Label $form (T 'app_title') 16 14 408 32 -Title)
    [void](New-Label $form (T 'lorem1') 16 56 408 34)
    [void](New-Label $form (T 'lorem2') 16 92 408 34 -Muted)
    [void](New-Label $form (T 'lorem3') 16 128 408 34 -Muted)
    [void](New-Btn $form (T 'run') 16 174 200 40 {
        [void](Show-Msg (T 'run_message'))
        Invoke-AfterStart
    } -Primary)
    [void](New-Btn $form (T 'settings') 224 174 200 40 { Show-Settings })
    return $form
}

Start-Framework
