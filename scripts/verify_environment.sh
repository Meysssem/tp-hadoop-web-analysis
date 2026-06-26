#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="/home/meyssem/tp-hadoop-web-analysis"
LOG_FILE="$PROJECT_DIR/results/logs/environment-check.txt"

mkdir -p "$PROJECT_DIR/results/logs"
exec > >(tee "$LOG_FILE") 2>&1

section() {
    printf '\n============================================================\n'
    printf '%s\n' "$1"
    printf '============================================================\n'
}

run() {
    printf '\n$ %s\n' "$*"
    "$@"
}

run_shell() {
    printf '\n$ %s\n' "$1"
    bash -lc "$1"
}

section "Identite et systeme"
run whoami
run pwd
run uname -a
run lsb_release -a

section "Java"
run_shell "java -version"
run_shell "javac -version"
if [[ -n "${JAVA_HOME:-}" && -x "$JAVA_HOME/bin/javac" ]]; then
    run "$JAVA_HOME/bin/javac" -version
fi
printf 'JAVA_HOME=%s\n' "${JAVA_HOME:-NON_DEFINI}"

section "Hadoop"
printf 'HADOOP_HOME=%s\n' "${HADOOP_HOME:-NON_DEFINI}"
run hadoop version
run which hadoop
run which hdfs
run which yarn
run hdfs getconf -confKey fs.defaultFS
run hdfs getconf -confKey dfs.namenode.name.dir
run hdfs getconf -confKey dfs.datanode.data.dir

section "Fichiers de configuration"
CONFIG_FILES=(
    "/usr/local/hadoop/etc/hadoop/core-site.xml"
    "/usr/local/hadoop/etc/hadoop/hdfs-site.xml"
    "/usr/local/hadoop/etc/hadoop/mapred-site.xml"
    "/usr/local/hadoop/etc/hadoop/yarn-site.xml"
    "/usr/local/hadoop/etc/hadoop/hadoop-env.sh"
    "/usr/local/hadoop/etc/hadoop/workers"
)

for file in "${CONFIG_FILES[@]}"; do
    if [[ -f "$file" ]]; then
        printf 'OK: %s existe\n' "$file"
    else
        printf 'ERREUR: %s est absent\n' "$file"
        exit 1
    fi
done

section "Validation XML"
for xml in /usr/local/hadoop/etc/hadoop/core-site.xml \
           /usr/local/hadoop/etc/hadoop/hdfs-site.xml \
           /usr/local/hadoop/etc/hadoop/mapred-site.xml \
           /usr/local/hadoop/etc/hadoop/yarn-site.xml; do
    if command -v xmllint >/dev/null 2>&1; then
        run xmllint --noout "$xml"
    else
        XML_PATH="$xml" python3 - <<'PY'
import os
import xml.etree.ElementTree as ET

path = os.environ["XML_PATH"]
ET.parse(path)
print(f"XML_OK: {path}")
PY
    fi
done

section "Fichier workers"
WORKERS_FILE="/usr/local/hadoop/etc/hadoop/workers"
localhost_count="$(grep -E '^[[:space:]]*localhost[[:space:]]*$' "$WORKERS_FILE" | wc -l | tr -d ' ')"
printf 'Occurrences exactes de localhost dans workers: %s\n' "$localhost_count"
if [[ "$localhost_count" -ne 1 ]]; then
    printf 'ERREUR: workers doit contenir exactement une ligne localhost.\n'
    exit 1
fi

section "Dossiers HDFS locaux"
mkdir -p /home/meyssem/hadoopdata/hdfs/namenode /home/meyssem/hadoopdata/hdfs/datanode
run ls -ld /home/meyssem/hadoopdata /home/meyssem/hadoopdata/hdfs /home/meyssem/hadoopdata/hdfs/namenode /home/meyssem/hadoopdata/hdfs/datanode
if [[ -f /home/meyssem/hadoopdata/hdfs/namenode/current/VERSION ]]; then
    printf 'NameNode deja initialise: VERSION present.\n'
else
    printf 'NameNode non initialise: VERSION absent.\n'
fi

section "SSH local"
if command -v sshd >/dev/null 2>&1; then
    printf 'openssh-server semble installe: %s\n' "$(command -v sshd)"
else
    printf 'openssh-server absent. Installer avec: sudo apt update && sudo apt install openssh-server -y\n'
fi

if ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new localhost "echo SSH_OK" 2>/tmp/tp_hadoop_ssh_check.err; then
    printf 'SSH_OK\n'
else
    printf 'SSH local non fonctionnel pour le moment.\n'
    sed -n '1,20p' /tmp/tp_hadoop_ssh_check.err
fi

section "Processus Java Hadoop"
run jps

section "Resume"
printf 'Rapport enregistre dans %s\n' "$LOG_FILE"
