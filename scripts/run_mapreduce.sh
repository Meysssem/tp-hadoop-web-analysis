#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="/home/meyssem/tp-hadoop-web-analysis"
JAR="$PROJECT_DIR/mapreduce/target/tweet-analysis-1.0.0.jar"
INPUT="/user/meyssem/tp_bigdata/processed/tweets_normalized.tsv"
OUTPUT_BASE="/user/meyssem/tp_bigdata/mapreduce-output"
SUMMARY="$PROJECT_DIR/results/mapreduce/mapreduce-summary.txt"
LOG_FILE="$PROJECT_DIR/results/logs/mapreduce-run.log"

export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-8-openjdk-amd64}"
export HADOOP_HOME="${HADOOP_HOME:-/usr/local/hadoop}"
export PATH="$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$PATH"

mkdir -p "$PROJECT_DIR/results/mapreduce" "$PROJECT_DIR/results/logs"
exec > >(tee "$LOG_FILE") 2>&1

remove_output_if_exists() {
    local output="$1"
    case "$output" in
        "$OUTPUT_BASE"/*) ;;
        *)
            printf 'Refus de supprimer un chemin hors du TP: %s\n' "$output"
            exit 1
            ;;
    esac

    if hdfs dfs -test -e "$output"; then
        hdfs dfs -rm -r "$output"
    fi
}

show_result() {
    local output="$1"
    printf '\nResultat %s:\n' "$output"
    hdfs dfs -cat "$output/part-r-00000"
}

if [[ ! -f "$JAR" ]]; then
    printf 'JAR absent: %s\n' "$JAR"
    printf 'Compiler avec: cd %s/mapreduce && mvn clean package\n' "$PROJECT_DIR"
    exit 1
fi

hdfs dfs -test -e "$INPUT"

TOTAL_OUT="$OUTPUT_BASE/total"
COVID_OUT="$OUTPUT_BASE/covid19"
HASHTAGS_OUT="$OUTPUT_BASE/hashtags"

remove_output_if_exists "$TOTAL_OUT"
remove_output_if_exists "$COVID_OUT"
remove_output_if_exists "$HASHTAGS_OUT"

printf 'Job 1: comptage total des tweets...\n'
hadoop jar "$JAR" dz.esi.bdda.TweetAnalysisDriver total "$INPUT" "$TOTAL_OUT"

printf 'Job 2: comptage du hashtag #COVID19...\n'
hadoop jar "$JAR" dz.esi.bdda.TweetAnalysisDriver specific "$INPUT" "$COVID_OUT" "#COVID19"

printf 'Job 3: frequence de tous les hashtags...\n'
hadoop jar "$JAR" dz.esi.bdda.TweetAnalysisDriver hashtags "$INPUT" "$HASHTAGS_OUT"

show_result "$TOTAL_OUT"
show_result "$COVID_OUT"
show_result "$HASHTAGS_OUT"

rm -rf "$PROJECT_DIR/results/mapreduce/total" \
       "$PROJECT_DIR/results/mapreduce/covid19" \
       "$PROJECT_DIR/results/mapreduce/hashtags"
hdfs dfs -get "$TOTAL_OUT" "$PROJECT_DIR/results/mapreduce/"
hdfs dfs -get "$COVID_OUT" "$PROJECT_DIR/results/mapreduce/"
hdfs dfs -get "$HASHTAGS_OUT" "$PROJECT_DIR/results/mapreduce/"

yarn application -list -appStates FINISHED > "$PROJECT_DIR/results/logs/yarn-applications-finished.txt" 2>&1 || true

{
    printf 'Resume MapReduce\n'
    printf '================\n'
    printf 'Date: %s\n' "$(date)"
    printf 'Fichier entree HDFS: %s\n' "$INPUT"
    printf 'JAR: %s\n' "$JAR"
    printf 'Jobs executes: total, specific, hashtags\n'
    printf 'Etat final: SUCCEEDED\n'
    printf '\nNombre total de tweets:\n'
    sed -n '1,20p' "$PROJECT_DIR/results/mapreduce/total/part-r-00000"
    printf '\nOccurrences de #COVID19:\n'
    sed -n '1,20p' "$PROJECT_DIR/results/mapreduce/covid19/part-r-00000"
    printf '\nDix premiers hashtags par frequence:\n'
    sort -k2,2nr "$PROJECT_DIR/results/mapreduce/hashtags/part-r-00000" | sed -n '1,10p'
    printf '\nApplications YARN terminees si disponibles:\n'
    sed -n '1,80p' "$PROJECT_DIR/results/logs/yarn-applications-finished.txt"
} > "$SUMMARY"

printf 'Resume MapReduce cree: %s\n' "$SUMMARY"
printf '\nResultats copies dans %s/results/mapreduce\n' "$PROJECT_DIR"
