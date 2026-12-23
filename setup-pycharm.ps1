# ==========================================================
#  pycharm-setup-kit : profil VS Code + AZERTY + confort debutant
#
#  A lancer depuis un terminal Windows (PAS le terminal integre de PyCharm,
#  le script ferme PyCharm) :
#    Set-ExecutionPolicy -Scope Process Bypass -Force
#    .\setup-pycharm.ps1
#
#  Les fichiers modifies sont copies avant dans
#  %USERPROFILE%\pycharm-setup-kit-backup-<date>. Pour revenir en arriere :
#    .\setup-pycharm.ps1 -Restaurer "$env:USERPROFILE\pycharm-setup-kit-backup-<date>"
# ==========================================================
param([string]$Restaurer)

$jetbrainsDir = Join-Path $env:APPDATA "JetBrains"

# Tous les fichiers que ce script ecrit, dans chaque dossier PyCharm<version>
$managedFiles = @(
    "pycharm64.exe.vmoptions",
    "disabled_plugins.txt",
    "keymaps/Visual Studio copy.xml",
    "options/windows/keymap.xml",
    "options/terminal.xml",
    "options/ui.lnf.xml",
    "options/editor.xml"
)

if ($Restaurer -and -not (Test-Path -LiteralPath $Restaurer -PathType Container)) {
    Write-Host "Erreur : sauvegarde introuvable : $Restaurer" -ForegroundColor Red
    return
}

# Dans une sauvegarde, seuls les dossiers PyCharm<version> qu'elle contient sont concernes.
$source = if ($Restaurer) { $Restaurer } else { $jetbrainsDir }
$folders = @(Get-ChildItem -LiteralPath $source -Directory -Filter "PyCharm*" -ErrorAction SilentlyContinue)

if ($folders.Count -eq 0) {
    Write-Host "Erreur : Aucun dossier PyCharm trouve dans $source" -ForegroundColor Red
    if (-not $Restaurer) {
        Write-Host "Lance PyCharm une premiere fois pour qu'il cree son dossier de configuration, puis relance ce script." -ForegroundColor Yellow
    }
    return
}

Get-Process -Name "pycharm*" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2

if ($Restaurer) {
    foreach ($saved in $folders) {
        $target = Join-Path $jetbrainsDir $saved.Name
        foreach ($file in $managedFiles) {
            $from = Join-Path $saved.FullName $file
            $to = Join-Path $target $file
            if (Test-Path -LiteralPath $from) {
                New-Item -ItemType Directory -Path (Split-Path $to) -Force | Out-Null
                Copy-Item -LiteralPath $from -Destination $to -Force
            } elseif (Test-Path -LiteralPath $to) {
                # Absent de la sauvegarde : c'est ce script qui l'avait cree.
                Remove-Item -LiteralPath $to -Force
            }
        }
        Write-Host "[OK] Configuration restauree : $($saved.Name)" -ForegroundColor Green
    }
    return
}

# Sauvegarde avant toute modification. Si elle echoue, rien n'est modifie.
$backupRoot = Join-Path $env:USERPROFILE ("pycharm-setup-kit-backup-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
try {
    foreach ($dir in $folders) {
        $backupDir = Join-Path $backupRoot $dir.Name
        New-Item -ItemType Directory -Path $backupDir -Force -ErrorAction Stop | Out-Null
        foreach ($file in $managedFiles) {
            $from = Join-Path $dir.FullName $file
            if (Test-Path -LiteralPath $from) {
                $to = Join-Path $backupDir $file
                New-Item -ItemType Directory -Path (Split-Path $to) -Force -ErrorAction Stop | Out-Null
                Copy-Item -LiteralPath $from -Destination $to -Force -ErrorAction Stop
            }
        }
    }
} catch {
    Write-Host "Erreur : sauvegarde impossible, rien n'a ete modifie. $_" -ForegroundColor Red
    return
}
Write-Host "Sauvegarde de la configuration actuelle : $backupRoot" -ForegroundColor DarkGray

$utf8NoBom = New-Object System.Text.UTF8Encoding $false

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
    try { $doc.Save($writer) } finally { $writer.Close() }
}

foreach ($dir in $folders) {
    $keymapsDir = Join-Path $dir.FullName "keymaps"
    $optionsDir = Join-Path $dir.FullName "options"
    New-Item -ItemType Directory -Path $keymapsDir -Force | Out-Null
    # PyCharm range le choix du keymap dans un sous-dossier propre a l'OS.
    $keymapChoiceDir = Join-Path $optionsDir "windows"
    New-Item -ItemType Directory -Path $keymapChoiceDir -Force | Out-Null

    [System.IO.File]::WriteAllText((Join-Path $keymapsDir "Visual Studio copy.xml"), $keymapXml, $utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $keymapChoiceDir "keymap.xml"), $activeKeymapXml, $utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $dir.FullName "pycharm64.exe.vmoptions"), $vmOptions, $utf8NoBom)

    $disabledFile = Join-Path $dir.FullName "disabled_plugins.txt"
    # @(...) : une seule ligne lue serait une chaine, et + la collerait aux ID ajoutes.
    $existingDisabled = @(if (Test-Path $disabledFile) { Get-Content $disabledFile })
    $mergedDisabled = @($existingDisabled + $bloatPlugins) | Where-Object { $_ -ne "" } | Select-Object -Unique
    [System.IO.File]::WriteAllLines($disabledFile, [string[]]$mergedDisabled, $utf8NoBom)

    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "terminal.xml") -ComponentName "TerminalOptionsProvider" -OptionName "myOverrideIdeShortcuts" -OptionValue "false"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "ui.lnf.xml") -ComponentName "UISettings" -OptionName "UI_DENSITY" -OptionValue "COMPACT"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "ui.lnf.xml") -ComponentName "UISettings" -OptionName "SHOW_NAVIGATION_BAR" -OptionValue "false"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "ui.lnf.xml") -ComponentName "UISettings" -OptionName "EDITOR_TAB_LIMIT" -OptionValue "15"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "editor.xml") -ComponentName "EditorSettings" -OptionName "IS_WHEEL_FONTCHANGE_ENABLED" -OptionValue "true"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "editor.xml") -ComponentName "EditorSettings" -OptionName "SHOW_STICKY_LINES" -OptionValue "true"
    Set-JetBrainsOption -FilePath (Join-Path $optionsDir "ui.lnf.xml") -ComponentName "UISettings" -OptionName "OPEN_IN_PREVIEW_TAB_IF_POSSIBLE" -OptionValue "true"

    Write-Host "[OK] Profil VS Code applique dans : $($dir.Name) (RAM max : $xmx)" -ForegroundColor Green
}

Write-Host "`nTermine ! Relance PyCharm." -ForegroundColor Cyan
