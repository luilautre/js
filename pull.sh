#!/bin/bash

# ==========================================
# CONFIGURATION
# ==========================================

GITHUB_USER="luilautre"
GITHUB_DIR="/home/achille/Documents/GH"
MAX_JOBS=10

# ==========================================
# VÉRIFICATIONS
# ==========================================

if ! command -v gh >/dev/null 2>&1; then
    echo "❌ GitHub CLI (gh) n'est pas installé."
    read -r -p "Appuie sur Entrée pour fermer..."
    exit 1
fi

if ! command -v git >/dev/null 2>&1; then
    echo "❌ Git n'est pas installé."
    read -r -p "Appuie sur Entrée pour fermer..."
    exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
    echo "❌ Tu n'es pas connecté à GitHub."
    echo "Exécute : gh auth login"
    read -r -p "Appuie sur Entrée pour fermer..."
    exit 1
fi

mkdir -p "$GITHUB_DIR"

# ==========================================
# RÉCUPÉRATION DES DÉPÔTS
# ==========================================

echo "Récupération de la liste des dépôts..."

mapfile -t REPOS < <(
    gh repo list "$GITHUB_USER" \
        --limit 1000 \
        --json nameWithOwner \
        --jq '.[].nameWithOwner'
)

TOTAL=${#REPOS[@]}

if [ "$TOTAL" -eq 0 ]; then
    echo "Aucun dépôt trouvé."
    read -r -p "Appuie sur Entrée pour fermer..."
    exit 0
fi

echo
echo "Synchronisation de $TOTAL dépôts en parallèle..."
echo "Concurrence maximale : $MAX_JOBS"
echo

# ==========================================
# DOSSIER TEMPORAIRE
# ==========================================

TMP_DIR=$(mktemp -d)

trap 'rm -rf "$TMP_DIR"' EXIT

# ==========================================
# TRAITEMENT D'UN DÉPÔT
# ==========================================

process_repo() {
    local INDEX="$1"
    local REPO="$2"
    local NAME="${REPO##*/}"
    local REPO_DIR="$GITHUB_DIR/$NAME"
    local RESULT="$TMP_DIR/result_$INDEX"

    local STATUS=""
    local DETAILS=""
    local MODIFICATIONS=""
    local AHEAD=0
    local BEHIND=0
    local TARGET=""
    local CURRENT_BRANCH=""

    # --------------------------------------
    # CLONAGE SI LE DÉPÔT N'EXISTE PAS
    # --------------------------------------

    if [ ! -d "$REPO_DIR/.git" ]; then

        if [ -e "$REPO_DIR" ]; then
            printf 'ERROR|%s|Un dossier existe déjà, mais ce n’est pas un dépôt Git.\n' \
                "$REPO" > "$RESULT"
            return
        fi

        if git clone "https://github.com/$REPO.git" "$REPO_DIR" \
            >/dev/null 2>&1; then

            printf 'CLONED|%s|Dépôt cloné.\n' "$REPO" > "$RESULT"
        else
            printf 'ERROR|%s|Échec du clonage.\n' "$REPO" > "$RESULT"
        fi

        return
    fi

    # --------------------------------------
    # VÉRIFICATION DU DÉPÔT
    # --------------------------------------

    if ! git -C "$REPO_DIR" rev-parse --git-dir >/dev/null 2>&1; then
        printf 'ERROR|%s|Dépôt Git invalide.\n' "$REPO" > "$RESULT"
        return
    fi

    # --------------------------------------
    # VÉRIFICATION DES COMMITS
    # --------------------------------------

    if ! git -C "$REPO_DIR" rev-parse HEAD >/dev/null 2>&1; then
        printf 'NO_COMMIT|%s|Aucun commit local.\n' "$REPO" > "$RESULT"
        return
    fi

    # --------------------------------------
    # DÉTECTION DES FICHIERS MODIFIÉS
    # --------------------------------------

    MODIFICATIONS=$(
        git -C "$REPO_DIR" status \
            --short \
            --untracked-files=all 2>/dev/null
    )

    # --------------------------------------
    # RÉCUPÉRATION DES INFORMATIONS GITHUB
    # --------------------------------------

    if ! git -C "$REPO_DIR" fetch --all --prune \
        >/dev/null 2>&1; then

        printf 'ERROR|%s|Échec de git fetch.\n' "$REPO" > "$RESULT"
        return
    fi

    # --------------------------------------
    # BRANCHE ACTUELLE
    # --------------------------------------

    CURRENT_BRANCH=$(
        git -C "$REPO_DIR" branch --show-current 2>/dev/null
    )

    if [ -z "$CURRENT_BRANCH" ]; then
        printf 'NO_UPSTREAM|%s|Aucune branche actuelle.\n' "$REPO" > "$RESULT"
        return
    fi

    # --------------------------------------
    # BRANCHE DE DESTINATION DES PUSH
    # --------------------------------------

    TARGET=$(
        git -C "$REPO_DIR" rev-parse \
            --abbrev-ref \
            --symbolic-full-name '@{push}' 2>/dev/null
    )

    # Si aucune destination de push n'est configurée,
    # on utilise la branche upstream si elle existe.

    if [ -z "$TARGET" ]; then
        TARGET=$(
            git -C "$REPO_DIR" rev-parse \
                --abbrev-ref \
                --symbolic-full-name '@{upstream}' 2>/dev/null
        )
    fi

    # --------------------------------------
    # CALCUL AHEAD / BEHIND
    # --------------------------------------

    if [ -n "$TARGET" ] &&
       git -C "$REPO_DIR" rev-parse --verify "$TARGET" >/dev/null 2>&1; then

        read -r AHEAD BEHIND < <(
            git -C "$REPO_DIR" rev-list \
                --left-right \
                --count \
                "HEAD...$TARGET" 2>/dev/null
        )

        AHEAD=${AHEAD:-0}
        BEHIND=${BEHIND:-0}

    else
        TARGET=""
    fi

    # --------------------------------------
    # DÉTECTION DES MODIFICATIONS
    # --------------------------------------

    if [ -n "$MODIFICATIONS" ]; then

        DETAILS=""

        while IFS= read -r LINE; do
            [ -z "$LINE" ] && continue
            DETAILS+="$LINE"$'\n'
        done <<< "$MODIFICATIONS"

        printf 'MODIFIED|%s|%s' "$REPO" "$DETAILS" > "$RESULT"
    fi

    # --------------------------------------
    # DÉTECTION DES COMMITS NON PUBLIÉS
    # --------------------------------------

    if [ "$AHEAD" -gt 0 ] 2>/dev/null; then

        COMMITS=$(
            git -C "$REPO_DIR" log \
                --oneline \
                "$TARGET..HEAD" 2>/dev/null
        )

        {
            printf 'AHEAD|%s|%s commit(s) non publié(s).\n' "$REPO" "$AHEAD"
            printf '%s\n' "$COMMITS"
        } > "$TMP_DIR/ahead_$INDEX"
    fi

    # --------------------------------------
    # PAS DE CIBLE DE PUSH
    # --------------------------------------

    if [ -z "$TARGET" ]; then

        printf 'NO_UPSTREAM|%s|Impossible de déterminer la branche de destination.\n' \
            "$REPO" > "$TMP_DIR/upstream_$INDEX"

        if [ -z "$MODIFICATIONS" ] && [ "$AHEAD" -eq 0 ]; then
            printf 'NO_UPSTREAM|%s|Aucune branche de destination configurée.\n' \
                "$REPO" > "$RESULT"
        fi

        return
    fi

    # --------------------------------------
    # MODIFICATIONS LOCALES : PAS DE PULL
    # --------------------------------------

    if [ -n "$MODIFICATIONS" ]; then

        printf 'MODIFIED|%s|Fichiers locaux à traiter : aucune mise à jour automatique.\n' \
            "$REPO" > "$RESULT"

        return
    fi

    # --------------------------------------
    # COMMITS NON PUBLIÉS : PAS DE PULL
    # --------------------------------------

    if [ "$AHEAD" -gt 0 ] 2>/dev/null; then

        if [ "$BEHIND" -gt 0 ] 2>/dev/null; then
            printf 'DIVERGED|%s|%s commit(s) locaux et %s commit(s) distants.\n' \
                "$REPO" "$AHEAD" "$BEHIND" > "$RESULT"
        else
            printf 'AHEAD|%s|%s commit(s) non publié(s).\n' \
                "$REPO" "$AHEAD" > "$RESULT"
        fi

        return
    fi

    # --------------------------------------
    # MISE À JOUR
    # --------------------------------------

    if [ "$BEHIND" -gt 0 ] 2>/dev/null; then

        if git -C "$REPO_DIR" merge --ff-only "$TARGET" \
            >/dev/null 2>&1; then

            printf 'UPDATED|%s|Dépôt mis à jour.\n' "$REPO" > "$RESULT"
        else
            printf 'ERROR|%s|Impossible de faire une mise à jour rapide.\n' \
                "$REPO" > "$RESULT"
        fi

        return
    fi

    # --------------------------------------
    # DÉPÔT À JOUR
    # --------------------------------------

    printf 'UP_TO_DATE|%s|Déjà à jour.\n' "$REPO" > "$RESULT"
}

export -f process_repo
export GITHUB_DIR TMP_DIR

# ==========================================
# EXÉCUTION EN PARALLÈLE
# ==========================================

COMPLETED=0
BATCH=0

for ((i = 0; i < TOTAL; i++)); do

    process_repo "$i" "${REPOS[$i]}" &

    ((BATCH++))

    if [ "$BATCH" -ge "$MAX_JOBS" ] || [ "$i" -eq $((TOTAL - 1)) ]; then

        wait

        COMPLETED=$((i + 1))
        PERCENT=$((COMPLETED * 100 / TOTAL))

        printf "\rProgression : %3d%% (%d/%d)" \
            "$PERCENT" "$COMPLETED" "$TOTAL"

        BATCH=0
    fi
done

echo
echo

# ==========================================
# AFFICHAGE DES RÉSULTATS
# ==========================================

CLONED=0
UPDATED=0
UP_TO_DATE=0
MODIFIED_COUNT=0
AHEAD_COUNT=0
AHEAD_COMMITS=0
DIVERGED=0
NO_COMMIT=0
NO_UPSTREAM=0
ERRORS=0

echo "================================"
echo "       SYNCHRONISATION FINIE"
echo "================================"

for ((i = 0; i < TOTAL; i++)); do

    RESULT="$TMP_DIR/result_$i"

    [ -f "$RESULT" ] || continue

    IFS='|' read -r TYPE REPO MESSAGE < "$RESULT"

    case "$TYPE" in

        CLONED)
            ((CLONED++))
            echo "📥 CLONÉ : $REPO"
            ;;

        UPDATED)
            ((UPDATED++))
            echo "🔄 MIS À JOUR : $REPO"
            ;;

        UP_TO_DATE)
            ((UP_TO_DATE++))
            ;;

        MODIFIED)
            ((MODIFIED_COUNT++))
            echo
            echo "📝 MODIFIED : $REPO"

            git -C "$GITHUB_DIR/${REPO##*/}" status \
                --short \
                --untracked-files=all 2>/dev/null
            ;;

        NO_COMMIT)
            ((NO_COMMIT++))
            echo "⚠️ SANS COMMIT : $REPO"
            ;;

        NO_UPSTREAM)
            ((NO_UPSTREAM++))
            echo "⚠️ SANS DESTINATION DE PUSH : $REPO"
            ;;

        DIVERGED)
            ((DIVERGED++))
            echo "⚠️ DIVERGENT : $REPO — $MESSAGE"
            ;;

        ERROR)
            ((ERRORS++))
            echo "❌ ERREUR : $REPO — $MESSAGE"
            ;;

    esac
