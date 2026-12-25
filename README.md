<div align="center">
  <picture><source media="(max-width: 600px)" srcset="assets/readme/banner-mobile.svg"><img src="assets/readme/banner.svg" alt="PyCharm Setup Kit: PyCharm réglé comme VS Code, pour clavier AZERTY" width="100%"></picture>
</div>

<br>

<p align="center">
  <picture><img src="assets/readme/step-1.svg" alt="1. Ouvre un terminal, Win + X, hors de PyCharm" width="260"></picture>
  <picture><img src="assets/readme/step-2.svg" alt="2. Lance le script, Sauvegarde automatique" width="260"></picture>
  <picture><img src="assets/readme/step-3.svg" alt="3. Relance PyCharm, C’est prêt" width="260"></picture>
</p>

<p align="center">
  <picture><img src="assets/readme/preview.svg" alt="Aperçu animé: PyCharm Setup Kit" width="440"></picture>
</p>

## Installation

PyCharm doit avoir été **lancé au moins une fois** sur ce PC. Le script marche sous Windows et **ferme PyCharm** : enregistre ton travail avant, et n’utilise pas son terminal intégré.

1. Télécharge le script et lis ce qu’il fait :

```powershell
Invoke-WebRequest -UseBasicParsing https://raw.githubusercontent.com/ezbg/pycharm-setup-kit/main/setup-pycharm.ps1 -OutFile setup-pycharm.ps1
notepad setup-pycharm.ps1
```

