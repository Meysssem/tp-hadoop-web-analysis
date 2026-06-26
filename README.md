# TP Big Data - Analyse De Donnees Web Avec Hadoop

Projet universitaire de Big Data realise avec Hadoop en mode pseudo-distribue.  
Le but est de construire une chaine complete d'analyse de tweets COVID-19 :

```text
Dataset officiel
    |
Preparation et nettoyage Python
    |
Stockage HDFS
    |
    |-- Traitements MapReduce Java
    |-- Analyses SQL avec Hive
    |
Collecte des resultats et redaction du rapport
```

## Sommaire

- [Objectifs du projet](#objectifs-du-projet)
- [Dataset utilise](#dataset-utilise)
- [Architecture du projet](#architecture-du-projet)
- [Environnement valide](#environnement-valide)
- [Structure des dossiers](#structure-des-dossiers)
- [Pipeline d'execution](#pipeline-dexecution)
- [Traitements MapReduce](#traitements-mapreduce)
- [Analyses Hive](#analyses-hive)
- [Resultats obtenus](#resultats-obtenus)
- [Fichiers importants](#fichiers-importants)
- [Problemes rencontres et solutions](#problemes-rencontres-et-solutions)
- [Captures et rapport](#captures-et-rapport)

## Objectifs Du Projet

Le TP demande de realiser une analyse de donnees Web avec Hadoop. Les objectifs couverts par ce projet sont :

- verifier un environnement Hadoop pseudo-distribue mononoeud ;
- preparer et nettoyer un dataset de tweets COVID-19 ;
- conserver les donnees brutes separees des donnees traitees ;
- stocker le dataset brut et les fichiers normalises dans HDFS ;
- ecrire et executer du code MapReduce en Java ;
- compter le nombre total de tweets ;
- compter les occurrences d'un hashtag precis, ici `#COVID19` ;
- calculer la frequence des hashtags ;
- creer une table externe Hive ;
- executer des requetes SQL Hive ;
- produire les resultats et les journaux d'execution ;
- preparer le rapport final et la liste des captures d'ecran.

## Dataset Utilise

Le seul fichier brut utilise est le dataset officiel fourni par le professeur :

```text
dataset/raw/covid19_tweets.csv
```

Contraintes respectees :

- le fichier brut original n'est pas modifie ;
- aucun dataset de demonstration n'est cree ;
- aucun autre dataset n'est telecharge pour produire les resultats ;
- le script `scripts/prepare_dataset.py` refuse explicitement tout autre fichier d'entree.

Colonnes utiles detectees :

- date : `date` ;
- texte : `text` ;
- hashtags : `hashtags` ;
- identifiant : numero de ligne, car le fichier ne contient pas de colonne `id` dediee.

Resultats de normalisation :

| Mesure | Valeur |
|---|---:|
| Enregistrements lus | 179 108 |
| Enregistrements ecrits | 179 108 |
| Enregistrements rejetes | 0 |
| Tweets avec au moins un hashtag | 127 851 |
| Hashtags extraits | 265 447 |

Fichiers produits :

```text
dataset/processed/tweets_normalized.csv
dataset/processed/tweets_normalized.tsv
results/logs/dataset-summary.txt
```

Le CSV normalise est utilise par Hive. Le TSV normalise est utilise par MapReduce afin d'eviter les problemes lies aux virgules et aux guillemets dans les textes.

## Architecture Du Projet

```text
/home/meyssem/tp-hadoop-web-analysis/
|-- config/hadoop/          Copies des fichiers de configuration Hadoop
|-- dataset/raw/            Dataset brut officiel
|-- dataset/processed/      Fichiers normalises CSV et TSV
|-- docs/                   Rapport, checklist, captures, commandes
|-- hive/                   Scripts SQL Hive et metastore Derby local
|-- mapreduce/              Projet Maven Java MapReduce
|-- results/                Resultats, journaux et resumes
|-- screenshots/            Dossier prevu pour les captures
|-- scripts/                Scripts reproductibles du TP
`-- README.md
```

## Environnement Valide

Environnement utilise :

- Ubuntu sous WSL ;
- Java 8 : OpenJDK `1.8.0_492` ;
- Hadoop : `3.4.1` ;
- Maven : `3.8.7` ;
- Hive : `3.1.3`, installe dans `/home/meyssem/.local/hive` ;
- HDFS : 1 DataNode vivant ;
- YARN : 1 NodeManager en etat `RUNNING` ;
- systeme de fichiers par defaut : `hdfs://localhost:9000`.

Les details de validation sont sauvegardes dans :

```text
results/logs/cluster-status.txt
```

## Structure Des Dossiers HDFS

Les donnees du TP sont placees dans HDFS sous :

```text
/user/meyssem/tp_bigdata/
|-- raw/covid19_tweets.csv
|-- processed/tweets_normalized.csv
|-- processed/tweets_normalized.tsv
|-- hive/tweets_csv/tweets_normalized.csv
`-- mapreduce-output/
    |-- total/
    |-- covid19/
    `-- hashtags/
```

## Pipeline D'Execution

Les scripts sont concus pour etre relances sans recreer manuellement les dossiers.

### 1. Verifier l'environnement

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/verify_environment.sh
```

Ce script verifie Java, Hadoop, les fichiers de configuration, les chemins HDFS locaux, SSH et les processus Java.

### 2. Demarrer le cluster

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/start_cluster.sh
```

Important : le NameNode ne doit pas etre reformate si le cluster fonctionne deja.

### 3. Normaliser le dataset

```bash
python3 /home/meyssem/tp-hadoop-web-analysis/scripts/prepare_dataset.py
```

Operations principales :

- lecture CSV avec le module standard Python `csv` ;
- detection des colonnes pertinentes ;
- nettoyage des retours a la ligne ;
- conversion des dates au format `YYYY-MM-DD` ;
- extraction et normalisation des hashtags ;
- generation des fichiers CSV et TSV normalises.

### 4. Charger les donnees dans HDFS

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/upload_to_hdfs.sh
```

Ce script envoie :

- le dataset brut officiel dans `raw/` ;
- les fichiers normalises dans `processed/` ;
- le CSV normalise dans le dossier Hive.

### 5. Compiler MapReduce

```bash
cd /home/meyssem/tp-hadoop-web-analysis/mapreduce
mvn clean package
```

Le JAR produit localement est :

```text
mapreduce/target/tweet-analysis-1.0.0.jar
```

### 6. Executer MapReduce

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/run_mapreduce.sh
```

Sorties locales :

```text
results/mapreduce/total/part-r-00000
results/mapreduce/covid19/part-r-00000
results/mapreduce/hashtags/part-r-00000
results/mapreduce/mapreduce-summary.txt
```

### 7. Executer Hive

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/run_hive.sh
```

Sorties locales :

```text
results/hive/hive-analysis-output.txt
results/hive/hive-summary.txt
results/logs/hive-errors.log
```

### 8. Collecter le resume final

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/collect_results.sh
```

Le resume final est genere dans :

```text
results/final-summary.txt
```

## Traitements MapReduce

Le code Java est dans :

```text
mapreduce/src/main/java/dz/esi/bdda/
```

Classes principales :

| Classe | Role |
|---|---|
| `TotalTweetCount` | Compte les tweets normalises |
| `SpecificHashtagCount` | Compte les occurrences exactes d'un hashtag |
| `HashtagFrequency` | Calcule la frequence de tous les hashtags |
| `TweetAnalysisDriver` | Point d'entree permettant de lancer les jobs |

Jobs executes :

```text
total      -> nombre total de tweets
specific   -> occurrences de #COVID19
hashtags   -> frequence globale des hashtags
```

## Analyses Hive

Les scripts SQL sont dans :

```text
hive/create_tables.sql
hive/analyses.sql
hive/full_analysis.sql
```

La table externe Hive `tweets` lit le CSV normalise dans HDFS :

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

Analyses realisees :

- nombre total de tweets ;
- tweets par date ;
- top 20 des hashtags ;
- occurrences exactes de `#COVID19` ;
- tweets sans hashtag ;
- moyenne de hashtags par tweet ;
- top 10 des dates les plus presentes ;
- nombre de hashtags distincts ;
- longueur moyenne des textes ;
- top 20 des hashtags hors `#COVID19`.

## Resultats Obtenus

### Resultats MapReduce

| Indicateur | Valeur |
|---|---:|
| Nombre total de tweets | 179 108 |
| Occurrences de `#COVID19` | 100 009 |

Top hashtags MapReduce :

| Rang | Hashtag | Occurrences |
|---:|---|---:|
| 1 | `#covid19` | 100 009 |
| 2 | `#coronavirus` | 10 174 |
| 3 | `#covid` | 1 636 |
| 4 | `#pandemic` | 1 624 |
| 5 | `#india` | 1 171 |
| 6 | `#corona` | 1 161 |
| 7 | `#trump` | 1 091 |
| 8 | `#lockdown` | 961 |
| 9 | `#coronaviruspandemic` | 882 |
| 10 | `#covid_19` | 826 |

### Resultats Hive

| Indicateur | Valeur |
|---|---:|
| Nombre total de tweets | 179 108 |
| Occurrences de `#COVID19` | 100 009 |
| Tweets sans hashtag | 51 257 |
| Moyenne de hashtags par tweet | 1.4820 |
| Hashtags distincts | 37 604 |
| Longueur moyenne du texte | 130.0028 caracteres |

Top 5 des dates :

| Date | Tweets |
|---|---:|
| 2020-07-25 | 16 881 |
| 2020-08-22 | 11 555 |
| 2020-08-30 | 8 375 |
| 2020-08-02 | 7 500 |
| 2020-08-01 | 7 500 |

Les resultats MapReduce et Hive concordent pour les deux indicateurs principaux : nombre total de tweets et occurrences de `#COVID19`.

## Fichiers Importants

| Fichier | Description |
|---|---|
| `scripts/prepare_dataset.py` | Nettoyage et normalisation du dataset |
| `scripts/upload_to_hdfs.sh` | Chargement HDFS |
| `scripts/run_mapreduce.sh` | Execution des jobs MapReduce |
| `scripts/run_hive.sh` | Execution des analyses Hive |
| `scripts/collect_results.sh` | Collecte finale des resultats |
| `mapreduce/src/main/java/dz/esi/bdda/*.java` | Code MapReduce Java |
| `hive/full_analysis.sql` | Script SQL complet |
| `results/mapreduce/mapreduce-summary.txt` | Resume MapReduce |
| `results/hive/hive-summary.txt` | Resume Hive |
| `results/final-summary.txt` | Resume final du TP |
| `docs/rapport-tp.md` | Rapport en Markdown |
| `docs/captures-a-prendre.md` | Liste des captures et legendes |

## Problemes Rencontres Et Solutions

| Probleme | Solution |
|---|---|
| Le dataset contient des retours a la ligne dans certains tweets | Utilisation du module Python `csv` au lieu d'un decoupage manuel |
| Le fichier ne contient pas d'identifiant tweet dedie | Utilisation du numero de ligne comme `tweet_id` |
| Plusieurs CSV existaient dans le dossier brut | Verrouillage explicite sur `dataset/raw/covid19_tweets.csv` |
| Les commandes Hadoop necessitent un cluster actif | Scripts dedies pour verifier, demarrer et interroger HDFS/YARN |
| Hive n'etait pas installe au depart | Installation locale de Hive 3.1.3 dans `/home/meyssem/.local/hive` |
| Hive heritait d'une variable `DEBUG` bloquante | `scripts/run_hive.sh` execute `unset DEBUG` |
| Conflit Guava entre Hive et Hadoop | Utilisation du JAR Guava compatible fourni par Hadoop |

## Captures Et Rapport

Le rapport complet est disponible dans :

```text
docs/rapport-tp.md
```

La liste des captures a prendre avec leurs legendes est disponible dans :

```text
docs/captures-a-prendre.md
```

Les captures attendues couvrent :

- versions Java, Hadoop et Hive ;
- processus Hadoop ;
- interface HDFS ;
- interface YARN ;
- chargement HDFS ;
- jobs MapReduce termines ;
- table Hive ;
- resultats Hive et MapReduce.

## Relancer Le Projet

Ordre recommande :

```bash
/home/meyssem/tp-hadoop-web-analysis/scripts/verify_environment.sh
/home/meyssem/tp-hadoop-web-analysis/scripts/start_cluster.sh
python3 /home/meyssem/tp-hadoop-web-analysis/scripts/prepare_dataset.py
/home/meyssem/tp-hadoop-web-analysis/scripts/upload_to_hdfs.sh
cd /home/meyssem/tp-hadoop-web-analysis/mapreduce && mvn clean package
/home/meyssem/tp-hadoop-web-analysis/scripts/run_mapreduce.sh
/home/meyssem/tp-hadoop-web-analysis/scripts/run_hive.sh
/home/meyssem/tp-hadoop-web-analysis/scripts/collect_results.sh
```
