"""Prépare les navigateurs et leurs pilotes avec Selenium Manager."""

from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any

from selenium.common.exceptions import WebDriverException
from selenium.webdriver.common.selenium_manager import SeleniumManager


NAVIGATEURS = {
    "chrome": ("chromedriver", "chrome.exe"),
    "edge": ("msedgedriver", "msedge.exe"),
    "firefox": ("geckodriver", "firefox.exe"),
}
COMMANDES_NAVIGATEURS = {
    "chrome": ("chrome", "google-chrome", "google-chrome-stable"),
    "edge": ("msedge", "microsoft-edge", "microsoft-edge-stable"),
    "firefox": ("firefox",),
}
VERSION = re.compile(r"\d+(?:\.\d+)+")


def dossier_cache() -> Path:
    """Retourne le dossier de cache Selenium utilisé par Selenium Manager."""
    return Path.home() / ".cache" / "selenium"


def chemins_systeme(navigateur: str) -> list[Path]:
    """Cherche une installation existante sans la modifier."""
    executable = NAVIGATEURS[navigateur][1]
    candidats: list[Path] = []

    for commande in COMMANDES_NAVIGATEURS[navigateur]:
        chemin_path = shutil.which(commande)
        if chemin_path:
            candidats.append(Path(chemin_path))

    if sys.platform == "win32":
        racines = [
            Path(os.environ[nom])
            for nom in ("PROGRAMFILES", "PROGRAMFILES(X86)")
            if os.environ.get(nom)
        ]
        racines.append(
            Path(os.environ.get("LOCALAPPDATA", str(Path.home() / "AppData" / "Local")))
        )
        dossiers = {
            "chrome": (
                Path("Google/Chrome/Application"),
                Path("Google/Chrome for Testing/Application"),
            ),
            "edge": (Path("Microsoft/Edge/Application"),),
            "firefox": (Path("Mozilla Firefox"),),
        }
        candidats.extend(racine / dossier / executable for racine in racines for dossier in dossiers[navigateur])
    elif sys.platform == "darwin":
        applications = {
            "chrome": Path("Google Chrome.app/Contents/MacOS/Google Chrome"),
            "edge": Path("Microsoft Edge.app/Contents/MacOS/Microsoft Edge"),
            "firefox": Path("Firefox.app/Contents/MacOS/firefox"),
        }
        candidats.extend(
            base / applications[navigateur]
            for base in (Path(os.sep, "Applications"), Path.home() / "Applications")
        )

    return [candidat for candidat in candidats if candidat.is_file()]


def version_executable(chemin: Path) -> str | None:
    """Lit la version d'un navigateur ou d'un pilote."""
    try:
        resultat = subprocess.run(
            [str(chemin), "--version"],
            check=True,
            capture_output=True,
            text=True,
            timeout=20,
        )
    except (OSError, subprocess.SubprocessError):
        return None

    correspondance = VERSION.search(f"{resultat.stdout} {resultat.stderr}")
    return correspondance.group(0) if correspondance else None


def versions_cachees(dossier: Path) -> list[Path]:
    """Retourne uniquement les dossiers de versions du cache ciblé."""
    if not dossier.is_dir():
        return []
    return sorted(
        (
            element
            for plateforme in dossier.iterdir()
            if plateforme.is_dir()
            for element in plateforme.iterdir()
            if element.is_dir() and VERSION.fullmatch(element.name)
        ),
        key=lambda element: tuple(int(part) for part in element.name.split(".")),
    )


def version_avant(navigateur: str, cache: Path) -> str:
    """Détecte une version installée ou déjà présente dans le cache."""
    installations = chemins_systeme(navigateur)
    if installations:
        version = version_executable(installations[0])
        if version:
            return f"{version} (installation existante)"

    versions = versions_cachees(cache / navigateur)
    if versions:
        return f"{versions[-1].name} (cache Selenium)"
    return "absent"


def version_pilote(chemin: Path) -> str:
    """Retourne la version du pilote à partir de son dossier de cache."""
    if chemin.parent.name and VERSION.fullmatch(chemin.parent.name):
        return chemin.parent.name
    version = version_executable(chemin)
    return version or "inconnue"


def conserver_derniere_version(dossier: Path, version: str | None) -> None:
    """Nettoie seulement les anciennes versions du composant Selenium ciblé."""
    versions = versions_cachees(dossier)
    if len(versions) < 2:
        return

    cible = next((element for element in versions if element.name == version), None)
    if cible is None:
        cible = versions[-1]

    racine = dossier.resolve()
    for ancienne in versions:
        if ancienne == cible:
            continue
        chemin = ancienne.resolve()
        if racine not in chemin.parents:
            raise RuntimeError(f"Refus de supprimer un chemin hors du cache Selenium : {chemin}")
        shutil.rmtree(chemin)


def preparer_un_navigateur(navigateur: str, cache: Path) -> tuple[str, str, str]:
    """Résout le navigateur stable et son pilote à l'aide de Selenium Manager."""
    avant = version_avant(navigateur, cache)
    installations = chemins_systeme(navigateur)
    if navigateur == "edge" and sys.platform == "win32" and not installations:
        raise RuntimeError(
            "Microsoft Edge doit déjà être installé sur Windows. Selenium Manager "
            "ne peut pas installer Edge sans droits administrateur."
        )

    resultat: dict[str, Any] = SeleniumManager().binary_paths(
        [
            "--browser",
            navigateur,
            "--browser-version",
            "stable",
            "--cache-path",
            str(cache),
            "--avoid-stats",
        ]
    )
    chemin_navigateur = Path(resultat.get("browser_path", ""))
    chemin_pilote = Path(resultat.get("driver_path", ""))
    if not chemin_navigateur.is_file():
        raise RuntimeError(f"Selenium Manager n'a pas résolu le navigateur {navigateur}.")
    if not chemin_pilote.is_file():
        raise RuntimeError(f"Selenium Manager n'a pas résolu le pilote de {navigateur}.")

    apres = version_executable(chemin_navigateur) or "stable"
    pilote = version_pilote(chemin_pilote)
    navigateur_en_cache = cache.resolve() in chemin_navigateur.resolve().parents
    action = "navigateur stable en cache" if navigateur_en_cache else "installation stable existante"
    action += f", pilote {pilote} en cache"

    conserver_derniere_version(cache / navigateur, apres)
    nom_pilote = NAVIGATEURS[navigateur][0]
    conserver_derniere_version(cache / nom_pilote, pilote)
    return avant, apres, action


def main() -> int:
    """Prépare les trois navigateurs et affiche le bilan."""
    cache = dossier_cache()
    print(f"Cache Selenium : {cache}")
    erreurs: list[str] = []
    for navigateur in NAVIGATEURS:
        try:
            avant, apres, action = preparer_un_navigateur(navigateur, cache)
        except (OSError, RuntimeError, subprocess.SubprocessError, WebDriverException) as erreur:
            message = f"{navigateur} : échec — {type(erreur).__name__} : {erreur}"
            print(message, file=sys.stderr)
            erreurs.append(message)
            continue
        print(
            f"{navigateur} : version avant {avant} ; version après {apres} ; "
            f"action : {action}."
        )

    if erreurs:
        print(
            "Préparation incomplète. Vérifiez la connexion, les navigateurs installés "
            "et le cache Selenium.",
            file=sys.stderr,
        )
        return 1
    print("Les trois navigateurs et leurs pilotes sont prêts.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
