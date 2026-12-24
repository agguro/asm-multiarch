#!/bin/bash

# ==============================================================================
# CONFIGURATION & CONTROL SWITCHES
# ==============================================================================
DRY_RUN=false              # 🛡️ true = SIMULEER ALLES | false = VOER ACTIES ECHT UIT
RUN_EXTRACT=true          # 📦 true = Schrijf mappen & pak Git archieven echt uit
RUN_POSTGRES=false         # 💾 true = Injecteer data echt in de Postgres database

BASE_EXPORT_DIR="/Novus/asm-linux-multiarch-commits"
DB_USER="agguro"
DB_NAME="git"             # Wordt straks "asm-vault"
DB_HOST="localhost"
TABEL="asm_linux_multiarch"
CONFLICT_TABEL="asm_vault_conflicts"
PG_CONN="postgresql://${DB_USER}@${DB_HOST}/${DB_NAME}"

MAX_PARALLEL_JOBS=2
DEFAULT_ARCH="x86_64"
DEFAULT_SYNTAX="at&t"

YEARS=(2015 2016 2017 2018 2019 2020 2021 2022 2023 2024 2025 2026)
MONTHS=("01" "02" "03" "04" "05" "06" "07" "08" "09" "10" "11" "12")
# ==============================================================================

# Exporteer variabelen zodat xargs en de subprocessen er direct bij kunnen
export PG_CONN TABEL CONFLICT_TABEL DEFAULT_ARCH DEFAULT_SYNTAX YEARS MONTHS DRY_RUN RUN_POSTGRES

process_month() {
    local year=$1
    local month=$2
    local source_dir=$3
    local branch_label=$4
    
    local find_pattern="./*${year}-${month}-*/*"
    
    # Als Postgres uit staat of dry-run aan staat: alleen loggen en skippen
    if [ "$DRY_RUN" = "true" ] || [ "$RUN_POSTGRES" = "false" ]; then
        # Alleen loggen voor maanden die daadwerkelijk bestanden bevatten om ruis te voorkomen
        if find . -type f -path "$find_pattern" -print -quit 2>/dev/null | grep -q .; then
            echo "   [SIMULATIE][SQL] Zou parallelle SQL-injectie starten voor maand: $year-$month"
        fi
        return
    fi
    
    # --- ECHTE POSTGRES INJECTIE ---
    if ! find . -type f -path "$find_pattern" -print -quit 2>/dev/null | grep -q .; then
        return
    fi
    
    local tmp_sql="/tmp/import_${branch_label//\//_}_${year}_${month}.sql"
    echo "BEGIN;" > "$tmp_sql"
    
    find . -type f -path "$find_pattern" 2>/dev/null | while IFS= read -r file; do
        clean_path=$(echo "$file" | sed 's|^\./||')
        commit_dir=$(echo "$clean_path" | cut -d'/' -f1 | sed "s/'/''/g")
        full_rel_path=$(echo "$clean_path" | cut -d'/' -f2- | sed "s/'/''/g")
        
        commit_time=$(stat -c '%y' "$file" | cut -d'.' -f1)
        hash=$(md5sum "$file" | awk '{print $1}')
        size=$(stat -c%s "$file")
        hex_data=$(xxd -p "$file" | tr -d '\n')
        
        local arch="$DEFAULT_ARCH"
        if [[ "$file" == *.ptx ]]; then arch="ptx"; elif [[ "$file" == *riscv* ]]; then arch="riscv"; fi

        cat <<EOF >> "$tmp_sql"
WITH probeer_insert AS (
    INSERT INTO ${TABEL} (
        record_id, commit_hash, branch, commit_author, commit_comment, commit_timestamp, architecture, syntax, file_path, code_content, code_size_bytes, status, maintenance_info
    ) VALUES (
        '$hash', '$commit_dir', '$branch_label', 'agguro', 'Imported archive commit $commit_dir', '$commit_time', '$arch', '$DEFAULT_SYNTAX', '$full_rel_path', convert_from(E'\\\\x${hex_data}', 'UTF8'), $size, 'active', 'Auto run'
    ) ON CONFLICT (record_id) DO NOTHING RETURNING record_id
)
INSERT INTO ${CONFLICT_TABEL} (
    record_id, commit_hash, branch_name, commit_author, commit_comment, commit_timestamp, architecture, syntax, file_path, code_content, code_size_bytes, status, maintenance_info
)
SELECT '$hash', '$commit_dir', '$branch_label', 'agguro', 'Conflict on archive commit $commit_dir', '$commit_time', '$arch', '$DEFAULT_SYNTAX', '$full_rel_path', convert_from(E'\\\\x${hex_data}', 'UTF8'), $size, 'conflict', 'Duplicate detected'
WHERE '$hash' NOT IN (SELECT record_id FROM probeer_insert);
EOF
    done
    
    echo "COMMIT;" >> "$tmp_sql"
    nice -n 19 psql -v ON_ERROR_STOP=1 "$PG_CONN" < "$tmp_sql" > /dev/null
    rm -f "$tmp_sql"
}
export -f process_month

