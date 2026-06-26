# Captures à Prendre

## Environnement Et Cluster

1. Terminal avec `java -version`.  
   Légende : Figure 1 - Version Java montrant l'utilisation d'OpenJDK 8 pour Hadoop.

2. Terminal avec `hadoop version`.  
   Légende : Figure 2 - Version Apache Hadoop 3.4.1 utilisée dans le TP.

3. Terminal avec `ssh localhost "echo SSH_OK"`.  
   Légende : Figure 3 - Connexion SSH locale fonctionnelle, nécessaire au démarrage des services Hadoop.

4. Terminal avec `jps` ou `ps -ef | grep -E 'NameNode|DataNode|SecondaryNameNode|ResourceManager|NodeManager'`.  
   Légende : Figure 4 - Processus Hadoop actifs dans le cluster pseudo-distribué.

5. Terminal avec `hdfs dfsadmin -report`.  
   Légende : Figure 5 - Rapport HDFS indiquant un DataNode vivant.

6. Interface NameNode : http://localhost:9870  
   Légende : Figure 6 - Interface Web du NameNode montrant un DataNode en service.

7. Interface ResourceManager : http://localhost:8088  
   Légende : Figure 7 - Interface Web YARN montrant un noeud actif en état RUNNING.

## Dataset Et HDFS

8. Terminal avec `python3 scripts/prepare_dataset.py`.  
   Légende : Figure 8 - Normalisation du dataset officiel `covid19_tweets.csv`.

9. Terminal avec `hdfs dfs -ls -R /user/meyssem/tp_bigdata`.  
   Légende : Figure 9 - Fichiers bruts et normalisés stockés dans HDFS.

10. Terminal avec `hdfs dfs -cat /user/meyssem/tp_bigdata/processed/tweets_normalized.tsv | head`.  
    Légende : Figure 10 - Aperçu du TSV normalisé utilisé comme entrée MapReduce.

11. Interface NameNode affichant `/user/meyssem/tp_bigdata/raw/covid19_tweets.csv`.  
    Légende : Figure 11 - Dataset officiel chargé dans HDFS sans modification du fichier brut local.

## MapReduce

12. Terminal avec `mvn clean package`.  
    Légende : Figure 12 - Compilation Maven réussie du projet MapReduce.

13. Interface YARN avec les applications MapReduce terminées.  
    Légende : Figure 13 - Jobs MapReduce terminés avec l'état SUCCEEDED.

14. Terminal ou fichier `results/mapreduce/mapreduce-summary.txt` montrant `TOTAL_TWEETS 179108`.  
    Légende : Figure 14 - Résultat MapReduce du nombre total de tweets.

15. Terminal ou fichier `results/mapreduce/mapreduce-summary.txt` montrant `#covid19 100009`.  
    Légende : Figure 15 - Résultat MapReduce du nombre d'occurrences du hashtag `#COVID19`.

16. Terminal montrant le top des hashtags.  
    Légende : Figure 16 - Hashtags les plus fréquents calculés avec MapReduce.

## Hive

17. Terminal avec `hive --version`.  
    Légende : Figure 17 - Version Apache Hive 3.1.3 utilisée pour les analyses SQL.

18. Terminal montrant `SHOW TABLES` ou `DESCRIBE FORMATTED tweets`.  
    Légende : Figure 18 - Table Hive externe `tweets` pointant vers les données normalisées dans HDFS.

19. Fichier `results/hive/hive-analysis-output.txt` montrant `total_tweets 179108`.  
    Légende : Figure 19 - Résultat Hive du nombre total de tweets.

20. Fichier `results/hive/hive-analysis-output.txt` montrant les tweets par date.  
    Légende : Figure 20 - Répartition du nombre de tweets par date avec Hive.

21. Fichier `results/hive/hive-analysis-output.txt` montrant le top 20 des hashtags.  
    Légende : Figure 21 - Hashtags les plus fréquents calculés avec Hive.

22. Fichier `results/hive/hive-analysis-output.txt` montrant `#covid19 100009`.  
    Légende : Figure 22 - Résultat Hive du nombre d'occurrences exactes de `#COVID19`.

## Résultats Finaux

23. Fichier `results/final-summary.txt`.  
    Légende : Figure 23 - Résumé final regroupant environnement, HDFS, MapReduce et Hive.
