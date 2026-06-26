# Rapport - TP Big Data : Analyse De Donnees Web Avec Hadoop

## 1. Page De Garde

Établissement : ESI  
Module : Big Data / Donnees massives  
Titre : TP Big Data - Analyse de donnees Web avec Hadoop  
Étudiante : Meyssem Chekman  
Annee universitaire : 2025-2026  

## 2. Introduction

Le Big Data regroupe les methodes permettant de stocker, traiter et analyser de grands volumes de donnees. Les donnees issues du Web, comme les tweets, sont souvent volumineuses, semi-structurees et difficiles a exploiter avec des outils classiques.

L'objectif de ce TP est de construire une chaine de traitement complete avec Hadoop. Le dataset officiel fourni par le professeur contient des tweets lies a la COVID-19. La chaine realisee couvre la preparation du dataset, son stockage dans HDFS, le traitement MapReduce, l'analyse Hive et la collecte des resultats.

Chaine de traitement :

```text
Dataset officiel
    |
Nettoyage Python
    |
HDFS
    |-- MapReduce Java
    |      |-- Nombre total de tweets
    |      |-- Occurrences de #COVID19
    |      |-- Frequence des hashtags
    |
    |-- Apache Hive
           |-- Nombre total de tweets
           |-- Tweets par date
           |-- Top hashtags
```

## 3. Presentation D'Apache Hadoop

Apache Hadoop est un framework open source destine au stockage et au traitement distribue de grandes quantites de donnees. Il repose principalement sur HDFS, MapReduce et YARN.

HDFS est le systeme de fichiers distribue de Hadoop. Il stocke les fichiers sous forme de blocs et les repartit sur les DataNodes. Dans ce TP, Hadoop est utilise en mode pseudo-distribue : tous les services tournent sur une seule machine, mais ils communiquent comme dans un cluster.

MapReduce est le modele de programmation utilise pour traiter les donnees. La phase Map lit les lignes et produit des paires cle-valeur. La phase Reduce regroupe les valeurs par cle et calcule les resultats finaux.

YARN est le gestionnaire de ressources. Il lance et surveille les applications MapReduce sur le cluster.

## 4. Environnement De Travail

L'environnement utilise est Ubuntu sous WSL. Le cluster pseudo-distribue mononoeud fonctionne correctement.

Versions et etat valides :

- Java : OpenJDK 8, version `1.8.0_492` ;
- Hadoop : Apache Hadoop `3.4.1` ;
- Maven : Apache Maven `3.8.7` ;
- Hive : Apache Hive `3.1.3`, installe dans `/home/meyssem/.local/hive` ;
- HDFS : 1 DataNode vivant ;
- YARN : 1 NodeManager en etat `RUNNING` ;
- systeme de fichiers par defaut : `hdfs://localhost:9000`.

Les preuves d'execution sont sauvegardees dans `results/logs/cluster-status.txt`.

[CAPTURE 1 - Version Java]  
[CAPTURE 2 - Version Hadoop]  
[CAPTURE 3 - SSH local fonctionnel]  
[CAPTURE 4 - Processus Hadoop]  
[CAPTURE 5 - Interface YARN avec Active Nodes = 1]  
[CAPTURE 6 - Interface HDFS avec un DataNode en service]  

## 5. Dataset Utilise

Le dataset officiel utilise est :

```text
dataset/raw/covid19_tweets.csv
```

Ce fichier est conserve sans modification. Aucun dataset de demonstration n'a ete cree, et aucun autre dataset n'a ete utilise pour produire les resultats.

Colonnes originales principales :

- `date`
- `text`
- `hashtags`
- `source`
- `is_retweet`
- informations de profil utilisateur

Le script `scripts/prepare_dataset.py` detecte les colonnes utiles, nettoie les textes et produit deux fichiers normalises :

- `dataset/processed/tweets_normalized.csv` pour Hive ;
- `dataset/processed/tweets_normalized.tsv` pour MapReduce.

Resultats de preparation :

- enregistrements lus : 179 108 ;
- enregistrements ecrits : 179 108 ;
- enregistrements rejetes : 0 ;
- tweets avec au moins un hashtag : 127 851 ;
- hashtags extraits : 265 447.

