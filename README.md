<div align="center">

<img src="https://capsule-render.vercel.app/api?type=rect&color=0E2238&height=180&text=Automatisation%20de%20tests&fontColor=F2F6FA&fontSize=46&fontAlignY=42&desc=Formulaire%20de%20contact%20et%20calculateur%20de%20taxes%2C%20en%20parall%C3%A8le%20sur%20Chrome%2C%20Edge%20et%20Firefox&descSize=17&descAlignY=66&descAlign=50" alt="Automatisation de tests : formulaire de contact et calculateur de taxes, en parallèle sur Chrome, Edge et Firefox" width="100%">

<br>

![Robot Framework](https://img.shields.io/badge/Robot_Framework-7.5.1-5B9CF5?style=flat-square&labelColor=0E2238&logo=robotframework&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.10+-A78BFA?style=flat-square&labelColor=0E2238&logo=python&logoColor=white)
![Selenium](https://img.shields.io/badge/Selenium-4.55.0-2DD4BF?style=flat-square&labelColor=0E2238&logo=selenium&logoColor=white)
![Navigateurs](https://img.shields.io/badge/Navigateurs-Chrome_|_Edge_|_Firefox-FB923C?style=flat-square&labelColor=0E2238)
![Tests](https://img.shields.io/badge/Tests-24_sc%C3%A9narios-4ADE80?style=flat-square&labelColor=0E2238)
![Plateforme](https://img.shields.io/badge/Plateforme-Windows-38BDF8?style=flat-square&labelColor=0E2238&logo=windows&logoColor=white)

</div>

Ce projet d’automatisation de tests utilise Robot Framework et SeleniumLibrary. Il a été réalisé dans le cadre du projet de fin d’études de l’AEC en assurance qualité logiciel au Collège de Bois-de-Boulogne.

Il valide le formulaire de contact et la création d’un ticket de test, ainsi que le calculateur de taxes. L’approche est celle des tests boîte noire : des scénarios nominaux et alternatifs sont alimentés par des fichiers CSV avec DataDriver, puis exécutés en parallèle sur Chrome, Edge et Firefox.

> [!IMPORTANT]
> **Le site testé n’est pas inclus dans ce dépôt.** Les tests s’exécutent contre une copie du site de CTL Alpax démarrée localement à `http://localhost:8085/`. Sans ce site, les tests échouent. Ce dépôt est donc destiné à être exécuté dans l’environnement du projet, ou avec une adresse de site fournie : voir [Changer l’adresse du site](#changer-ladresse-du-site).

> [!WARNING]
> **Un des scénarios crée un vrai ticket** sur un portail externe, une fois par navigateur. Lisez [Avertissements importants](#avertissements-importants) avant de lancer l’ensemble des tests.

## Sommaire

- [En bref](#en-bref)
- [Architecture](#architecture)
- [Périmètre testé](#périmètre-testé)
- [Structure du projet](#structure-du-projet)
- [Prérequis](#prérequis)
- [Installation sous Windows](#installation-sous-windows)
- [Exécution](#exécution)
- [Résultats](#résultats)
- [Avertissements importants](#avertissements-importants)
- [Dépannage](#dépannage)
- [Contexte académique](#contexte-académique)

## En bref

| | |
|---|---|
| **Objectif** | Valider le formulaire de contact (consentement, validation du courriel, envoi d’un ticket de test) et le calculateur de taxes. |
| **Approche** | Tests boîte noire, scénarios nominaux et alternatifs, pilotés par les données (data-driven). |
| **Données** | Deux fichiers CSV : chaque ligne devient un cas de test grâce à DataDriver. |
| **Navigateurs** | Chrome, Microsoft Edge et Firefox, lancés en parallèle avec Pabot. |
| **Volume** | 8 scénarios par navigateur, 24 tests au total. |
| **Rapports** | Un rapport par navigateur et un rapport global fusionné. |

## Architecture

Les fichiers CSV alimentent les suites de tests. Celles-ci appellent des mots-clés partagés, qui pilotent le navigateur avec SeleniumLibrary, Selenium et Selenium Manager.

```mermaid
flowchart LR
    subgraph D["Données"]
        CSV1["EPW1_consentement_contact.csv<br/>4 cas"]
        CSV2["F09_taxes_100_dollars.csv<br/>4 cas"]
    end
    subgraph S["Suites de tests (tests/)"]
        DD["DataDriver<br/>1 ligne du CSV = 1 cas de test"]
        T1["EPW1_consentement_contact.robot"]
        T2["F09_taxes_calculateur.robot"]
    end
    subgraph K["Mots-clés (resources/)"]
        K2["scenario_keywords.resource<br/>consentement, taxes"]
        K1["common.robot<br/>navigateur, capture d’échec"]
    end
    subgraph P["Pilotage"]
        SL["SeleniumLibrary 6.9.0"] --> SE["Selenium 4.55.0"] --> SM["Selenium Manager<br/>navigateurs et pilotes"]
    end
    subgraph B["Navigateurs"]
        CH["Chrome"]
        ED["Microsoft Edge"]
        FF["Firefox"]
    end
    SITE["Site testé<br/>localhost:8085, non inclus"]
    PORTAIL["Portail de tickets externe<br/>crée un vrai ticket"]
    RES["results/<br/>output.xml, log.html, report.html"]

    CSV1 --> DD
    CSV2 --> DD
    DD --> T1
    DD --> T2
    T1 --> K2
    T2 --> K2
    K2 --> K1
    K1 --> SL
    SM --> B
    B --> SITE
    B -.-> PORTAIL
    S -.->|produit| RES

    classDef donnees fill:#FCE9B8,stroke:#F2B134,color:#3B2A00
    classDef suites fill:#D6E6FD,stroke:#5B9CF5,color:#0B2A55
    classDef motscles fill:#CDF5EF,stroke:#2DD4BF,color:#06403A
    classDef pilotage fill:#E6DEFC,stroke:#A78BFA,color:#2A1A5E
    classDef cibles fill:#FFE2CC,stroke:#FB923C,color:#5A2400
    classDef sortie fill:#E3E8EE,stroke:#94A3B8,color:#1E293B
    classDef alerte fill:#FFF1CC,stroke:#F5A524,color:#4A3000
    class CSV1,CSV2 donnees
    class DD,T1,T2 suites
    class K1,K2 motscles
    class SL,SE,SM pilotage
    class CH,ED,FF,SITE cibles
    class RES sortie
    class PORTAIL alerte
    style D fill:transparent,stroke:#F2B134,stroke-width:2px
    style S fill:transparent,stroke:#5B9CF5,stroke-width:2px
    style K fill:transparent,stroke:#2DD4BF,stroke-width:2px
    style P fill:transparent,stroke:#A78BFA,stroke-width:2px
    style B fill:transparent,stroke:#FB923C,stroke-width:2px
```

### Technologies

| Technologie | Version ou exigence | Rôle |
|---|---|---|
| Python | 3.10 ou plus récent | Langage d’exécution |
| Robot Framework | 7.5.1 | Moteur de tests |
| SeleniumLibrary | 6.9.0 | Mots-clés de pilotage du navigateur |
| Selenium | 4.55.0 | Automatisation des navigateurs |
| DataDriver | 1.12.0 | Un cas de test par ligne de CSV |
| Pabot | 5.2.2 | Exécution parallèle |

Selenium Manager est fourni par Selenium et sert à résoudre les navigateurs et leurs pilotes. Chrome, Microsoft Edge et Firefox sont sélectionnés au lancement; leurs versions ne sont pas figées par le projet.

### Exécution en parallèle

Le lanceur prépare d’abord les navigateurs, puis démarre un processus Pabot par navigateur. Chaque navigateur écrit dans son propre dossier de résultats, sans conflit d’écriture. Les trois sorties sont fusionnées à la fin dans un rapport global.

```mermaid
flowchart LR
    A["run_tests.ps1<br/>lanceur Windows"] --> B["preparer_navigateurs.py<br/>navigateurs et pilotes"]
    B --> P1["Pabot, 2 processus<br/>config/chrome.args"]
    B --> P2["Pabot, 2 processus<br/>config/edge.args"]
    B --> P3["Pabot, 2 processus<br/>config/firefox.args"]
    P1 --> R1["results/chrome<br/>8 tests"]
    P2 --> R2["results/edge<br/>8 tests"]
    P3 --> R3["results/firefox<br/>8 tests"]
    R1 --> F["rebot<br/>fusion des trois sorties"]
    R2 --> F
    R3 --> F
    F --> G["results/rapport_global<br/>24 tests"]

    classDef lancement fill:#D3EEFC,stroke:#38BDF8,color:#05324A
    classDef outil fill:#E6DEFC,stroke:#A78BFA,color:#2A1A5E
    classDef pabot fill:#D6E6FD,stroke:#5B9CF5,color:#0B2A55
    classDef sortie fill:#E3E8EE,stroke:#94A3B8,color:#1E293B
    classDef final fill:#D5F5E0,stroke:#4ADE80,color:#06381C
    class A,F lancement
    class B outil
    class P1,P2,P3 pabot
    class R1,R2,R3 sortie
    class G final
```

Le code de sortie du lanceur est non nul dès qu’un test échoue dans l’un des trois navigateurs.

## Périmètre testé

Les deux suites utilisent DataDriver : chaque ligne de leur fichier CSV devient un cas de test.

### Formulaire de contact : `EPW1_consentement_contact`

Fichier de données : `data/scenarios/EPW1_consentement_contact.csv`, quatre cas.

| Type | Scénario | Ce qui est vérifié | Ticket réel |
|---|---|---|---|
| 🟢 Nominal | Soumission désactivée sans consentement | La case de consentement est décochée, le bouton d’envoi est désactivé et aucune alerte n’est affichée. | Non |
| 🟢 Nominal | Consentement et envoi du ticket de test | Le consentement, le préremplissage des champs et la confirmation de soumission. | **Oui** |
| 🟠 Alternatif | Validation des données courriel | Le rejet d’un courriel invalide et d’un champ courriel vide. | Non |
| 🟠 Alternatif | Retrait du consentement | Retirer le consentement désactive de nouveau le bouton d’envoi. | Non |

### Calculateur de taxes : `F09_taxes_calculateur`

Fichier de données : `data/scenarios/F09_taxes_100_dollars.csv`, quatre cas.

| Type | Scénario | Ce qui est vérifié |
|---|---|---|
| 🟢 Nominal | Dépense de 100 dollars | Les taxes et le total calculés pour 100,00. |
| 🟢 Nominal | Saisie sans décimales | Le résultat pour la saisie entière `100`. |
| 🟠 Alternatif | Montant nul | Les taxes et le total sont nuls. |
| 🟠 Alternatif | Montant minimal | Le calcul pour un cent. |

Chaque test ouvre et ferme son propre navigateur. Les deux suites ne reposent pas sur l’ordre d’exécution ni sur un fichier qu’un autre test modifierait.

## Structure du projet

Les pastilles de couleur indiquent le rôle de chaque élément : 🔵 suites de tests, 🟢 mots-clés, 🟡 données, 🟠 lancement et configuration, 🟣 outils et dépendances, ⚪ dépôt et éléments générés.

```text
Automatisation_Robot/
├── 🔵 tests/                          # suites de tests
│   ├── EPW1_consentement_contact.robot
│   └── F09_taxes_calculateur.robot
├── 🟢 resources/                      # mots-clés partagés
│   ├── common.robot
│   └── scenario_keywords.resource
├── 🟡 data/
│   └── scenarios/                     # jeux de données CSV (UTF-8)
│       ├── EPW1_consentement_contact.csv
│       └── F09_taxes_100_dollars.csv
├── 🟠 config/                         # un fichier d’arguments par navigateur
│   ├── chrome.args
│   ├── edge.args
│   └── firefox.args
├── 🟣 scripts/
│   └── preparer_navigateurs.py        # prépare navigateurs et pilotes
├── 🟠 run_tests.ps1                   # lanceur Windows
├── 🟠 run_tests.sh                    # lanceur Bash (non validé de bout en bout)
├── 🟣 requirements.txt                # dépendances aux versions exactes
├── ⚪ .gitignore
├── ⚪ .gitattributes
├── ⚪ .vscode/
│   └── settings.json
├── ⚪ README.md
└── ⚪ results/                        # créé automatiquement, ignoré par Git
```

| Élément | Rôle |
|---|---|
| `tests/` | Définitions des deux suites. |
| `resources/` | Configuration commune du navigateur et mots-clés des scénarios. |
| `data/scenarios/` | Jeux de données CSV encodés en UTF-8. |
| `config/` | Associe chaque navigateur à sa variable et à son dossier de résultats. |
| `scripts/preparer_navigateurs.py` | Utilise Selenium Manager pour préparer les navigateurs et pilotes dans le cache Selenium, sans modifier les navigateurs système. |
| `run_tests.ps1` | Lanceur Windows. `run_tests.sh` est l’équivalent pour les environnements compatibles avec Bash. |
| `requirements.txt` | Épingle les dépendances directes du projet. |
| `results/` | Rapports, journaux et captures produits. Non versionné. |
| `.vscode/settings.json` | Réglage d’environnement Python pour VS Code. |

Les dossiers `.venv/`, `pabot_results/`, `resultats/` et les caches Python et RobotCode sont locaux ou générés : ils sont ignorés par Git.

Le projet ne contient pas le site testé. Celui-ci doit être fourni séparément et accessible, par défaut, à `http://localhost:8085/`. La page du calculateur est configurée sous `/calculateur/` et la page de contact sous `/contact.html`.

## Prérequis

| Prérequis | Détail |
|---|---|
| Système | Windows 10 ou Windows 11. |
| Python | 3.10 ou plus récent, accessible avec le lanceur `py`. |
| Git | Pour cloner le dépôt. |
| Site testé | Démarré localement à `http://localhost:8085/`. |
| Connexion Internet | Pour installer les dépendances et, si nécessaire, télécharger les navigateurs ou pilotes gérés par Selenium Manager. |
| Navigateurs | Pour l’exécution sur les trois navigateurs, Chrome, Microsoft Edge et Firefox doivent être disponibles. Sur Windows, Edge doit déjà être installé : Selenium Manager ne l’installe pas dans son cache sans droits administrateur. |

Les lanceurs Windows n’installent et ne modifient aucun navigateur système. L’exécution sur Windows est celle documentée en détail ici. Le script Bash est présent, mais son fonctionnement sur Linux ou macOS n’est pas validé dans ce dépôt (seule l’exécution Windows a été testée de bout en bout).

## Installation sous Windows

**1. Cloner le dépôt.** Saisissez l’URL HTTPS de clonage fournie par GitHub (bouton vert « Code ») : la commande clone le dépôt dans un dossier local nommé `Automatisation_Robot`.

```powershell
$urlDepot = Read-Host "Saisir l’URL HTTPS de clonage du dépôt GitHub"
git clone $urlDepot .\Automatisation_Robot
Set-Location .\Automatisation_Robot
```

**2. Créer et activer l’environnement virtuel, puis installer les dépendances.**

```powershell
py -3 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

**3. Lancer le projet.** Si PowerShell bloque l’activation ou l’exécution du lanceur, autorisez les scripts uniquement dans la session courante :

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\run_tests.ps1
```

Le lanceur crée `.venv` et installe `requirements.txt` si l’environnement est absent ou si Pabot n’est pas disponible. Il prépare les navigateurs, puis lance chaque navigateur dans un processus Pabot distinct.

## Exécution

> [!NOTE]
> Les tests du formulaire peuvent créer un ticket réel. Lisez d’abord [Avertissements importants](#avertissements-importants).

### Les trois navigateurs en parallèle

Depuis la racine du projet :

```powershell
.\run_tests.ps1
```

### Un seul navigateur

```powershell
.\run_tests.ps1 -Navigateur chrome
.\run_tests.ps1 -Navigateur edge
.\run_tests.ps1 -Navigateur firefox
```

### Options du lanceur

| Commande | Effet |
|---|---|
| `.\run_tests.ps1` | Prépare les navigateurs et pilotes, puis lance les trois navigateurs. |
| `.\run_tests.ps1 -SansMiseAJour` | Ignore l’étape de préparation des navigateurs. |
| `.\run_tests.ps1 -Navigateur chrome -SansMiseAJour` | Un seul navigateur, sans préparation. |

L’option `-SansMiseAJour` ne garantit pas une exécution hors ligne : si Selenium Manager ne trouve pas les composants requis dans le cache, il peut encore avoir besoin d’Internet pour résoudre ou télécharger le navigateur ou le pilote.

<details>
<summary>Une seule suite</summary>

Après l’activation de `.venv`, ces commandes lancent une suite sur Chrome. Remplacez `BROWSER:chrome` par `BROWSER:edge` ou `BROWSER:firefox` pour sélectionner un autre navigateur :

```powershell
pabot --variable BROWSER:chrome --outputdir results/chrome --processes 2 --no-pabotlib tests\EPW1_consentement_contact.robot
pabot --variable BROWSER:chrome --outputdir results/chrome --processes 2 --no-pabotlib tests\F09_taxes_calculateur.robot
```

</details>

<details>
<summary>Mode headless</summary>

Le lanceur utilise le mode visible par défaut. Pour exécuter les deux suites en mode headless sur un navigateur, utilisez Pabot directement après activation de `.venv` :

```powershell
pabot --variable BROWSER:chrome --variable HEADLESS:True --outputdir results/chrome --processes 2 --no-pabotlib tests
```

Changez `BROWSER:chrome` en `BROWSER:edge` ou `BROWSER:firefox` au besoin. Le mode headless est configuré séparément pour Chrome et Edge (`--headless=new`) et pour Firefox (`-headless`).

</details>

### Changer l’adresse du site

L’adresse du site testé est lue dans la variable d’environnement `BASE_URL`; sans elle, la valeur par défaut est `http://localhost:8085/`. L’adresse doit se terminer par `/`.

```powershell
$env:BASE_URL = "http://localhost:8085/"
.\run_tests.ps1
```

Avec Pabot directement, la même valeur peut être passée par variable Robot : `--variable BASE_URL:http://localhost:8085/`.

## Résultats

Les résultats sont séparés par navigateur :

```text
results/chrome/
results/edge/
results/firefox/
results/rapport_global/
```

| Fichier | Contenu |
|---|---|
| `report.html` | Le bilan. |
| `log.html` | Le détail des étapes. |
| `output.xml` | Les résultats au format Robot Framework. |

Ces trois fichiers existent dans chaque dossier navigateur, et le rapport combiné se trouve dans `results/rapport_global/`. Les captures d’écran prises lors d’un échec se trouvent dans le dossier de résultats du navigateur concerné.

Pour analyser un échec, ouvrez le `log.html` du navigateur concerné, repérez le premier mot-clé en échec et consultez le message ainsi que la capture d’écran associée.

## Avertissements importants

Le scénario nominal de soumission du formulaire ouvre le portail externe et crée réellement un ticket. L’exécution complète des trois navigateurs crée donc un ticket par navigateur. Les tickets portent un sujet commençant par `[AUTO][chrome]`, `[AUTO][edge]` ou `[AUTO][firefox]`, suivi d’un horodatage.

> [!CAUTION]
> Ne lancez pas les tests en boucle ni sur un portail de production sans autorisation.

Les données saisies sont des données de test : vérifiez les règles du portail et supprimez ou fermez les tickets de test selon la procédure autorisée. Les autres cas du formulaire vérifient l’état du bouton ou le rejet des courriels et ne soumettent pas de ticket.

## Dépannage

<details>
<summary>L’environnement virtuel n’est pas activé</summary>

Depuis la racine du projet, activez `.venv` avant d’utiliser `python`, `pabot` ou `robot` :

```powershell
.\.venv\Scripts\Activate.ps1
```

</details>

<details>
<summary>PowerShell bloque les scripts (ExecutionPolicy)</summary>

Autorisez leur exécution pour la session en cours seulement :

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

</details>

<details>
<summary>Un navigateur ou son pilote est introuvable</summary>

Vérifiez que le navigateur demandé est installé et relancez la préparation avec une connexion Internet :

```powershell
python scripts\preparer_navigateurs.py
```

Sur Windows, Edge doit être préinstallé. Le projet ne modifie pas son installation système.

</details>

<details>
<summary>Il n’y a pas de connexion Internet</summary>

L’installation initiale des dépendances ou la résolution de composants absents du cache peut échouer. Rétablissez l’accès Internet, installez les dépendances, puis relancez la préparation :

```powershell
python -m pip install -r requirements.txt
python scripts\preparer_navigateurs.py
```

</details>

<details>
<summary>Les accents sont incorrects ou le CSV ne se charge pas</summary>

Conservez les fichiers CSV en UTF-8, avec le séparateur virgule et les valeurs contenant des virgules entre guillemets. Les suites déclarent explicitement `encoding=UTF-8` : n’enregistrez pas les CSV dans un autre encodage.

</details>

## Contexte académique

Ce projet a été réalisé dans le cadre d’un projet de fin d’études de l’AEC en assurance qualité logiciel au Collège de Bois-de-Boulogne.
