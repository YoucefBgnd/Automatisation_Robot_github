#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

sans_mise_a_jour=false
navigateur=""
while (($#)); do
    case "$1" in
        --sans-mise-a-jour|-SansMiseAJour)
            sans_mise_a_jour=true
            ;;
        --navigateur)
            shift
            navigateur="${1:-}"
            ;;
        *)
            printf 'Option inconnue : %s\n' "$1" >&2
            exit 2
            ;;
    esac
    shift
done

if [[ ! -d .venv ]]; then
    python3 -m venv .venv
fi
source .venv/bin/activate

if ! command -v pabot >/dev/null 2>&1; then
    python -m pip install -r requirements.txt
fi

if [[ "$sans_mise_a_jour" == false ]]; then
    python scripts/preparer_navigateurs.py
fi

if [[ -n "$navigateur" ]]; then
    case "$navigateur" in
        chrome|edge|firefox) navigateurs=("$navigateur") ;;
        *)
            printf 'Navigateur non pris en charge : %s\n' "$navigateur" >&2
            exit 2
            ;;
    esac
else
    navigateurs=(chrome edge firefox)
fi

processus_pabot=()
code_pabot=0
for navigateur_courant in "${navigateurs[@]}"; do
    dossier_sortie="results/${navigateur_courant}"
    mkdir -p "$dossier_sortie"
    sed '/^[[:space:]]*--outputdir\([[:space:]]\|$\)/d' \
        "config/${navigateur_courant}.args" > "$dossier_sortie/arguments_robot.args"
    (
        cd "$dossier_sortie"
        pabot --argumentfile1 arguments_robot.args --outputdir . --processes 2 --no-pabotlib ../../tests
    ) > "$dossier_sortie/pabot_console.log" 2>&1 &
    processus_pabot+=("$!")
done

for index in "${!navigateurs[@]}"; do
    navigateur_courant="${navigateurs[$index]}"
    if ! wait "${processus_pabot[$index]}"; then
        code_pabot=1
    fi
    cat "results/${navigateur_courant}/pabot_console.log"
done

sorties=()
for navigateur_courant in "${navigateurs[@]}"; do
    sortie="results/${navigateur_courant}/output.xml"
    if [[ -f "$sortie" ]]; then
        sorties+=("$sortie")
    fi
done
if ((${#sorties[@]} > 0)); then
    mkdir -p results/rapport_global
    rebot --outputdir results/rapport_global --output output.xml --log log.html --report report.html "${sorties[@]}"
fi

if ((code_pabot != 0)); then
    printf 'Au moins un test a échoué dans un navigateur.\n' >&2
    exit "$code_pabot"
fi
if ((${#sorties[@]} != ${#navigateurs[@]})); then
    printf 'Un ou plusieurs rapports par navigateur sont absents.\n' >&2
    exit 1
fi
