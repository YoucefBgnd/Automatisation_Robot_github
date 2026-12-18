param(
    [switch]$SansMiseAJour,
    [ValidateSet('chrome', 'edge', 'firefox')]
    [string]$Navigateur
)

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

$environnement = Join-Path $PSScriptRoot '.venv'
if (-not (Test-Path -LiteralPath $environnement)) {
    py -3 -m venv $environnement
    if ($LASTEXITCODE -ne 0) {
        Write-Error 'Impossible de créer le dossier virtuel Python .venv.'
        exit 1
    }
}

$activation = Join-Path $environnement 'Scripts\Activate.ps1'
. $activation
if (-not (Get-Command pabot -ErrorAction SilentlyContinue)) {
    python -m pip install -r requirements.txt
    if ($LASTEXITCODE -ne 0) {
        Write-Error 'Installation des dépendances Python échouée.'
        exit 1
    }
}

if (-not $SansMiseAJour) {
    python scripts/preparer_navigateurs.py
    if ($LASTEXITCODE -ne 0) {
        Write-Error 'La préparation des navigateurs a échoué; les tests ne sont pas lancés.'
        exit 1
    }
}

$navigateurs = if ($Navigateur) { @($Navigateur) } else { @('chrome', 'edge', 'firefox') }
$tests = Join-Path $PSScriptRoot 'tests'
$scripts = Join-Path $environnement 'Scripts'
$jobs = @()
foreach ($nomNavigateur in $navigateurs) {
    $repertoireSortie = Join-Path $PSScriptRoot "results\$nomNavigateur"
    New-Item -ItemType Directory -Force -Path $repertoireSortie | Out-Null
    $fichierArguments = Join-Path $repertoireSortie 'arguments_robot.args'
    $lignesArguments = Get-Content -LiteralPath "config\$nomNavigateur.args" |
        Where-Object { $_ -notmatch '^\s*--outputdir(?:\s|$)' }
    [System.IO.File]::WriteAllLines(
        $fichierArguments,
        [string[]]$lignesArguments,
        [System.Text.UTF8Encoding]::new($false)
    )
    $jobs += Start-Job -Name "Robot-$nomNavigateur" -ArgumentList $scripts, $repertoireSortie, $tests, $fichierArguments -ScriptBlock {
        param($scriptsVenv, $dossierResultats, $dossierTests, $argumentsRobot)
        $env:PATH = "$scriptsVenv;$env:PATH"
        Set-Location -LiteralPath $dossierResultats
        & (Join-Path $scriptsVenv 'pabot.exe') --argumentfile1 $argumentsRobot --outputdir . --processes 2 --no-pabotlib $dossierTests
        if ($LASTEXITCODE -ne 0) {
            throw "Pabot a échoué avec le code $LASTEXITCODE."
        }
    }
}

$jobs | Wait-Job | Out-Null
$codePabot = 0
foreach ($job in $jobs) {
    Receive-Job -Job $job -ErrorAction Continue
    if ($job.State -ne 'Completed') {
        $codePabot = 1
    }
    Remove-Job -Job $job
}

$sorties = @()
foreach ($nomNavigateur in $navigateurs) {
    $sortie = "results/$nomNavigateur/output.xml"
    if (Test-Path -LiteralPath $sortie) {
        $sorties += $sortie
    }
}
if ($sorties.Count -gt 0) {
    New-Item -ItemType Directory -Force -Path 'results/rapport_global' | Out-Null
    $rebot = Join-Path $scripts 'rebot.exe'
    if (-not (Test-Path -LiteralPath $rebot)) {
        Write-Error 'Rebot est absent du dossier .venv.'
        exit 1
    }
    & $rebot --outputdir results/rapport_global --output output.xml --log log.html --report report.html @sorties
    if ($LASTEXITCODE -ne 0) {
        Write-Error 'La fusion des rapports Robot Framework a échoué.'
        exit 1
    }
}

if ($codePabot -ne 0) {
    Write-Error "Au moins un test a échoué dans un navigateur (code Pabot : $codePabot)."
    exit $codePabot
}
if ($sorties.Count -ne $navigateurs.Count) {
    Write-Error 'Un ou plusieurs rapports par navigateur sont absents.'
    exit 1
}
exit 0
