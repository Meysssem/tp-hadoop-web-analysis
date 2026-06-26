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

SHOW DATABASES;
SHOW TABLES;
DESCRIBE FORMATTED tweets;
SELECT * FROM tweets LIMIT 10;
