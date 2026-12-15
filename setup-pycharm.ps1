# ==========================================================
#  pycharm-setup-kit : profil VS Code + AZERTY + confort debutant
#
#  A lancer depuis un terminal Windows (PAS le terminal integre de PyCharm,
#  le script ferme PyCharm) :
#    Set-ExecutionPolicy -Scope Process Bypass -Force
#    .\setup-pycharm.ps1
#
#  La configuration existante est sauvegardee dans
#  %USERPROFILE%\pycharm-setup-kit-backup-<date> avant modification.
# ==========================================================

Get-Process -Name "pycharm*" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2

$jetbrainsDir = "$env:APPDATA\JetBrains"

# Sauvegarde de la config actuelle avant toute modification
$backupRoot = Join-Path $env:USERPROFILE ("pycharm-setup-kit-backup-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
$folders = Get-ChildItem -Path $jetbrainsDir -Directory -Filter "PyCharm*" -ErrorAction SilentlyContinue

if (-not $folders) {
    Write-Host "Erreur : Aucun dossier PyCharm trouve dans $jetbrainsDir" -ForegroundColor Red
    Write-Host "Lance PyCharm une premiere fois pour qu'il cree son dossier de configuration, puis relance ce script." -ForegroundColor Yellow
    return
}

$utf8NoBom = New-Object System.Text.UTF8Encoding $false

foreach ($f in $folders) {
    Copy-Item -Path $f.FullName -Destination (Join-Path $backupRoot $f.Name) -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Host "Sauvegarde de la configuration actuelle : $backupRoot" -ForegroundColor DarkGray

$ramGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
$xmx = if ($ramGB -ge 12) { "4096m" } else { "2560m" }

$vmOptions = @"
-Xms512m
-Xmx$xmx
-XX:ReservedCodeCacheSize=512m
-XX:+UseG1GC
-XX:SoftRefLRUPolicyMSPerMB=50
-Dsun.io.useCanonCaches=false
"@

$keymapXml = @'
<keymap version="1" name="Visual Studio copy" parent="Visual Studio">
  <action id="Pause" />
  <action id="EditorCutLineEnd" />
  <action id="CheckinFiles" />
  <action id="ShowSettings">
    <keyboard-shortcut first-keystroke="ctrl COMMA" />
    <keyboard-shortcut first-keystroke="ctrl alt s" />
  </action>
  <action id="GotoAction">
    <keyboard-shortcut first-keystroke="shift ctrl p" />
    <keyboard-shortcut first-keystroke="F1" />
  </action>
  <action id="GotoFile">
    <keyboard-shortcut first-keystroke="ctrl p" />
  </action>
  <action id="ActivateProjectToolWindow">
    <keyboard-shortcut first-keystroke="ctrl b" />
  </action>
  <action id="ActivateTerminalToolWindow">
    <keyboard-shortcut first-keystroke="ctrl j" />
  </action>
  <action id="ActivateCommitToolWindow">
    <keyboard-shortcut first-keystroke="shift ctrl g" />
  </action>
  <action id="CommentByLineComment">
    <keyboard-shortcut first-keystroke="ctrl COLON" />
    <keyboard-shortcut first-keystroke="ctrl k" second-keystroke="ctrl c" />
    <keyboard-shortcut first-keystroke="ctrl k" second-keystroke="ctrl u" />
  </action>
  <action id="SelectNextOccurrence">
    <keyboard-shortcut first-keystroke="ctrl d" />
  </action>
  <action id="SelectAllOccurrences">
    <keyboard-shortcut first-keystroke="shift ctrl l" />
  </action>
  <action id="EditorDeleteLine">
    <keyboard-shortcut first-keystroke="shift ctrl k" />
  </action>
  <action id="EditorDuplicate">
    <keyboard-shortcut first-keystroke="shift alt DOWN" />
  </action>
  <action id="MoveLineUp">
    <keyboard-shortcut first-keystroke="alt UP" />
  </action>
  <action id="MoveLineDown">
    <keyboard-shortcut first-keystroke="alt DOWN" />
  </action>
  <action id="EditorStartNewLine">
    <keyboard-shortcut first-keystroke="ctrl ENTER" />
  </action>
  <action id="EditorStartNewLineBefore">
    <keyboard-shortcut first-keystroke="shift ctrl ENTER" />
  </action>
  <action id="ReformatCode">
    <keyboard-shortcut first-keystroke="shift alt f" />
    <keyboard-shortcut first-keystroke="ctrl k" second-keystroke="ctrl f" />
  </action>
  <action id="RenameElement">
    <keyboard-shortcut first-keystroke="F2" />
  </action>
  <action id="GotoDeclaration">
    <keyboard-shortcut first-keystroke="F12" />
  </action>
  <action id="QuickImplementations">
    <keyboard-shortcut first-keystroke="alt F12" />
  </action>
  <action id="Find">
    <keyboard-shortcut first-keystroke="ctrl f" />
  </action>
  <action id="Replace">
    <keyboard-shortcut first-keystroke="ctrl h" />
  </action>
  <action id="FindInPath">
    <keyboard-shortcut first-keystroke="shift ctrl f" />
  </action>
  <action id="ReplaceInPath">
    <keyboard-shortcut first-keystroke="shift ctrl h" />
  </action>
  <action id="CloseContent">
    <keyboard-shortcut first-keystroke="ctrl w" />
  </action>
  <action id="CloseAllEditors">
    <keyboard-shortcut first-keystroke="ctrl k" second-keystroke="w" />
  </action>
  <action id="ReopenClosedTab">
    <keyboard-shortcut first-keystroke="shift ctrl t" />
  </action>
  <action id="ToggleZenMode">
    <keyboard-shortcut first-keystroke="ctrl k" second-keystroke="z" />
  </action>
  <action id="SaveAll">
    <keyboard-shortcut first-keystroke="ctrl k" second-keystroke="s" />
  </action>
  <action id="EditorToggleUseSoftWraps">
    <keyboard-shortcut first-keystroke="alt z" />
  </action>
  <action id="Back">
    <keyboard-shortcut first-keystroke="alt LEFT" />
  </action>
  <action id="Forward">
    <keyboard-shortcut first-keystroke="alt RIGHT" />
  </action>
  <action id="RunClass">
    <keyboard-shortcut first-keystroke="ctrl F5" />
  </action>
  <action id="DebugClass">
    <keyboard-shortcut first-keystroke="F5" />
  </action>
</keymap>
'@

$activeKeymapXml = @'
<application>
  <component name="KeymapManager">
    <active_keymap name="Visual Studio copy" />
  </component>
</application>
'@

$bloatPlugins = @(
    "com.jetbrains.space",
    "org.jetbrains.qodana",
    "tanvd.grazi",
    "com.intellij.grazie.pro"
)

function Set-JetBrainsOption {
    param(
        [string]$FilePath,
        [string]$ComponentName,
        [string]$OptionName,
        [string]$OptionValue
    )
    [xml]$doc = $null
    if (Test-Path $FilePath) {
        try {
            $doc = [xml](Get-Content -Path $FilePath -Raw -Encoding UTF8)
        } catch {
            $doc = $null
        }
    }
    if (-not $doc -or -not $doc.DocumentElement -or $doc.DocumentElement.Name -ne "application") {
        $doc = [xml]"<application></application>"
    }
    # DocumentElement + XPath : $doc.application renvoie une chaine (et pas un noeud) quand
    # <application> est vide, ce qui faisait planter AppendChild sur un fichier neuf.
    $root = $doc.DocumentElement
    $comp = $root.SelectSingleNode("component[@name='$ComponentName']")
    if (-not $comp) {
        $comp = $doc.CreateElement("component")
        $comp.SetAttribute("name", $ComponentName)
        $root.AppendChild($comp) | Out-Null
    }
    $opt = $comp.SelectSingleNode("option[@name='$OptionName']")
    if ($opt) {
        $opt.SetAttribute("value", $OptionValue)
    } else {
        $opt = $doc.CreateElement("option")
        $opt.SetAttribute("name", $OptionName)
        $opt.SetAttribute("value", $OptionValue)
        $comp.AppendChild($opt) | Out-Null
    }
    $settings = New-Object System.Xml.XmlWriterSettings
    $settings.Indent = $true
    $settings.Encoding = $utf8NoBom
    $writer = [System.Xml.XmlWriter]::Create($FilePath, $settings)
    $doc.Save($writer)
    $writer.Close()
}

foreach ($dir in $folders) {
    $keymapsDir = Join-Path $dir.FullName "keymaps"
    $optionsDir = Join-Path $dir.FullName "options"
    New-Item -ItemType Directory -Path $keymapsDir -Force | Out-Null
    New-Item -ItemType Directory -Path $optionsDir -Force | Out-Null

    [System.IO.File]::WriteAllText((Join-Path $keymapsDir "Visual Studio copy.xml"), $keymapXml,$utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $optionsDir "keymap.xml"), $activeKeymapXml,$utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $dir.FullName "pycharm64.exe.vmoptions"), $vmOptions,$utf8NoBom)

    $disabledFile = Join-Path $dir.FullName "disabled_plugins.txt"
    $existingDisabled = if (Test-Path $disabledFile) { Get-Content $disabledFile } else { @() }
    $mergedDisabled = ($existingDisabled + $bloatPlugins) | Where-Object {$_ -ne "" } | Select-Object -Unique
    [System.IO.File]::WriteAllLines($disabledFile, $mergedDisabled,$utf8NoBom)

    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "terminal.xml") -ComponentName "TerminalOptionsProvider" -OptionName "myOverrideIdeShortcuts" -OptionValue "false"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "ui.lnf.xml") -ComponentName "UISettings" -OptionName "COMPACT_MODE" -OptionValue "true"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "ui.lnf.xml") -ComponentName "UISettings" -OptionName "SHOW_NAVIGATION_BAR" -OptionValue "false"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "ui.lnf.xml") -ComponentName "UISettings" -OptionName "EDITOR_TAB_LIMIT" -OptionValue "15"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "editor.xml") -ComponentName "EditorSettings" -OptionName "IS_WHEEL_FONTCHANGE_ENABLED" -OptionValue "true"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "editor.xml") -ComponentName "EditorSettings" -OptionName "SHOW_STICKY_LINES" -OptionValue "true"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "editor.xml") -ComponentName "EditorSettings" -OptionName "OPEN_IN_PREVIEW_TAB_IF_POSSIBLE" -OptionValue "true"

    Write-Host "[OK] Profil VS Code applique dans : $($dir.Name) (RAM max :$xmx)" -ForegroundColor Green
}

Write-Host "`nTermine ! Relance PyCharm." -ForegroundColor Cyan