Les hashtags sont convertis en minuscules. Les retours a la ligne internes aux tweets sont supprimes pour produire des fichiers exploitables par Hadoop.

## 6. Stockage Dans HDFS

Le script `scripts/upload_to_hdfs.sh` cree les dossiers HDFS du TP et envoie les fichiers necessaires :

```text
/user/meyssem/tp_bigdata/raw
/user/meyssem/tp_bigdata/processed
/user/meyssem/tp_bigdata/mapreduce-output
/user/meyssem/tp_bigdata/hive/tweets_csv
```

Fichiers charges :

- `/user/meyssem/tp_bigdata/raw/covid19_tweets.csv`
- `/user/meyssem/tp_bigdata/processed/tweets_normalized.csv`
- `/user/meyssem/tp_bigdata/processed/tweets_normalized.tsv`
- `/user/meyssem/tp_bigdata/hive/tweets_csv/tweets_normalized.csv`

La verification HDFS est sauvegardee dans `results/logs/hdfs-content.txt`.

[CAPTURE 7 - Rapport HDFS avec un Live DataNode]  
[CAPTURE 8 - Liste HDFS du dossier du TP]  
[CAPTURE 9 - Apercu du TSV normalise dans HDFS]  

## 7. Traitements MapReduce

Le code MapReduce est place dans `mapreduce/src/main/java/dz/esi/bdda/`.

Classes fournies :

- `TotalTweetCount` : compte le nombre total de tweets ;
- `SpecificHashtagCount` : compte les occurrences exactes d'un hashtag, par exemple `#COVID19` ;
- `HashtagFrequency` : calcule la frequence de tous les hashtags ;
- `TweetAnalysisDriver` : lance le job demande.

Le projet est compile avec Maven :

```text
mapreduce/target/tweet-analysis-1.0.0.jar
```

Les trois jobs ont ete executes sur HDFS/YARN avec succes. Les applications YARN terminees sont :

- `application_1782338655592_0001` : comptage total ;
- `application_1782338655592_0002` : comptage du hashtag `#covid19` ;
- `application_1782338655592_0003` : frequence des hashtags.

## 8. Resultats MapReduce

Les resultats MapReduce sont sauvegardes dans `results/mapreduce/`.

Nombre total de tweets :

```text
TOTAL_TWEETS    179108
```

Occurrences de `#COVID19` :

```text
#covid19        100009
```

Dix premiers hashtags par frequence :

| Hashtag | Occurrences |
|---|---:|
| `#covid19` | 100 009 |
| `#coronavirus` | 10 174 |
| `#covid` | 1 636 |
| `#pandemic` | 1 624 |
| `#india` | 1 171 |
| `#corona` | 1 161 |
| `#trump` | 1 091 |
| `#lockdown` | 961 |
| `#coronaviruspandemic` | 882 |
| `#covid_19` | 826 |

