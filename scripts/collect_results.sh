#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="/home/meyssem/tp-hadoop-web-analysis"
SUMMARY="$PROJECT_DIR/results/final-summary.txt"

export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-8-openjdk-amd64}"
export HADOOP_HOME="${HADOOP_HOME:-/usr/local/hadoop}"
unset DEBUG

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

    printf '/usr/local/hive\n'
}

HIVE_HOME="$(detect_hive_home)"
export HIVE_HOME
export PATH="$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$HIVE_HOME/bin:$PATH"

mkdir -p "$PROJECT_DIR/results"
: > "$SUMMARY"

append_section() {
    {
        printf '\n============================================================\n'
        printf '%s\n' "$1"
        printf '============================================================\n'
    } >> "$SUMMARY"
}

append_cmd() {
    local title="$1"
    local command="$2"
    append_section "$title"
    {
        printf '$ %s\n' "$command"
        bash -lc "$command" 2>&1 || true
    } >> "$SUMMARY"
}

append_cmd "Version Java" "java -version"
append_cmd "Version Hadoop" "hadoop version"
append_cmd "Version Hive" "hive --version || beeline --version"
append_cmd "Processus jps" "jps"
append_cmd "Rapport HDFS" "hdfs dfsadmin -report"
append_cmd "Liste HDFS du TP" "hdfs dfs -ls -R /user/meyssem/tp_bigdata"
append_cmd "Taille dataset local" "du -h /home/meyssem/tp-hadoop-web-analysis/dataset/raw/covid19_tweets.csv /home/meyssem/tp-hadoop-web-analysis/dataset/processed/*"
append_cmd "Nombre de lignes du dataset officiel brut" "wc -l /home/meyssem/tp-hadoop-web-analysis/dataset/raw/covid19_tweets.csv"
append_cmd "Nombre de lignes normalisees" "wc -l /home/meyssem/tp-hadoop-web-analysis/dataset/processed/tweets_normalized.csv /home/meyssem/tp-hadoop-web-analysis/dataset/processed/tweets_normalized.tsv"
append_cmd "Resultats MapReduce locaux" "sed -n '1,180p' /home/meyssem/tp-hadoop-web-analysis/results/mapreduce/mapreduce-summary.txt"
append_cmd "Resultats Hive locaux" "sed -n '1,240p' /home/meyssem/tp-hadoop-web-analysis/results/hive/hive-analysis-output.txt"

printf 'Resume final cree: %s\n' "$SUMMARY"
