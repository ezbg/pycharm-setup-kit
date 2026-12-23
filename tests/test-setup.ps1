# Lance setup-pycharm.ps1 sur une fausse configuration, sans toucher a la vraie.
#   pwsh -NoProfile -File tests/test-setup.ps1
$ErrorActionPreference = "Stop"
$script = Join-Path (Split-Path $PSScriptRoot) "setup-pycharm.ps1"
$root = Join-Path ([IO.Path]::GetTempPath()) "setup-kit-$([guid]::NewGuid())"
$savedAppData = $env:APPDATA; $savedProfile = $env:USERPROFILE
$env:APPDATA = Join-Path $root "appdata"
$env:USERPROFILE = Join-Path $root "profil"
New-Item -ItemType Directory $env:APPDATA, $env:USERPROFILE | Out-Null

$ram = 16GB
function Get-Process { }   # ne ferme pas le vrai PyCharm
function Get-CimInstance { [pscustomobject]@{ TotalPhysicalMemory = $ram } }

$failures = 0
function Check([string]$label, $condition) {
    if ($condition) { Write-Host "ok    $label" } else { Write-Host "ECHEC $label"; $script:failures++ }
}
function Snapshot {
    (Get-ChildItem $env:APPDATA -Recurse -File | Sort-Object FullName |
        ForEach-Object { "$($_.FullName) $((Get-FileHash $_.FullName).Hash)" }) -join "`n"
}
function Backups { @(Get-ChildItem $env:USERPROFILE -Directory | Sort-Object Name) }

try {
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($script, [ref]$null, [ref]$errors)
    Check "syntaxe" ($errors.Count -eq 0)

    & $script 6>$null
    Check "sans PyCharm : rien n'est cree" ((Backups).Count -eq 0)

    $old = Join-Path $env:APPDATA "JetBrains/PyCharm2026.2"
    $new = Join-Path $env:APPDATA "JetBrains/PyCharm2025.1"
    New-Item -ItemType Directory "$old/options", $new | Out-Null
    [IO.File]::WriteAllText("$old/options/ui.lnf.xml", '<application><component name="UISettings"><option name="EDITOR_TAB_LIMIT" value="30" /><option name="KEEP" value="x" /></component></application>')
    [IO.File]::WriteAllText("$old/disabled_plugins.txt", "mon.plugin")
    [IO.File]::WriteAllText("$old/pycharm64.exe.vmoptions", "-Xmx9999m")
    $original = Snapshot

    & $script 6>$null
    $first = Snapshot
    $ui = [xml](Get-Content "$old/options/ui.lnf.xml" -Raw)
    $value = { param($doc, $name) $doc.SelectSingleNode("//option[@name='$name']").GetAttribute("value") }
    Check "mode compact" ((& $value $ui "UI_DENSITY") -eq "COMPACT")
    Check "apercu au simple clic dans ui.lnf.xml" ((& $value $ui "OPEN_IN_PREVIEW_TAB_IF_POSSIBLE") -eq "true")
    Check "reglage existant remplace" ((& $value $ui "EDITOR_TAB_LIMIT") -eq "15")
    Check "autre reglage conserve" ((& $value $ui "KEEP") -eq "x")
    foreach ($dir in $old, $new) {
        $keymap = [xml](Get-Content "$dir/keymaps/Visual Studio copy.xml" -Raw)
        $active = [xml](Get-Content "$dir/options/windows/keymap.xml" -Raw)
        Check "keymap actif ($(Split-Path $dir -Leaf))" ($active.SelectSingleNode("//active_keymap").GetAttribute("name") -eq $keymap.keymap.name)
        [void][xml](Get-Content "$dir/options/editor.xml" -Raw)
        [void][xml](Get-Content "$dir/options/terminal.xml" -Raw)
    }
    $disabled = @(Get-Content "$old/disabled_plugins.txt")
    Check "plugins desactives fusionnes" ($disabled.Count -eq 5 -and $disabled[0] -eq "mon.plugin")
    Check "4 Go avec 16 Go de RAM" ((Get-Content "$old/pycharm64.exe.vmoptions") -contains "-Xmx4096m")

    & $script 6>$null
    Check "second passage identique" ((Snapshot) -eq $first)
    Check "une sauvegarde par passage" ((Backups).Count -eq 2)

    & $script -Restaurer (Backups)[0].FullName 6>$null
    Check "retour a l'etat d'origine" ((Snapshot) -eq $original)
    & $script -Restaurer "$root/absent" 6>$null
    Check "sauvegarde introuvable : rien ne change" ((Snapshot) -eq $original)

    $ram = 8GB
    $env:USERPROFILE = Join-Path $root "fichier"
    [IO.File]::WriteAllText($env:USERPROFILE, "")
    & $script 6>$null
    Check "sauvegarde impossible : rien ne change" ((Snapshot) -eq $original)
    $env:USERPROFILE = Join-Path $root "profil"
    Invoke-Expression (Get-Content $script -Raw) 6>$null
    Check "via iex, 2560m avec 8 Go de RAM" ((Get-Content "$old/pycharm64.exe.vmoptions") -contains "-Xmx2560m")
} finally {
    $env:APPDATA = $savedAppData; $env:USERPROFILE = $savedProfile
    Remove-Item $root -Recurse -Force
}
if ($failures) { Write-Host "$failures echec(s)"; exit 1 }
Write-Host "Tout est bon."
