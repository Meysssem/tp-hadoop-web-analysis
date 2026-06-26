SET hive.execution.engine=mr;
SET hive.cli.print.header=true;
SET hive.resultset.use.unique.column.names=false;

CREATE DATABASE IF NOT EXISTS tp_bigdata;
USE tp_bigdata;

DROP TABLE IF EXISTS tweets;

CREATE EXTERNAL TABLE IF NOT EXISTS tweets (
    tweet_id STRING,
    tweet_date STRING,
    tweet_text STRING,
    hashtags STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES (
    "separatorChar" = ",",
    "quoteChar" = "\"",
    "escapeChar" = "\\"
)
STORED AS TEXTFILE
LOCATION '/user/meyssem/tp_bigdata/hive/tweets_csv'
TBLPROPERTIES ("skip.header.line.count"="1");

SELECT 'VERIFICATION - Bases Hive' AS section;
SHOW DATABASES;

SELECT 'VERIFICATION - Tables Hive' AS section;
SHOW TABLES;

SELECT 'VERIFICATION - Description de la table tweets' AS section;
DESCRIBE FORMATTED tweets;

SELECT 'VERIFICATION - Apercu des tweets' AS section;
SELECT * FROM tweets LIMIT 10;

SELECT 'ANALYSE 1 - Nombre total de tweets' AS section;
SELECT COUNT(*) AS total_tweets
FROM tweets;

SELECT 'ANALYSE 2 - Nombre de tweets par date' AS section;
SELECT tweet_date, COUNT(*) AS nombre_tweets
FROM tweets
WHERE tweet_date IS NOT NULL
  AND TRIM(tweet_date) <> ''
GROUP BY tweet_date
ORDER BY tweet_date;

SELECT 'ANALYSE 3 - Top 20 des hashtags' AS section;
SELECT hashtag, COUNT(*) AS occurrences
FROM (
    SELECT LOWER(TRIM(tag)) AS hashtag
    FROM tweets
    LATERAL VIEW EXPLODE(SPLIT(hashtags, '\\s+')) h AS tag
    WHERE hashtags IS NOT NULL
      AND TRIM(hashtags) <> ''
) x
WHERE hashtag <> ''
GROUP BY hashtag
ORDER BY occurrences DESC
LIMIT 20;

SELECT 'ANALYSE 4 - Occurrences exactes de #COVID19' AS section;
SELECT hashtag, COUNT(*) AS occurrences
FROM (
    SELECT LOWER(TRIM(tag)) AS hashtag
    FROM tweets
    LATERAL VIEW EXPLODE(SPLIT(hashtags, '\\s+')) h AS tag
    WHERE hashtags IS NOT NULL
      AND TRIM(hashtags) <> ''
) x
WHERE hashtag = '#covid19'
GROUP BY hashtag;

SELECT 'BONUS - Tweets sans hashtag' AS section;
SELECT COUNT(*) AS tweets_sans_hashtag
FROM tweets
WHERE hashtags IS NULL
   OR TRIM(hashtags) = '';

SELECT 'BONUS - Nombre moyen de hashtags par tweet' AS section;
SELECT AVG(CASE
    WHEN hashtags IS NULL OR TRIM(hashtags) = '' THEN 0
    ELSE SIZE(SPLIT(TRIM(hashtags), '\\s+'))
END) AS moyenne_hashtags_par_tweet
FROM tweets;

SELECT 'BONUS - Top 10 des dates avec le plus de tweets' AS section;
SELECT tweet_date, COUNT(*) AS nombre_tweets
FROM tweets
WHERE tweet_date IS NOT NULL
  AND TRIM(tweet_date) <> ''
GROUP BY tweet_date
ORDER BY nombre_tweets DESC
LIMIT 10;

SELECT 'BONUS - Nombre de hashtags distincts' AS section;
SELECT COUNT(DISTINCT hashtag) AS hashtags_distincts
FROM (
    SELECT LOWER(TRIM(tag)) AS hashtag
    FROM tweets
    LATERAL VIEW EXPLODE(SPLIT(hashtags, '\\s+')) h AS tag
    WHERE hashtags IS NOT NULL
      AND TRIM(hashtags) <> ''
) x
WHERE hashtag <> '';

SELECT 'BONUS - Longueur moyenne du texte' AS section;
SELECT AVG(LENGTH(tweet_text)) AS longueur_moyenne_texte
FROM tweets
WHERE tweet_text IS NOT NULL;

SELECT 'BONUS - Top 20 hashtags hors #COVID19' AS section;
SELECT hashtag, COUNT(*) AS occurrences
FROM (
    SELECT LOWER(TRIM(tag)) AS hashtag
    FROM tweets
    LATERAL VIEW EXPLODE(SPLIT(hashtags, '\\s+')) h AS tag
    WHERE hashtags IS NOT NULL
      AND TRIM(hashtags) <> ''
) x
WHERE hashtag <> ''
  AND hashtag <> '#covid19'
GROUP BY hashtag
ORDER BY occurrences DESC
LIMIT 20;