done

# ==========================================
# COMMITS NON PUBLIÉS
# ==========================================

echo
echo "--- COMMITS NON PUBLIÉS (AHEAD) ---"

for ((i = 0; i < TOTAL; i++)); do

    FILE="$TMP_DIR/ahead_$i"

    [ -f "$FILE" ] || continue

    IFS='|' read -r TYPE REPO MESSAGE < "$FILE"

    ((AHEAD_COUNT++))

    COUNT=$(echo "$MESSAGE" | grep -oE '[0-9]+' | head -n 1)
    AHEAD_COMMITS=$((AHEAD_COMMITS + ${COUNT:-0}))

    echo
    echo "🚀 AHEAD : $REPO"
    echo "$MESSAGE"

    tail -n +2 "$FILE"
done

# ==========================================
# DÉPÔTS SANS DESTINATION DE PUSH
# ==========================================

for ((i = 0; i < TOTAL; i++)); do

    FILE="$TMP_DIR/upstream_$i"

    [ -f "$FILE" ] || continue

    IFS='|' read -r TYPE REPO MESSAGE < "$FILE"

    # Éviter de compter deux fois un dépôt
    if [ -f "$TMP_DIR/result_$i" ]; then
        IFS='|' read -r RESULT_TYPE _ < "$TMP_DIR/result_$i"
        [ "$RESULT_TYPE" = "NO_UPSTREAM" ] && continue
    fi

    ((NO_UPSTREAM++))
    echo "⚠️ AUCUNE CIBLE DE PUSH : $REPO"
done

# ==========================================
# RÉSUMÉ
# ==========================================

echo
echo "================================"
echo "Dépôts analysés          : $TOTAL"
echo "Clonés                   : $CLONED"
echo "Mis à jour               : $UPDATED"
echo "Déjà à jour              : $UP_TO_DATE"

echo
echo "--- MODIFICATIONS LOCALES ---"
echo "Dépôts modifiés          : $MODIFIED_COUNT"

echo
echo "--- COMMITS NON PUBLIÉS ---"
echo "Dépôts concernés         : $AHEAD_COUNT"
echo "Nombre de commits        : $AHEAD_COMMITS"

echo
echo "--- AUTRES SITUATIONS ---"
echo "Branches divergentes    : $DIVERGED"
echo "Sans commit             : $NO_COMMIT"
echo "Sans destination de push: $NO_UPSTREAM"
echo "Erreurs                 : $ERRORS"

echo "================================"

read -r -p "Appuie sur Entrée pour fermer..."