[CAPTURE 10 - Job MapReduce termine dans YARN]  
[CAPTURE 11 - Resultat du nombre total de tweets]  
[CAPTURE 12 - Resultat du hashtag #COVID19]  

## 9. Analyses Hive

Hive 3.1.3 a ete installe dans le dossier utilisateur `/home/meyssem/.local/hive`. Le script `scripts/run_hive.sh` detecte cette installation, desactive la variable `DEBUG` qui declenchait un mode debug Java, initialise le metastore Derby si necessaire, puis execute `hive/full_analysis.sql`.

La table Hive externe lit le fichier CSV normalise dans HDFS :

```text
/user/meyssem/tp_bigdata/hive/tweets_csv
```

Table creee :

```sql
CREATE EXTERNAL TABLE tweets (
    tweet_id STRING,
    tweet_date STRING,
    tweet_text STRING,
    hashtags STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
LOCATION '/user/meyssem/tp_bigdata/hive/tweets_csv';
```

Les requetes Hive ont ete executees avec succes en mode MapReduce.

[CAPTURE 13 - Version Hive]  
[CAPTURE 14 - Table Hive tweets]  
[CAPTURE 15 - Resultats Hive]  

## 10. Resultats Hive

Les resultats Hive sont sauvegardes dans `results/hive/hive-analysis-output.txt` et resumes dans `results/hive/hive-summary.txt`.

Resultats principaux :

- nombre total de tweets : 179 108 ;
- occurrences de `#COVID19` : 100 009 ;
- tweets sans hashtag : 51 257 ;
- moyenne de hashtags par tweet : 1.4820 ;
- nombre de hashtags distincts : 37 604 ;
- longueur moyenne du texte : 130.0028 caracteres.

Tweets par date :

| Date | Tweets |
|---|---:|
| 2020-07-24 | 295 |
| 2020-07-25 | 16 881 |
| 2020-07-26 | 7 500 |
| 2020-07-27 | 7 500 |
| 2020-07-28 | 7 500 |
| 2020-07-29 | 2 780 |
| 2020-07-30 | 1 980 |
| 2020-07-31 | 7 500 |
| 2020-08-01 | 7 500 |
| 2020-08-02 | 7 500 |
| 2020-08-04 | 7 500 |
| 2020-08-06 | 7 214 |
| 2020-08-07 | 1 060 |
| 2020-08-08 | 7 500 |
| 2020-08-09 | 7 500 |
| 2020-08-10 | 4 891 |
| 2020-08-11 | 7 500 |
| 2020-08-12 | 7 500 |
| 2020-08-13 | 7 500 |
| 2020-08-14 | 7 500 |
| 2020-08-16 | 7 500 |
| 2020-08-17 | 7 500 |
| 2020-08-18 | 7 500 |
| 2020-08-22 | 11 555 |
| 2020-08-29 | 4 077 |
| 2020-08-30 | 8 375 |

Top hashtags hors `#COVID19` :

| Hashtag | Occurrences |
|---|---:|
| `#coronavirus` | 10 174 |
| `#covid` | 1 636 |
| `#pandemic` | 1 624 |
| `#india` | 1 171 |
| `#corona` | 1 161 |
| `#trump` | 1 091 |
| `#lockdown` | 961 |
| `#coronaviruspandemic` | 882 |
| `#covid_19` | 826 |
| `#wearamask` | 794 |

## 11. Comparaison MapReduce Et Hive

MapReduce demande plus de code Java, mais donne un controle precis sur le traitement. Il est adapte aux traitements repetables et aux calculs distribues ecrits explicitement.

Hive permet d'ecrire des analyses en SQL. Il est plus simple pour les requetes analytiques comme `COUNT`, `GROUP BY` et `ORDER BY`. Dans ce TP, les resultats Hive confirment les resultats MapReduce pour le nombre total de tweets et pour `#COVID19`.

## 12. Difficultes Rencontrees

1. `jps` ne montrait pas les processus Hadoop dans la session Codex, alors que HDFS et YARN repondaient. Solution : completer la preuve avec `ps -ef`, qui montre bien NameNode, DataNode, SecondaryNameNode, ResourceManager et NodeManager.
2. Les commandes HDFS/YARN etaient bloquees par le sandbox local. Solution : executer les commandes Hadoop avec permission hors sandbox.
3. Hive n'etait pas installe. Solution : installer Apache Hive 3.1.3 dans `/home/meyssem/.local/hive`.
4. Hive heritait de `DEBUG=release`, ce qui ouvrait un port debug Java et bloquait `hive --version`. Solution : `unset DEBUG` dans `scripts/run_hive.sh`.
5. Conflit Guava entre Hive et Hadoop. Solution : remplacer le Guava de Hive par le Guava fourni avec Hadoop.
6. Le CSV contient des retours a la ligne dans certains tweets. Solution : utiliser le module Python `csv` et produire un TSV normalise pour MapReduce.

## 13. Conclusion

La chaine complete du TP est finalisee. Le dataset officiel `covid19_tweets.csv` a ete normalise, charge dans HDFS, traite par MapReduce et analyse par Hive. Les resultats principaux sont coherents entre MapReduce et Hive : 179 108 tweets et 100 009 occurrences de `#COVID19`.

Les fichiers de preuve et de resultat sont disponibles dans `results/`, et le code MapReduce ainsi que les scripts Hive sont fournis dans le projet.

## 14. Annexes

- commandes utilisees : `docs/commandes-utilisees.md`
- captures a prendre : `docs/captures-a-prendre.md`
- checklist des livrables : `docs/checklist-livrables.md`
- resume final : `results/final-summary.txt`