# --- MAIN PROGRAM ---
START_REPO_DIR=$(pwd)

if [ ! -d ".git" ]; then
    echo "❌ Fout: Voer dit script uit in de hoofdmap van je Git repository!"
    exit 1
fi

ALL_BRANCHES=$(git for-each-ref --format='%(refname:short)' refs/heads/)

echo "=========================================================="
echo " 🛡️  MASTER CONTROL COCKPIT "
echo "=========================================================="
echo "   DRY_RUN (Algemene simulatie) : $DRY_RUN"
echo "   RUN_EXTRACT (Bestanden schrijven): $RUN_EXTRACT"
echo "   RUN_POSTGRES (Database vullen)   : $RUN_POSTGRES"
echo "=========================================================="
echo " DETECTED BRANCHES FOR AUTO-IMPORT:"
echo "$ALL_BRANCHES" | sed 's/^/  - /'
echo "=========================================================="

readarray -t BRANCH_LIST <<< "$ALL_BRANCHES"

for GIT_BRANCH in "${BRANCH_LIST[@]}"; do
    if [ -z "$GIT_BRANCH" ] || [ "$GIT_BRANCH" = " " ]; then continue; fi
    
    DB_LABEL="$GIT_BRANCH"
    SAFE_FOLDER_NAME="${DB_LABEL//\//_}"
    CURRENT_EXPORT_DIR="${BASE_EXPORT_DIR}/${SAFE_FOLDER_NAME}"
    
    echo "=========================================================="
    echo " 🚀 PROCESSING BRANCH: $GIT_BRANCH "
    echo "=========================================================="
    
    # --- 1. GIT CHECKOUT & MAP BEHEER ---
    if [ "$DRY_RUN" = "true" ]; then
        echo "   [SIMULATIE] Zou switchen naar branch: $GIT_BRANCH"
        echo "   [SIMULATIE] Zou doelmap controleren/aanmaken: $CURRENT_EXPORT_DIR"
    else
        git checkout "$GIT_BRANCH"
        if [ $? -ne 0 ]; then
            echo "   ❌ Fout tijdens git checkout! Overslaan naar volgende branch..."
            continue
        fi
        if [ "$RUN_EXTRACT" = "true" ]; then
            mkdir -p "$CURRENT_EXPORT_DIR"
        fi
    fi
    
    # --- 2. GIT COMMITS SCANNEN & UITPAKKEN ---
    commits=$(git rev-list --reverse "$GIT_BRANCH")
    total_commits=$(echo "$commits" | wc -w)
    echo "   [INFO] Aantal gedetecteerde commits in deze branch: $total_commits"
    
    if [ "$DRY_RUN" = "true" ] || [ "$RUN_EXTRACT" = "false" ]; then
        echo "   [SIMULATIE] Zou $total_commits commits uitpakken via 'git archive'..."
    else
        echo "   📦 Starten met uitpakken van $total_commits snapshots..."
        count=1
        for hash in $commits; do
            date=$(git show -s --format=%ci $hash | cut -d' ' -f1)
            target_dir="${CURRENT_EXPORT_DIR}/$(printf "%04d" $count)_${date}_${hash:0:7}"
            mkdir -p "$target_dir"
            git archive $hash | tar -x -C "$target_dir"
            ((count++))
        done
        echo "   ✅ Uitpakken voltooid."
    fi
    
    # --- 3. POSTGRES INTAKE TRECHTER ---
    echo "   [INFO] Starten van de Postgres-loop..."
    
    # Als we echt data gaan inladen, duiken we de uitgepakte map in
    if [ "$DRY_RUN" = "false" ] && [ "$RUN_POSTGRES" = "true" ]; then
        if [ ! -d "$CURRENT_EXPORT_DIR" ]; then
            echo "   ❌ Fout: Doelmap $CURRENT_EXPORT_DIR bestaat niet! Kunnen Postgres-loop niet draaien."
            continue
        fi
        cd "$CURRENT_EXPORT_DIR" || exit 1
    fi
    
    # Genereer de parallelle takenlijst en schiet hem af
    for year in "${YEARS[@]}"; do
        for month in "${MONTHS[@]}"; do
            echo "$year $month $CURRENT_EXPORT_DIR $DB_LABEL"
        done
    done | xargs -n 4 -P "$MAX_PARALLEL_JOBS" bash -c 'process_month "$0" "$1" "$2" "$3"'
    
    # Keer altijd veilig terug naar de repo-root voor de volgende branch
    cd "$START_REPO_DIR" || exit 1
    echo "✅ BRANCH $GIT_BRANCH SUCCESVOL VERWERKT."
done

echo "=========================================================="
echo " 🎉 AUTOMATISCHE KETEN VOLTOOID!"
echo "   Status: DRY_RUN=$DRY_RUN | EXTRACT=$RUN_EXTRACT | POSTGRES=$RUN_POSTGRES"
echo "=========================================================="

