#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="/home/meyssem/tp-hadoop-web-analysis"
HDFS_BASE="/user/meyssem/tp_bigdata"
RAW_FILE="$PROJECT_DIR/dataset/raw/covid19_tweets.csv"
LOG_FILE="$PROJECT_DIR/results/logs/hdfs-content.txt"

export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-8-openjdk-amd64}"
export HADOOP_HOME="${HADOOP_HOME:-/usr/local/hadoop}"
export PATH="$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$PATH"

mkdir -p "$PROJECT_DIR/results/logs"
exec > >(tee "$LOG_FILE") 2>&1

if [[ ! -f "$RAW_FILE" ]]; then
    printf 'Dataset officiel absent: %s\n' "$RAW_FILE"
    exit 1
fi

for file in "$PROJECT_DIR/dataset/processed/tweets_normalized.csv" \
            "$PROJECT_DIR/dataset/processed/tweets_normalized.tsv"; do
    if [[ ! -f "$file" ]]; then
        printf 'Fichier absent: %s\n' "$file"
        printf 'Executer d abord: python3 scripts/prepare_dataset.py\n'
        exit 1
    fi
done

printf 'Verification HDFS...\n'
hdfs dfs -ls / >/dev/null

printf 'Creation des dossiers HDFS du TP...\n'
hdfs dfs -mkdir -p "$HDFS_BASE/raw" \
                  "$HDFS_BASE/processed" \
                  "$HDFS_BASE/mapreduce-output" \
                  "$HDFS_BASE/hive/tweets_csv"

printf 'Envoi du CSV brut officiel...\n'
hdfs dfs -put -f "$RAW_FILE" "$HDFS_BASE/raw/"

printf 'Envoi des fichiers normalises...\n'
hdfs dfs -put -f "$PROJECT_DIR/dataset/processed/tweets_normalized.csv" "$HDFS_BASE/processed/"
hdfs dfs -put -f "$PROJECT_DIR/dataset/processed/tweets_normalized.tsv" "$HDFS_BASE/processed/"

printf 'Preparation du dossier Hive dedie au CSV...\n'
hdfs dfs -put -f "$PROJECT_DIR/dataset/processed/tweets_normalized.csv" "$HDFS_BASE/hive/tweets_csv/"

printf 'Verification HDFS:\n'
hdfs dfs -ls -R "$HDFS_BASE"
hdfs dfs -du -h "$HDFS_BASE"

printf '\nApercu TSV normalise dans HDFS:\n'
hdfs dfs -cat "$HDFS_BASE/processed/tweets_normalized.tsv" | sed -n '1,6p'
