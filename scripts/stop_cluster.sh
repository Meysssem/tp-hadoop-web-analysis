#!/usr/bin/env bash
set -euo pipefail

export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-8-openjdk-amd64}"
export HADOOP_HOME="${HADOOP_HOME:-/usr/local/hadoop}"
export PATH="$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$PATH"

printf 'Arret de YARN...\n'
stop-yarn.sh

printf 'Arret de HDFS...\n'
stop-dfs.sh

printf 'Processus restants:\n'
jps
