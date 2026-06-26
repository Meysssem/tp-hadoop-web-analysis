# Dataset du TP

## Source

Le fichier brut officiel fourni par le professeur est :

```text
dataset/raw/covid19_tweets.csv
```

Ce fichier est utilise exclusivement pour le TP. Il n'a pas ete modifie. Aucun dataset de demonstration n'est utilise et aucun autre dataset n'est telecharge pour produire les resultats.

Informations verifiees :

- taille locale : 68 713 814 octets ;
- format : CSV ;
- encodage detecte : `utf-8-sig` ;
- separateur detecte : virgule `,` ;
- lignes physiques dans le fichier brut : 375 824 ;
- enregistrements CSV lus par le script : 179 108.

La difference entre les lignes physiques et les enregistrements vient des retours a la ligne presents dans certains tweets. Le module Python `csv` gere correctement ce cas.

## Colonnes Originales

- `user_name`
- `user_location`
- `user_description`
- `user_created`
- `user_followers`
- `user_friends`
- `user_favourites`
- `user_verified`
- `date`
- `text`
- `hashtags`
- `source`
- `is_retweet`

Colonnes utilisees pour le TP :

- identifiant : numero de ligne, car aucune colonne `id` dediee n'est presente ;
- date : `date` ;
- texte : `text` ;
- hashtags : `hashtags`, completee par l'extraction depuis le texte.

## Volume Normalise

- enregistrements lus : 179 108 ;
- enregistrements normalises ecrits : 179 108 ;
- enregistrements rejetes : 0 ;
- tweets avec au moins un hashtag : 127 851 ;
- hashtags extraits : 265 447.

## Nettoyage

Le script `scripts/prepare_dataset.py` effectue les operations suivantes :

- lecture CSV avec gestion des guillemets, virgules internes et retours a la ligne ;
- detection des colonnes importantes ;
- suppression des retours a la ligne dans les tweets ;
- conversion des dates au format `YYYY-MM-DD` ;
- lecture de la colonne `hashtags` officielle quand elle est presente ;
- extraction complementaire des hashtags avec une expression reguliere ;
- conversion des hashtags en minuscules ;
- generation d'un CSV normalise pour Hive ;
- generation d'un TSV normalise pour MapReduce.

## Fichiers Produits

- `dataset/raw/covid19_tweets.csv` : fichier brut officiel conserve sans modification.
- `dataset/processed/tweets_normalized.csv` : fichier normalise pour Hive.
- `dataset/processed/tweets_normalized.tsv` : fichier normalise pour MapReduce.
- `results/logs/dataset-summary.txt` : resume de preparation du dataset.
