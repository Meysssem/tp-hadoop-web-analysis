#!/usr/bin/env python3
"""Normalisation du dataset de tweets COVID-19 pour Hadoop et Hive."""

import argparse
import ast
import csv
import datetime as dt
import os
import re
from pathlib import Path


PROJECT_DIR = Path("/home/meyssem/tp-hadoop-web-analysis")
DEFAULT_RAW_DIR = PROJECT_DIR / "dataset" / "raw"
OFFICIAL_RAW_FILE = DEFAULT_RAW_DIR / "covid19_tweets.csv"
DEFAULT_PROCESSED_DIR = PROJECT_DIR / "dataset" / "processed"
DEFAULT_LOG = PROJECT_DIR / "results" / "logs" / "dataset-summary.txt"
SOURCE_DESCRIPTION = "Dataset officiel fourni par le professeur"

TEXT_CANDIDATES = ["text", "tweet", "content", "originaltweet", "original_tweet"]
DATE_CANDIDATES = ["date", "tweetat", "created_at", "timestamp"]
ID_CANDIDATES = ["id", "tweet_id", "tweetid", "status_id", "statusid"]
HASHTAG_CANDIDATES = ["hashtags", "hashtag"]
HASHTAG_RE = re.compile(r"(?<!\w)#[A-Za-z0-9_]+")


def normalized_name(name):
    return re.sub(r"[^a-z0-9]", "", name.lower())


def find_column(header, candidates, required=True):
    lookup = {normalized_name(name): name for name in header}
    for candidate in candidates:
        found = lookup.get(normalized_name(candidate))
        if found:
            return found
    if required:
        raise ValueError(
            "Aucune colonne trouvee parmi: " + ", ".join(candidates)
        )
    return None


def detect_input(path):
    for encoding in ("utf-8-sig", "utf-8", "latin-1"):
        try:
            with path.open("r", encoding=encoding, newline="") as handle:
                sample = handle.read(8192)
                dialect = csv.Sniffer().sniff(sample)
                handle.seek(0)
                reader = csv.reader(handle, dialect)
                header = next(reader)
            return encoding, dialect, header
        except UnicodeDecodeError:
            continue
    raise ValueError(f"Impossible de lire le fichier avec les encodages testes: {path}")


def clean_text(value):
    return re.sub(r"\s+", " ", value or "").strip()


def normalize_date(value):
    value = clean_text(value)
    if not value:
        return ""

    formats = [
        "%Y-%m-%d %H:%M:%S",
        "%d-%m-%Y",
        "%Y-%m-%d",
        "%d/%m/%Y",
        "%m/%d/%Y",
        "%Y/%m/%d",
        "%a %b %d %H:%M:%S %z %Y",
    ]
    for fmt in formats:
        try:
            return dt.datetime.strptime(value, fmt).date().isoformat()
        except ValueError:
            pass
    return value


def normalize_hashtag(value):
    value = clean_text(str(value or "")).lower()
    value = value.strip("'\"[](),")
    value = re.sub(r"[^#a-z0-9_]", "", value)
    if not value:
        return ""
    return value if value.startswith("#") else "#" + value


def extract_hashtags_from_text(text):
    return [normalize_hashtag(tag) for tag in HASHTAG_RE.findall(text or "")]


def extract_hashtags_from_column(value):
    value = clean_text(value)
    if not value:
        return []

    try:
        parsed = ast.literal_eval(value)
    except (SyntaxError, ValueError):
        parsed = None

    if isinstance(parsed, (list, tuple, set)):
        candidates = parsed
    else:
        candidates = re.findall(r"#?[A-Za-z0-9_]+", value)

    return [normalize_hashtag(item) for item in candidates]


def merge_hashtags(*groups):
    merged = []
    seen = set()
    for group in groups:
        for tag in group:
            tag = normalize_hashtag(tag)
            if tag and tag not in seen:
                merged.append(tag)
                seen.add(tag)
    return " ".join(merged)


def choose_input(raw_dir):
    if not OFFICIAL_RAW_FILE.exists():
        raise FileNotFoundError(
            f"Dataset officiel introuvable: {OFFICIAL_RAW_FILE}"
        )
    return OFFICIAL_RAW_FILE


