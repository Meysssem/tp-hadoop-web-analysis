# Commandes Utilisées

Ce document regroupe les commandes du TP, leur rôle et le résultat attendu.

## 1. Environnement

```bash
whoami
```
Rôle : vérifier l'utilisateur Linux. Résultat attendu : `meyssem`.

```bash
pwd
```
Rôle : afficher le dossier courant.

```bash
uname -a
lsb_release -a
```
Rôle : vérifier Ubuntu sous WSL.

```bash
java -version
javac -version
$JAVA_HOME/bin/javac -version
```
Rôle : vérifier Java. Résultat attendu pour le TP : Java 8 via `JAVA_HOME`.

```bash
echo "$JAVA_HOME"
echo "$HADOOP_HOME"
hadoop version
which hadoop
which hdfs
which yarn
```
Rôle : vérifier Hadoop et les variables d'environnement.

## 2. SSH

```bash
sudo apt update
sudo apt install openssh-server -y
sudo service ssh start
sudo service ssh status
```
Rôle : installer et démarrer le serveur SSH local. Résultat attendu : service actif.

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
test -f ~/.ssh/id_rsa || ssh-keygen -t rsa -P '' -f ~/.ssh/id_rsa
grep -qxF "$(cat ~/.ssh/id_rsa.pub)" ~/.ssh/authorized_keys 2>/dev/null || cat ~/.ssh/id_rsa.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
ssh -o StrictHostKeyChecking=accept-new localhost "echo SSH_OK"
```
Rôle : configurer la connexion SSH sans mot de passe vers `localhost`. Résultat attendu : `SSH_OK`.

## 3. Cluster Hadoop

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/verify_environment.sh
```
Rôle : vérifier automatiquement l'environnement.

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/start_cluster.sh
```
Rôle : démarrer SSH si possible, initialiser le NameNode seulement si nécessaire, puis démarrer HDFS et YARN.

```bash
jps
```
Rôle : vérifier les processus Java Hadoop. Résultat attendu : `NameNode`, `DataNode`, `SecondaryNameNode`, `ResourceManager`, `NodeManager`.

```bash
hdfs dfsadmin -report
yarn node -list
```
Rôle : vérifier HDFS et YARN.

## 4. HDFS

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/upload_to_hdfs.sh
```
Rôle : créer les dossiers HDFS du TP et envoyer les fichiers brut/normalisés.

```bash
hdfs dfs -ls -R /user/meyssem/tp_bigdata
hdfs dfs -du -h /user/meyssem/tp_bigdata
hdfs dfs -cat /user/meyssem/tp_bigdata/processed/tweets_normalized.tsv | head
```
Rôle : vérifier les fichiers dans HDFS.

## 5. Dataset

```bash
python3 /home/meyssem/tp-hadoop-web-analysis/scripts/prepare_dataset.py
```
Rôle : normaliser le CSV brut et produire un CSV/TSV propre.

Résultat obtenu avec `dataset/raw/covid19_tweets.csv` : 179 108 enregistrements lus, 179 108 enregistrements écrits, 0 ligne rejetée.

## 6. MapReduce

```bash
cd /home/meyssem/tp-hadoop-web-analysis/mapreduce
JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64 mvn clean package
```
Rôle : compiler le projet Java en JAR.

```bash
jar tf target/tweet-analysis-1.0.0.jar | head
```
Rôle : vérifier le contenu du JAR.

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/run_mapreduce.sh
```
Rôle : exécuter les trois jobs sur HDFS/YARN et copier les résultats locaux.

## 7. YARN

```bash
yarn application -list
yarn application -list -appStates FINISHED
```
Rôle : suivre les applications MapReduce.

## 8. Hive

Installation utilisateur réalisée sans `sudo` :

```bash
cd /tmp
wget https://archive.apache.org/dist/hive/hive-3.1.3/apache-hive-3.1.3-bin.tar.gz
tar -xzf apache-hive-3.1.3-bin.tar.gz
mkdir -p /home/meyssem/.local
mv apache-hive-3.1.3-bin /home/meyssem/.local/
ln -sfn /home/meyssem/.local/apache-hive-3.1.3-bin /home/meyssem/.local/hive
```

Correctif de compatibilité Guava entre Hive et Hadoop :

```bash
mkdir -p /home/meyssem/.local/hive/lib/original-guava
find /home/meyssem/.local/hive/lib -maxdepth 1 -name "guava-*.jar" -exec mv -n {} /home/meyssem/.local/hive/lib/original-guava/ \;
cp /usr/local/hadoop/share/hadoop/common/lib/guava-27.0-jre.jar /home/meyssem/.local/hive/lib/
```

```bash
env -u DEBUG HIVE_HOME=/home/meyssem/.local/hive PATH="/home/meyssem/.local/hive/bin:$PATH" hive --version
```
Rôle : vérifier l'installation Hive. Résultat obtenu : Hive 3.1.3.

```bash
cd /home/meyssem/tp-hadoop-web-analysis/hive/metastore
env -u DEBUG HIVE_HOME=/home/meyssem/.local/hive PATH="/home/meyssem/.local/hive/bin:$PATH" schematool -dbType derby -initSchema
```
Rôle : initialiser le metastore Derby une seule fois. Le script `run_hive.sh` le fait automatiquement si nécessaire.

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/run_hive.sh
```
Rôle : exécuter `hive/full_analysis.sql` et sauvegarder les sorties.

Résultat obtenu : requêtes Hive terminées avec succès, voir `results/hive/hive-summary.txt`.

## 9. Arrêt Du Cluster

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/stop_cluster.sh
```
Rôle : arrêter YARN puis HDFS.

## 10. Diagnostic

```bash
hdfs getconf -confKey fs.defaultFS
hdfs getconf -confKey dfs.namenode.name.dir
hdfs getconf -confKey dfs.datanode.data.dir
tail -n 100 $HADOOP_HOME/logs/*namenode*.log
tail -n 100 $HADOOP_HOME/logs/*datanode*.log
tail -n 100 $HADOOP_HOME/logs/*resourcemanager*.log
tail -n 100 $HADOOP_HOME/logs/*nodemanager*.log
```
Rôle : comprendre une erreur de configuration ou de service.
