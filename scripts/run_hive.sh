#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="/home/meyssem/tp-hadoop-web-analysis"
SQL_FILE="$PROJECT_DIR/hive/full_analysis.sql"
OUT_FILE="$PROJECT_DIR/results/hive/hive-analysis-output.txt"
ERR_FILE="$PROJECT_DIR/results/logs/hive-errors.log"
METASTORE_LOG="$PROJECT_DIR/results/logs/hive-metastore.log"
SUMMARY="$PROJECT_DIR/results/hive/hive-summary.txt"

export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-8-openjdk-amd64}"
export HADOOP_HOME="${HADOOP_HOME:-/usr/local/hadoop}"
export HADOOP_CONF_DIR="${HADOOP_CONF_DIR:-$HADOOP_HOME/etc/hadoop}"
unset DEBUG

mkdir -p "$PROJECT_DIR/results/hive" "$PROJECT_DIR/results/logs"

detect_hive_home() {
    local candidates=(
        "${HIVE_HOME:-}"
        "$HOME/.local/hive"
        "/home/meyssem/.local/hive"
        "/usr/local/hive"
    )

    local candidate
    for candidate in "${candidates[@]}"; do
        if [[ -n "$candidate" && -x "$candidate/bin/hive" ]]; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done

    return 1
}

if ! HIVE_HOME="$(detect_hive_home)"; then
    printf 'Hive est absent. Installer Hive puis relancer ce script.\n' | tee "$ERR_FILE"
    {
        printf 'Resume Hive\n'
        printf '===========\n'
        printf 'Date: %s\n' "$(date)"
        printf 'Etat final: FAILED\n'
        printf 'Cause: Hive absent du PATH et des emplacements connus.\n'
    } > "$SUMMARY"
    exit 1
fi

export HIVE_HOME
export PATH="$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$HIVE_HOME/bin:$PATH"

mkdir -p "$PROJECT_DIR/hive/metastore"

if [[ ! -f "$SQL_FILE" ]]; then
    printf 'Script SQL absent: %s\n' "$SQL_FILE"
    exit 1
fi

hdfs dfs -ls / >/dev/null

cd "$PROJECT_DIR/hive/metastore"

if command -v schematool >/dev/null 2>&1; then
    set +e
    schematool -dbType derby -info > "$METASTORE_LOG" 2>&1
    metastore_status=$?
    set -e
    if [[ "$metastore_status" -ne 0 ]]; then
        schematool -dbType derby -initSchema >> "$METASTORE_LOG" 2>&1
    fi
fi

if command -v hive >/dev/null 2>&1; then
    set +e
    hive -f "$SQL_FILE" > "$OUT_FILE" 2> "$ERR_FILE"
    status=$?
    set -e
elif command -v beeline >/dev/null 2>&1; then
    set +e
    beeline -u jdbc:hive2:// -f "$SQL_FILE" > "$OUT_FILE" 2> "$ERR_FILE"
    status=$?
    set -e
else
    printf 'Hive ou Beeline est absent du PATH. Installer Hive puis relancer ce script.\n' | tee "$ERR_FILE"
    {
        printf 'Resume Hive\n'
        printf '===========\n'
        printf 'Date: %s\n' "$(date)"
        printf 'Etat final: FAILED\n'
        printf 'Cause: Hive ou Beeline absent du PATH.\n'
    } > "$SUMMARY"
    exit 1
fi

if [[ "$status" -ne 0 ]]; then
    {
        printf 'Resume Hive\n'
        printf '===========\n'
        printf 'Date: %s\n' "$(date)"
        printf 'Etat final: FAILED\n'
        printf 'Script SQL: %s\n' "$SQL_FILE"
        printf 'Sortie: %s\n' "$OUT_FILE"
        printf 'Erreurs: %s\n' "$ERR_FILE"
    } > "$SUMMARY"
    exit "$status"
fi

{
    printf 'Resume Hive\n'
    printf '===========\n'
    printf 'Date: %s\n' "$(date)"
    printf 'Etat final: SUCCEEDED\n'
    printf 'Script SQL: %s\n' "$SQL_FILE"
    printf '\nSections et resultats sauvegardes dans la sortie complete:\n'
    sed -n '1,260p' "$OUT_FILE"
} > "$SUMMARY"

printf 'Sortie Hive: %s\n' "$OUT_FILE"
printf 'Erreurs Hive: %s\n' "$ERR_FILE"
printf 'Resume Hive: %s\n' "$SUMMARY"
