# pycharm-setup-kit

# PyCharm — Setup VS Code, Clavier AZERTY & Confort Débutant (Windows)

Configuration complète et automatisée pour transformer **PyCharm** (Windows) en un environnement Python ergonomique, fluide et proche de **VS Code**, tout en conservant les outils visuels natifs de JetBrains adaptés aux débutants.

## Ce que cette configuration apporte

* **Raccourcis VS Code adaptés au clavier AZERTY :** prise en charge native des touches AZERTY (`Ctrl + :` pour commenter, `Ctrl + ,` pour les paramètres) et du préfixe en deux temps **`Ctrl + K`** (`Ctrl + K` puis `Ctrl + C`, `Ctrl + U`, `Ctrl + F`, `W`, `Z`, `S`).
* **Interface épurée :** mode compact, barre de navigation masquée, ouverture des fichiers en aperçu au simple clic (*Preview Tab*), en-têtes de fonctions collés en haut au défilement (*Sticky Scroll*), zoom avec `Ctrl + Molette` et déblocage des raccourcis dans le terminal intégré.
* **Stabilité et fluidité (`vmoptions`) :** allocation de **4 Go de RAM** (`-Xmx4096m`, ou `2560m` sur les machines de 8 Go), optimisation du ramasse-miettes (`G1GC`) et conservation du moteur d'aperçu visuel pour lire les fichiers `.md` mis en page.
* **Démarrage allégé :** désactivation des modules lourds inutiles (*JetBrains Space*, *Qodana*, *Grazie*).
* **Interpréteur Python local par défaut :** exécution directe sur le Python installé sur la machine sans création systématique d'environnements virtuels.
* **Garde-fou Python sans surprise :** configuration de **Ruff** en mode analyse et formatage à la demande (sans suppression silencieuse d'imports à la sauvegarde).
* **Lecture directe des fichiers de données :** ouverture native des tableaux `.xlsx`, `.xls`, `.csv` et `.pdf` directement dans l'éditeur.

---

## Étape 1 — Exécuter le script de configuration automatique

> **Important :** lance ce script depuis un terminal Windows indépendant et **jamais** depuis le terminal intégré de PyCharm (la fermeture automatique de `pycharm64.exe` interromprait l'exécution du script).

1. Appuie sur **`Win + X`** et clique sur **Terminal** (ou **Windows PowerShell**).
2. Colle l'intégralité du bloc ci-dessous et appuie sur **`Entrée`** :

```powershell
& {
Get-Process -Name "pycharm*" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2

$jetbrainsDir = "$env:APPDATA\JetBrains"
$folders = Get-ChildItem -Path $jetbrainsDir -Directory -Filter "PyCharm*" -ErrorAction SilentlyContinue

if (-not $folders) {
    Write-Host "Erreur : Aucun dossier PyCharm trouve dans $jetbrainsDir" -ForegroundColor Red
    return
}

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
    $comp = $doc.DocumentElement.SelectNodes("component") | Where-Object { $_.GetAttribute("name") -eq $ComponentName } | Select-Object -First 1
    if (-not $comp) {
        $comp = $doc.CreateElement("component")
        $comp.SetAttribute("name", $ComponentName)
        $doc.DocumentElement.AppendChild($comp) | Out-Null
    }
    $opt = $comp.SelectNodes("option") | Where-Object { $_.GetAttribute("name") -eq $OptionName } | Select-Object -First 1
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

    # Copie de l'existant au premier passage seulement : relancer le script
    # ne doit ni ecraser ces copies, ni copier ses propres fichiers.
    $marker = Join-Path $dir.FullName "setup-kit.applique"
    $toBackup = @(
        (Join-Path $keymapsDir "Visual Studio copy.xml"),
        (Join-Path $keymapChoiceDir "keymap.xml"),
        (Join-Path $dir.FullName "pycharm64.exe.vmoptions"),
        (Join-Path $dir.FullName "disabled_plugins.txt"),
        (Join-Path $optionsDir "terminal.xml"),
        (Join-Path $optionsDir "ui.lnf.xml"),
        (Join-Path $optionsDir "editor.xml")
    )
    if (-not (Test-Path $marker)) {
        foreach ($file in $toBackup) {
            if (Test-Path $file) { Copy-Item -Path $file -Destination "$file.avant-setup" -Force }
        }
        New-Item -ItemType File -Path $marker | Out-Null
    }

    [System.IO.File]::WriteAllText((Join-Path $keymapsDir "Visual Studio copy.xml"), $keymapXml, $utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $keymapChoiceDir "keymap.xml"), $activeKeymapXml, $utf8NoBom)
    [System.IO.File]::WriteAllText((Join-Path $dir.FullName "pycharm64.exe.vmoptions"), $vmOptions, $utf8NoBom)

    $disabledFile = Join-Path $dir.FullName "disabled_plugins.txt"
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
}
```

Le bloc est entouré de `& { ... }` pour que PowerShell l'exécute d'un seul tenant : copie le en entier, première et dernière ligne comprises.

* **PyCharm doit avoir été lancé au moins une fois** : c'est ce premier lancement qui crée le dossier de configuration que le script modifie.
* **Revenir en arrière :** avant sa première modification, le script copie chaque fichier existant à côté de l'original avec l'extension `.avant-setup` (dans `%APPDATA%\JetBrains\PyCharm<version>`). Ferme PyCharm, supprime le fichier modifié et retire `.avant-setup` du nom de la copie.
* **Notification `Cannot find parent keymap "Visual Studio"` :** le profil hérite du keymap *Visual Studio*, fourni par un plugin JetBrains. S'il manque, clique sur l'action d'installation proposée ou installe **Visual Studio Keymap** depuis **Plugins → Marketplace**, puis redémarre PyCharm.

---

## Étape 2 — Définir l'interpréteur Python local par défaut

Pour que tous les futurs projets utilisent automatiquement le Python installé localement sur le PC (sans avoir à le reconfigurer à chaque ouverture) :

1. **Pour tous les futurs projets :**
   * Appuie sur **`Ctrl + Shift + P`**, tape **`Settings for New Projects`** et valide avec **`Entrée`**.
   * Va dans **Python → Interpreter**, sélectionne ton interpréteur local (ex. `C:\Python314\python.exe` via **Add Interpreter → Add Local Interpreter → Select existing**), puis clique sur **Apply** et **OK**.
2. **Pour un projet déjà existant (ou cloné avec un ancien dossier `.idea`) :**
   * Clique sur **`Custom environment`** (dans la bannière jaune en haut de l'éditeur) ou sur **`No interpreter`** (tout en bas à droite de la barre d'état).
   * Coche **Select existing**, choisis ton `python.exe` local et valide avec **OK**.

---

## Étape 3 — Activer les 3 réglages natifs dans PyCharm (`Ctrl + ,`)

1. **Ruff (analyse et formatage Python sans modification automatique) :**
   * Va dans **Python → Tools → External Tools** *(ou **Ruff**)* et bascule l'interrupteur sur **On** (clique sur **Install** si `ruff.exe` n'est pas encore installé).
   * **Coche uniquement :** `Inspections`, `Formatting` et `Sort imports when formatting`.
   * **Décoche :** `Import optimizer` et `Run code fixes on save` *(empêche PyCharm de supprimer un `import` fraîchement écrit lorsque tu appuies sur `Ctrl + S`)*.
2. **Minimap :**
   * Va dans **Editor → Minimap**, coche **Enable**, laisse **Right** et **Fill**, et coche **Show structure hover**.
3. **Aides à la lecture (Inlay Hints & Documentation) :**
   * Va dans **Editor → Inlay Hints → Code vision** et coche **Code author** (affiche le dernier contributeur Git au-dessus de chaque fonction).
   * Vérifie que **Parameter names** (*Inlay Hints*) et **Show quick documentation on hover** (*Editor → General*) sont actifs pour voir le nom des paramètres et la documentation des fonctions au survol.
   * Clique sur **Apply** puis **OK**.

---

## Étape 4 — Installer les plugins de confort (`Ctrl + ,` → Plugins → Marketplace)

Lance l'installation de toutes les extensions souhaitées **sans redémarrer entre chaque**, puis clique une seule fois sur **Restart IDE** à la fin :

### Lecteurs de fichiers et données
| Plugin | Rôle |
| :--- | :--- |
| **ExcelReader** | Ouvre les fichiers **`.xlsx`** et **`.xls`** directement dans un onglet tableur multi-feuilles (corrige l'erreur `No loader for ...xlsx`). |
| **Rainbow CSV** | Colore chaque colonne des fichiers **`.csv`** / **`.tsv`** et affiche le nom de la colonne au survol. |
| **PDF Viewer** | Affiche les fichiers **`.pdf`** dans un onglet côte à côte avec le code. |

> **Note sur les fichiers `.csv` :** au premier démarrage après l'installation d'*ExcelReader* et *Rainbow CSV*, PyCharm affiche une notification demandant quel plugin doit gérer `*.csv`. Clique sur **`Confirm reassign this pattern to file type 'CSV' from plugin 'Rainbow CSV'`** afin que *Rainbow CSV* gère les `.csv` et qu'*ExcelReader* gère les `.xlsx` / `.xls`.

### Confort visuel
| Plugin | Rôle |
| :--- | :--- |
| **VSCode Theme** | Applique la coloration syntaxique officielle *Dark+* de VS Code. |
| **Atom Material Icons** | Remplace les icônes de l'explorateur par des icônes colorées par extension (`.py`, `.json`, `.xlsx`, `.md`). |
| **Rainbow Brackets** | Colore chaque niveau de parenthèses, crochets et accolades imbriqués. |
| **Indent Rainbow** | Teinte discrètement chaque niveau d'indentation verticale. |

### Productivité débutant
| Plugin | Rôle |
| :--- | :--- |
| **Key Promoter X** | Affiche discrètement le raccourci clavier correspondant lorsqu'une action est faite à la souris. |
| **String Manipulation** | Menu rapide (`Alt + M`) pour convertir en `snake_case`, trier des lignes ou retirer les accents. |
| **GitToolBox** | Affiche en bout de ligne l'auteur et le message du dernier commit (*inline blame*). |

*(Les fichiers `.env` sont pris en charge nativement par PyCharm sans plugin supplémentaire).*

---

## Étape 5 — Mémo des raccourcis et réflexes essentiels (AZERTY)

### Navigation et interface
| Action | Raccourci |
| :--- | :--- |
| Palette de commandes | `Ctrl + Shift + P` ou `F1` |
| Rechercher et ouvrir un fichier | `Ctrl + P` |
| Afficher / masquer l'explorateur de projet | `Ctrl + B` |
| Afficher / masquer le terminal intégré | `Ctrl + J` |
| Ouvrir le panneau Git (Commit / Push) | `Ctrl + Shift + G` |
| Ouvrir les paramètres | `Ctrl + ,` |
| Fermer l'onglet actif / Rouvrir l'onglet fermé | `Ctrl + W` / `Ctrl + Shift + T` |
| Fermer tous les onglets | `Ctrl + K` puis `W` |
| Mode Zen (plein écran sans distractions) | `Ctrl + K` puis `Z` |

### Édition et exécution
| Action | Raccourci |
| :--- | :--- |
| Exécuter le script / Lancer le débogueur | `Ctrl + F5` / `F5` *(penser à `Fn + Échap` sur clavier compact si `F5` déclenche la recherche)* |
| Commenter / décommenter la ligne | `Ctrl + :` (ou `Ctrl + K` puis `Ctrl + C` / `Ctrl + U`) |
| Supprimer la ligne courante | `Ctrl + Shift + K` |
| Dupliquer la ligne vers le bas | `Shift + Alt + Bas` |
| Déplacer la ligne vers le haut / bas | `Alt + Haut` / `Alt + Bas` |
| Sélectionner l'occurrence suivante / toutes | `Ctrl + D` / `Ctrl + Shift + L` |
| Formater le code proprement (Ruff) | `Shift + Alt + F` (ou `Ctrl + K` puis `Ctrl + F`) |
| Renommer une variable dans tout le projet | `F2` |
| Aller à la définition d'une fonction | `F12` |
| Activer / désactiver le retour à la ligne auto | `Alt + Z` |

### Réflexes spéciaux PyCharm
| Besoin | Action |
| :--- | :--- |
| **Corriger une erreur soulignée** | Placer le curseur sur le mot souligné et appuyer sur **`Alt + Entrée`** |
| **Tester 3 lignes sans relancer tout le script** | Surligner les lignes et appuyer sur **`Alt + Shift + E`** (console interactive) |
| **Restaurer une version sans avoir fait de commit** | Clic droit sur le fichier → **Local History → Show History** |
| **Installer une bibliothèque Python sans commande** | Onglet **Python Packages** (barre latérale) → rechercher le module → **Install** |

---

## Étape 6 — Synchronisation Cloud (optionnel)

Une fois l'installation terminée, ouvre **`Ctrl + ,` → Settings Sync** et connecte ton compte JetBrains (gratuit avec une adresse étudiante). Tous tes raccourcis, réglages visuels et plugins seront sauvegardés automatiquement si tu installes PyCharm sur un autre ordinateur.