def main():
    parser = argparse.ArgumentParser(
        description="Prepare un CSV/TSV normalise de tweets pour Hadoop."
    )
    parser.add_argument(
        "--input",
        type=Path,
        default=None,
        help="CSV brut a lire; doit rester dataset/raw/covid19_tweets.csv pour ce TP",
    )
    parser.add_argument(
        "--processed-dir",
        type=Path,
        default=DEFAULT_PROCESSED_DIR,
        help="Dossier de sortie des fichiers normalises",
    )
    args = parser.parse_args()

    input_path = args.input or choose_input(DEFAULT_RAW_DIR)
    input_path = input_path.resolve()
    if input_path != OFFICIAL_RAW_FILE.resolve():
        raise ValueError(
            "Ce TP doit utiliser exclusivement le dataset officiel: "
            f"{OFFICIAL_RAW_FILE}"
        )

    processed_dir = args.processed_dir
    processed_dir.mkdir(parents=True, exist_ok=True)
    DEFAULT_LOG.parent.mkdir(parents=True, exist_ok=True)

    encoding, dialect, header = detect_input(input_path)
    text_column = find_column(header, TEXT_CANDIDATES)
    date_column = find_column(header, DATE_CANDIDATES)
    id_column = find_column(header, ID_CANDIDATES, required=False)
    hashtag_column = find_column(header, HASHTAG_CANDIDATES, required=False)

    csv_path = processed_dir / "tweets_normalized.csv"
    tsv_path = processed_dir / "tweets_normalized.tsv"

    read_count = 0
    written_count = 0
    rejected_count = 0
    hashtagged_count = 0
    total_hashtags = 0
    examples = []

    with input_path.open("r", encoding=encoding, errors="replace", newline="") as source, \
            csv_path.open("w", encoding="utf-8", newline="") as csv_out, \
            tsv_path.open("w", encoding="utf-8", newline="") as tsv_out:
        reader = csv.DictReader(source, dialect=dialect)
        csv_writer = csv.DictWriter(
            csv_out,
            fieldnames=["tweet_id", "tweet_date", "tweet_text", "hashtags"],
            lineterminator="\n",
        )
        tsv_writer = csv.writer(tsv_out, delimiter="\t", lineterminator="\n")

        csv_writer.writeheader()
        tsv_writer.writerow(["tweet_id", "tweet_date", "tweet_text", "hashtags"])

        for row_number, row in enumerate(reader, start=1):
            read_count += 1
            text = clean_text(row.get(text_column, ""))
            if not text:
                rejected_count += 1
                continue

            tweet_id = clean_text(row.get(id_column, "")) if id_column else ""
            if not tweet_id:
                tweet_id = str(row_number)

            normalized = {
                "tweet_id": tweet_id,
                "tweet_date": normalize_date(row.get(date_column, "")),
                "tweet_text": text,
                "hashtags": merge_hashtags(
                    extract_hashtags_from_column(row.get(hashtag_column, ""))
                    if hashtag_column else [],
                    extract_hashtags_from_text(text),
                ),
            }
            if normalized["hashtags"]:
                hashtagged_count += 1
                total_hashtags += len(normalized["hashtags"].split())

            csv_writer.writerow(normalized)
            tsv_writer.writerow(
                [
                    normalized["tweet_id"],
                    normalized["tweet_date"],
                    normalized["tweet_text"],
                    normalized["hashtags"],
                ]
            )
            written_count += 1

            if len(examples) < 5:
                examples.append(normalized)

    summary_lines = [
        "Resume du dataset",
        "=================",
        f"Source: {SOURCE_DESCRIPTION}",
        f"Fichier brut: {input_path}",
        f"Nom du fichier source: {input_path.name}",
        f"Taille du fichier source: {input_path.stat().st_size} octets",
        f"Format: CSV, separateur {repr(dialect.delimiter)}, encodage {encoding}",
        f"Colonnes originales: {', '.join(header)}",
        f"Colonne identifiant: {id_column or 'numero de ligne'}",
        f"Colonne date: {date_column}",
        f"Colonne texte: {text_column}",
        f"Colonne hashtags: {hashtag_column or 'extraite uniquement du texte'}",
        f"Lignes lues: {read_count}",
        f"Lignes ecrites: {written_count}",
        f"Lignes rejetees: {rejected_count}",
        f"Nombre de tweets: {written_count}",
        f"Tweets avec au moins un hashtag: {hashtagged_count}",
        f"Nombre total de hashtags extraits: {total_hashtags}",
        f"CSV normalise: {csv_path}",
        f"TSV normalise: {tsv_path}",
        "",
        "Methode de nettoyage:",
        "- lecture CSV avec le module standard csv;",
        "- detection des colonnes par noms possibles;",
        "- suppression des retours a la ligne et espaces multiples dans le texte;",
        "- remplacement des caracteres invalides d encodage par le caractere standard de substitution;",
        "- conversion des dates connues au format ISO YYYY-MM-DD;",
        "- lecture de la colonne hashtags officielle quand elle existe;",
        "- extraction complementaire des hashtags presents dans le texte avec expression reguliere;",
        "- conversion des hashtags en minuscules.",
        "",
        "Cinq exemples normalises:",
    ]
    for item in examples:
        summary_lines.append(
            f"- {item['tweet_id']} | {item['tweet_date']} | "
            f"{item['tweet_text'][:90]} | {item['hashtags']}"
        )

    DEFAULT_LOG.write_text("\n".join(summary_lines) + "\n", encoding="utf-8")

    print("\n".join(summary_lines))


if __name__ == "__main__":
    main()
