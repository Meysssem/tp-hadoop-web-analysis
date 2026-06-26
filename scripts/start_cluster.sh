#!/usr/bin/env bash
set -euo pipefail

export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-8-openjdk-amd64}"
export HADOOP_HOME="${HADOOP_HOME:-/usr/local/hadoop}"
export PATH="$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$PATH"

NAMENODE_DIR="/home/meyssem/hadoopdata/hdfs/namenode"
VERSION_FILE="$NAMENODE_DIR/current/VERSION"

message() {
    printf '\n[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1"
}

require_command() {
    if ! command -v "$1" >/dev/null 2>&1; then
        printf 'Commande absente: %s\n' "$1"
        exit 1
    fi
}

safe_format_if_needed() {
    mkdir -p "$NAMENODE_DIR" /home/meyssem/hadoopdata/hdfs/datanode
    if [[ -f "$VERSION_FILE" ]]; then
        message "NameNode deja initialise, aucun formatage effectue."
        return
    fi

    if [[ -n "$(find "$NAMENODE_DIR" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
        printf 'Le dossier NameNode n est pas vide mais VERSION est absent: %s\n' "$NAMENODE_DIR"
        printf 'Arret par prudence. Diagnostiquer avant de formater.\n'
        exit 1
    fi

    message "NameNode non initialise et dossier vide: formatage unique."
    hdfs namenode -format
}

require_command hdfs
require_command yarn
require_command start-dfs.sh
require_command start-yarn.sh
require_command jps

message "Verification SSH local"
if ! command -v sshd >/dev/null 2>&1; then
    printf 'openssh-server est absent. Executer: sudo apt update && sudo apt install openssh-server -y\n'
    exit 1
fi

if command -v service >/dev/null 2>&1; then
    if ! service ssh status >/dev/null 2>&1; then
        if sudo -n true >/dev/null 2>&1; then
            sudo service ssh start
        else
            printf 'Le service SSH ne semble pas actif et sudo demande un mot de passe.\n'
            printf 'Executer: sudo service ssh start\n'
            exit 1
        fi
    fi
fi

ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new localhost "echo SSH_OK"

safe_format_if_needed

message "Demarrage HDFS"
start-dfs.sh

message "Demarrage YARN"
start-yarn.sh

message "Attente courte pour laisser les services se stabiliser"
sleep 5

message "Processus Java detectes"
jps

for process in NameNode DataNode SecondaryNameNode ResourceManager NodeManager; do
    if ! jps | awk '{print $2}' | grep -qx "$process"; then
        printf 'Processus manquant: %s\n' "$process"
        exit 1
    fi
done

message "Rapport HDFS"
hdfs dfsadmin -report

message "Noeuds YARN"
yarn node -list

message "Cluster Hadoop demarre et verifie."