2. Lance le dans le même terminal :

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\setup-pycharm.ps1
```

## Ce que ça change

- **Raccourcis VS Code en AZERTY**, comme `Ctrl + :` pour commenter.
- **Interface épurée** : mode compact, aperçu au simple clic, zoom à la molette.
- **PyCharm plus fluide** : 4 Go de RAM, ou 2,5 Go si ton PC en a moins de 12, et modules lourds désactivés.
- **Python local par défaut**, sans environnement virtuel créé à chaque projet.
- **Ruff à la demande**, sans import supprimé à la sauvegarde.

## Raccourcis utiles

| Action | Raccourci |
| --- | --- |
| Lancer le script | `Ctrl + F5` |
| Commenter la ligne | `Ctrl + :` |
| Ouvrir un fichier | `Ctrl + P` |
| Palette de commandes | `Ctrl + Shift + P` |
| Terminal | `Ctrl + J` |
| Corriger une erreur soulignée | `Alt + Entrée` |

## Revenir en arrière

Chaque passage crée une sauvegarde. La plus ancienne contient ta configuration d’origine :

```powershell
.\setup-pycharm.ps1 -Restaurer "$env:USERPROFILE\pycharm-setup-kit-backup-<date>"
```

## Aller plus loin

<details>
<summary><b>Tout ce que le script modifie</b></summary>
<br>

* **Raccourcis VS Code adaptés au clavier AZERTY :** prise en charge native des touches AZERTY (`Ctrl + :` pour commenter, `Ctrl + ,` pour les paramètres) et du préfixe en deux temps **`Ctrl + K`** (`Ctrl + K` puis `Ctrl + C`, `Ctrl + U`, `Ctrl + F`, `W`, `Z`, `S`).
* **Interface épurée :** mode compact, barre de navigation masquée, ouverture des fichiers en aperçu au simple clic (*Preview Tab*), en-têtes de fonctions collés en haut au défilement (*Sticky Scroll*), zoom avec `Ctrl + Molette` et déblocage des raccourcis dans le terminal intégré.
* **Stabilité et fluidité (`vmoptions`) :** allocation de **4 Go de RAM** (`-Xmx4096m`, ou `2560m` sur les machines de 8 Go), optimisation du ramasse-miettes (`G1GC`) et conservation du moteur d'aperçu visuel pour lire les fichiers `.md` mis en page.
* **Démarrage allégé :** désactivation des modules lourds inutiles (*JetBrains Space*, *Qodana*, *Grazie*).
* **Interpréteur Python local par défaut :** exécution directe sur le Python installé sur la machine sans création systématique d'environnements virtuels.
* **Garde-fou Python sans surprise :** configuration de **Ruff** en mode analyse et formatage à la demande (sans suppression silencieuse d'imports à la sauvegarde).
* **Lecture directe des fichiers de données :** ouverture native des tableaux `.xlsx`, `.xls`, `.csv` et `.pdf` directement dans l'éditeur.

</details>

<details>
<summary><b>Sauvegarde et restauration</b></summary>
<br>

Avant toute modification, le script copie les fichiers qu’il va changer dans `%USERPROFILE%\pycharm-setup-kit-backup-<date>`. Si la copie échoue, il s’arrête sans rien modifier.

Tu peux relancer le script : il met à jour les réglages sans les dupliquer. Pour restaurer, remplace `<date>` par celle du dossier voulu. Les fichiers sauvegardés sont remis en place, ceux que le script avait créés sont supprimés.

</details>

<details>
<summary><b>Choisir ton Python par défaut</b></summary>
<br>

Pour que tous les futurs projets utilisent automatiquement le Python installé localement sur le PC (sans avoir à le reconfigurer à chaque ouverture) :

1. **Pour tous les futurs projets :**
   * Appuie sur **`Ctrl + Shift + P`**, tape **`Settings for New Projects`** et valide avec **`Entrée`**.
   * Va dans **Python → Interpreter**, sélectionne ton interpréteur local (ex. `C:\Python314\python.exe` via **Add Interpreter → Add Local Interpreter → Select existing**), puis clique sur **Apply** et **OK**.
2. **Pour un projet déjà existant (ou cloné avec un ancien dossier `.idea`) :**
   * Clique sur **`Custom environment`** (dans la bannière jaune en haut de l'éditeur) ou sur **`No interpreter`** (tout en bas à droite de la barre d'état).
   * Coche **Select existing**, choisis ton `python.exe` local et valide avec **OK**.

</details>

<details>
<summary><b>Activer Ruff, la minimap et les aides</b></summary>
<br>

1. **Ruff (analyse et formatage Python sans modification automatique) :**
   * Va dans **Python → Tools → External Tools** *(ou **Ruff**)* et bascule l'interrupteur sur **On** (clique sur **Install** si `ruff.exe` n'est pas encore installé).
   * **Coche uniquement :** `Inspections`, `Formatting` et `Sort imports when formatting`.
   * **Décoche :** `Import optimizer` et `Run code fixes on save` *(empêche PyCharm de supprimer un `import` fraîchement écrit lorsque tu appuies sur `Ctrl + S`)*.
2. **Minimap :**
   * Va dans **Editor → Minimap**, coche **Enable**, laisse **Right** et **Fill**, et coche **Show structure hover**.
3. **Aides à la lecture (Inlay Hints & Documentation) :**
   * Va dans **Editor → Inlay Hints → Code vision** et coche **Code author** (affiche le dernier contributeur Git au-dessus de chaque fonction).
   * Vérifie que **Parameter names** (*Inlay Hints*) et **Show quick documentation on hover** (*Editor → General*) sont actifs pour voir le nom des paramètres et la documentation des fonctions au survol.
   * Clique sur **Apply** puis **OK**.

</details>

<details>
<summary><b>Installer les plugins de confort</b></summary>
<br>

Lance l'installation de toutes les extensions souhaitées **sans redémarrer entre chaque**, puis clique une seule fois sur **Restart IDE** à la fin :

### Lecteurs de fichiers et données
| Plugin | Rôle |
| :--- | :--- |
| **ExcelReader** | Ouvre les fichiers **`.xlsx`** et **`.xls`** directement dans un onglet tableur multi-feuilles (corrige l'erreur `No loader for ...xlsx`). |
| **Rainbow CSV** | Colore chaque colonne des fichiers **`.csv`** / **`.tsv`** et affiche le nom de la colonne au survol. |
| **PDF Viewer** | Affiche les fichiers **`.pdf`** dans un onglet côte à côte avec le code. |

> **Note sur les fichiers `.csv` :** au premier démarrage après l'installation d'*ExcelReader* et *Rainbow CSV*, PyCharm affiche une notification demandant quel plugin doit gérer `*.csv`. Clique sur **`Confirm reassign this pattern to file type 'CSV' from plugin 'Rainbow CSV'`** afin que *Rainbow CSV* gère les `.csv` et qu'*ExcelReader* gère les `.xlsx` / `.xls`.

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

</details>

<details>
<summary><b>Tous les raccourcis</b></summary>
<br>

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

</details>

<details>
<summary><b>Synchroniser tes réglages</b></summary>
<br>

Une fois l'installation terminée, ouvre **`Ctrl + ,` → Settings Sync** et connecte ton compte JetBrains (gratuit avec une adresse étudiante). Tous tes raccourcis, réglages visuels et plugins seront sauvegardés automatiquement si tu installes PyCharm sur un autre ordinateur.

</details>

<details>
<summary><b>Installer en une ligne</b></summary>
<br>

Cette commande exécute directement du code téléchargé, sans te laisser le lire. À réserver aux cas où tu fais confiance à ce dépôt :

```powershell
irm https://raw.githubusercontent.com/ezbg/pycharm-setup-kit/main/setup-pycharm.ps1 | iex
```

</details>

<details>
<summary><b>Message « Cannot find parent keymap »</b></summary>
<br>

Le profil hérite du keymap *Visual Studio*, fourni par un plugin JetBrains. S’il manque, clique sur l’action d’installation proposée ou installe **Visual Studio Keymap** depuis **Plugins > Marketplace**, puis redémarre PyCharm.

</details>

---

<div align="center">
  <sub>Un bug ou une idée ? <a href="https://github.com/ezbg/pycharm-setup-kit/issues">Ouvre une issue</a>.</sub>
</div>
