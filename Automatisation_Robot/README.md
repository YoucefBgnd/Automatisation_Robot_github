# Automatisation de tests — Robot Framework

Ce projet d’automatisation de tests utilise Robot Framework et SeleniumLibrary. Il a été réalisé dans le cadre du projet de fin d’études de l’AEC en assurance qualité logiciel au Collège de Bois-de-Boulogne.

Il vise à valider le formulaire de contact et la création d’un ticket de test, ainsi que le calculateur de taxes. L’approche est celle des tests boîte noire : des scénarios nominaux et alternatifs sont alimentés par des fichiers CSV avec DataDriver.

> **À lire d’abord — le site testé n’est pas inclus dans ce dépôt.**
> Les tests s’exécutent contre une copie du site de CTL Alpax démarrée localement à `http://localhost:8085/`. Sans ce site, les tests échouent. Ce dépôt est donc destiné à être exécuté dans l’environnement du projet (ou avec une adresse de site fournie, voir [Changer l’adresse du site](#changer-ladresse-du-site)). Les tests du formulaire de contact créent aussi un **vrai ticket** sur un portail externe (voir [Avertissements importants](#8-avertissements-importants)).

## 1. Technologies

| Technologie | Version ou exigence |
|---|---|
| Python | 3.10 ou plus récent |
| Robot Framework | 7.5.1 |
| SeleniumLibrary | 6.9.0 |
| Selenium | 4.55.0 |
| DataDriver | 1.12.0 |
| Pabot | 5.2.2 |

Selenium Manager est fourni par Selenium et sert à résoudre les navigateurs et leurs pilotes. Chrome, Microsoft Edge et Firefox sont sélectionnés au lancement; leurs versions ne sont pas figées par le projet.

## 2. Périmètre testé

Les deux suites utilisent DataDriver : chaque ligne de leur fichier CSV devient un cas de test.

### Formulaire de contact — `EPW1_consentement_contact`

Le fichier `data/scenarios/EPW1_consentement_contact.csv` décrit quatre cas :

- **Nominal — Soumission désactivée sans consentement :** vérifie que la case de consentement est décochée, que le bouton d’envoi est désactivé et qu’aucune alerte n’est affichée.
- **Nominal — Consentement et envoi du ticket de test :** vérifie le consentement, le préremplissage des champs et la confirmation de soumission. Ce scénario crée réellement un ticket sur le portail externe.
- **Alternatif — Validation des données courriel :** vérifie le rejet d’un courriel invalide et d’un champ courriel vide. Il ne soumet pas de ticket.
- **Alternatif — Retrait du consentement :** vérifie que retirer le consentement désactive le bouton d’envoi. Il ne soumet pas de ticket.

### Calculateur de taxes — `F09_taxes_calculateur`

Le fichier `data/scenarios/F09_taxes_100_dollars.csv` décrit quatre cas :

- **Nominal — Dépense de 100 dollars :** vérifie les taxes et le total calculés pour 100,00.
- **Nominal — Saisie sans décimales :** vérifie le résultat pour la saisie entière `100`.
- **Alternatif — Montant nul :** vérifie que taxes et total sont nuls.
- **Alternatif — Montant minimal :** vérifie le calcul pour un cent.

Chaque test ouvre et ferme son propre navigateur. Les deux suites ne reposent pas sur l’ordre d’exécution ni sur un fichier qu’un autre test modifierait.

## 3. Structure du projet

```text
Automatisation_Robot/
├── .gitattributes
├── .gitignore
├── .vscode/
│   └── settings.json
├── README.md
├── requirements.txt
├── run_tests.ps1
├── run_tests.sh
├── config/
│   ├── chrome.args
│   ├── edge.args
│   └── firefox.args
├── data/
│   └── scenarios/
│       ├── EPW1_consentement_contact.csv
│       └── F09_taxes_100_dollars.csv
├── resources/
│   ├── common.robot
│   └── scenario_keywords.resource
├── scripts/
│   └── preparer_navigateurs.py
├── tests/
│   ├── EPW1_consentement_contact.robot
│   └── F09_taxes_calculateur.robot
└── results/                  # créé automatiquement, ignoré par Git
```

- `tests/` contient les définitions des deux suites.
- `resources/` contient la configuration commune du navigateur et les mots-clés des scénarios.
- `data/scenarios/` contient les jeux de données CSV encodés en UTF-8.
- `config/` associe chaque navigateur à sa variable et à son dossier de résultats.
- `scripts/preparer_navigateurs.py` utilise Selenium Manager pour préparer les navigateurs et pilotes dans le cache Selenium, sans modifier les navigateurs système.
- `run_tests.ps1` est le lanceur Windows; `run_tests.sh` est l’équivalent pour les environnements compatibles avec Bash.
- `requirements.txt` épingle les dépendances directes du projet.
- `results/` contient les rapports, journaux et captures produits. Il n’est pas destiné à être versionné.
- `.venv/`, les caches Python/RobotCode, `pabot_results/` et `resultats/` sont des éléments locaux ou générés; ils sont ignorés par Git.
- `.vscode/settings.json` fournit un réglage d’environnement Python pour VS Code.

Le projet ne contient pas le site testé. Celui-ci doit être fourni séparément et accessible, par défaut, à `http://localhost:8085/`. La page du calculateur est configurée sous `/calculateur/` et la page de contact sous `/contact.html`. L’adresse exacte du dépôt GitHub n’est pas présente dans les fichiers du projet; utiliser l'URL de clonage fournie par son hébergeur.

## 4. Prérequis

- Windows 10 ou Windows 11.
- Python 3.10 ou plus récent, accessible avec le lanceur `py`.
- Git.
- Le site testé démarré localement à `http://localhost:8085/`.
- Une connexion Internet pour installer les dépendances et, si nécessaire, télécharger les navigateurs ou pilotes gérés par Selenium Manager.
- Pour l’exécution sur les trois navigateurs, Chrome, Microsoft Edge et Firefox doivent être disponibles. Sur Windows, Edge doit déjà être installé : Selenium Manager ne l’installe pas dans son cache sans droits administrateur.

Les lanceurs Windows n’installent et ne modifient aucun navigateur système. L’exécution sur Windows est celle documentée en détail ici. Le script Bash est présent, mais son fonctionnement sur Linux ou macOS n’est pas validé dans ce dépôt (seule l’exécution Windows a été testée de bout en bout).

## 5. Installation sous Windows

L’URL GitHub du dépôt n’est pas incluse dans les fichiers du projet. Saisir l’URL HTTPS fournie par l’hébergeur; la commande clone le dépôt dans un dossier local nommé `Automatisation_Robot` :

```powershell
$urlDepot = Read-Host "Saisir l’URL HTTPS de clonage du dépôt GitHub"
git clone $urlDepot .\Automatisation_Robot
Set-Location .\Automatisation_Robot
```

Créer et activer l’environnement virtuel, puis installer les dépendances :

```powershell
py -3 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

Si PowerShell bloque l’activation ou l’exécution du lanceur, autoriser les scripts uniquement dans la session courante, puis lancer le projet :

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\run_tests.ps1
```

Le lanceur crée `.venv` et installe `requirements.txt` si l’environnement est absent ou si Pabot n’est pas disponible. Il prépare les navigateurs, puis lance chaque navigateur dans un processus Pabot distinct.

## 6. Exécution

Les tests du formulaire peuvent créer un ticket réel. Lire d’abord la section [Avertissements importants](#8-avertissements-importants).

### Toutes les suites sur Chrome, Edge et Firefox en parallèle

Depuis la racine du projet :

```powershell
.\run_tests.ps1
```

### Une seule suite

Après l’activation de `.venv`, ces commandes lancent une suite sur Chrome. Remplacer `BROWSER:chrome` par `BROWSER:edge` ou `BROWSER:firefox` pour sélectionner un autre navigateur :

```powershell
pabot --variable BROWSER:chrome --outputdir results/chrome --processes 2 --no-pabotlib tests\EPW1_consentement_contact.robot
pabot --variable BROWSER:chrome --outputdir results/chrome --processes 2 --no-pabotlib tests\F09_taxes_calculateur.robot
```

### Un seul navigateur

```powershell
.\run_tests.ps1 -Navigateur chrome
.\run_tests.ps1 -Navigateur edge
.\run_tests.ps1 -Navigateur firefox
```

### Mode headless

Le lanceur accepte le mode visible par défaut. Pour exécuter les deux suites en mode headless sur un navigateur, utiliser Pabot directement après activation de `.venv` :

```powershell
pabot --variable BROWSER:chrome --variable HEADLESS:True --outputdir results/chrome --processes 2 --no-pabotlib tests
```

Changer `BROWSER:chrome` en `BROWSER:edge` ou `BROWSER:firefox` au besoin. Le mode headless est configuré séparément pour Chrome/Edge (`--headless=new`) et Firefox (`-headless`).

### Avec ou sans préparation des navigateurs

Par défaut, le lanceur prépare les navigateurs et leurs pilotes :

```powershell
.\run_tests.ps1
```

Pour ignorer cette étape explicite :

```powershell
.\run_tests.ps1 -SansMiseAJour
.\run_tests.ps1 -Navigateur chrome -SansMiseAJour
```

Cette option ne garantit pas une exécution hors ligne : si Selenium Manager ne trouve pas les composants requis dans le cache, il peut encore avoir besoin d’Internet pour résoudre ou télécharger le navigateur ou le pilote.

### Changer l’adresse du site

L’adresse du site testé est lue dans la variable d’environnement `BASE_URL`; sans elle, la valeur par défaut est `http://localhost:8085/`. L’adresse doit se terminer par `/`.

```powershell
$env:BASE_URL = "http://localhost:8085/"
.\run_tests.ps1
```

Avec Pabot directement, la même valeur peut être passée par variable Robot : `--variable BASE_URL:http://localhost:8085/`.

## 7. Résultats

Les résultats sont séparés par navigateur :

```text
results/chrome/
results/edge/
results/firefox/
results/rapport_global/
```

Dans chaque dossier navigateur, `report.html` présente le bilan, `log.html` détaille les étapes et `output.xml` contient les résultats Robot Framework. Le rapport combiné se trouve dans `results/rapport_global/` avec les mêmes trois fichiers. Les captures d’écran prises lors d’un échec se trouvent dans le dossier de résultats du navigateur concerné.

Pour analyser un échec, ouvrir le `log.html` du navigateur concerné, repérer le premier mot-clé en échec et consulter le message ainsi que la capture d’écran associée.

## 8. Avertissements importants

Le scénario nominal de soumission du formulaire ouvre le portail externe et crée réellement un ticket. L’exécution complète des trois navigateurs crée donc un ticket par navigateur. Les tickets portent un sujet commençant par `[AUTO][chrome]`, `[AUTO][edge]` ou `[AUTO][firefox]`, suivi d’un horodatage.

Ne pas lancer les tests en boucle ni sur un portail de production sans autorisation. Les données saisies sont des données de test; vérifiez les règles du portail et supprimez ou fermez les tickets de test selon la procédure autorisée. Les autres cas du formulaire vérifient l’état du bouton ou le rejet des courriels et ne soumettent pas de ticket.

## 9. Dépannage

1. **L’environnement virtuel n’est pas activé.** Depuis la racine du projet, activer `.venv` avant d’utiliser `python`, `pabot` ou `robot` :

   ```powershell
   .\.venv\Scripts\Activate.ps1
   ```

2. **PowerShell bloque les scripts (`ExecutionPolicy`).** Autoriser leur exécution pour la session en cours seulement :

   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```

3. **Un navigateur ou son pilote est introuvable.** Vérifier que le navigateur demandé est installé et relancer la préparation avec une connexion Internet :

   ```powershell
   python scripts\preparer_navigateurs.py
   ```

   Sur Windows, Edge doit être préinstallé. Le projet ne modifie pas son installation système.

4. **Il n’y a pas de connexion Internet.** L’installation initiale des dépendances ou la résolution de composants absents du cache peut échouer. Rétablir l’accès Internet, installer les dépendances, puis relancer la préparation :

   ```powershell
   python -m pip install -r requirements.txt
   python scripts\preparer_navigateurs.py
   ```

5. **Les accents sont incorrects ou le CSV ne se charge pas.** Conserver les fichiers CSV en UTF-8, le séparateur virgule et les valeurs contenant des virgules entre guillemets. Les suites déclarent explicitement `encoding=UTF-8`; ne pas enregistrer les CSV dans un autre encodage.

## 10. Contexte académique

Ce projet a été réalisé dans le cadre d’un projet de fin d’études de l’AEC en assurance qualité logiciel au Collège de Bois-de-Boulogne.
