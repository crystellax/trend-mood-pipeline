"""Load the local MerRec and Wikipedia files into BigQuery's raw dataset."""

from pathlib import Path

from google.cloud import bigquery

PROJECT_ID = "trend-mood-pipeline"
DATASET = "raw"
MERREC_FILE = Path("data/staged/merrec_fashion_sample.parquet")
WIKI_DIR = Path("data/raw/wikipedia_pageviews")

#for billing
USE_PARTITIONING = True


def load_file(
    client: bigquery.Client,
    path: Path,
    table_id: str,
    job_config: bigquery.LoadJobConfig,
) -> None:
    """Upload one local file into a BigQuery table and report the row count."""
    with path.open("rb") as f:
        job = client.load_table_from_file(f, table_id, job_config=job_config)
    job.result()  # waits for the load to finish; raises an error if it failed
    table = client.get_table(table_id)
    print(f"Loaded {table.num_rows:,} rows into {table_id}")

def clear_sandbox_expirations(client: bigquery.Client) -> None:
    """Remove the 60-day sandbox expirations a dataset keeps after billing is linked."""
    dataset = client.get_dataset(f"{PROJECT_ID}.{DATASET}")
    if dataset.default_table_expiration_ms or dataset.default_partition_expiration_ms:
        dataset.default_table_expiration_ms = None
        dataset.default_partition_expiration_ms = None
        client.update_dataset(
            dataset, ["default_table_expiration_ms", "default_partition_expiration_ms"]
        )
        print("Removed sandbox expiration settings from the dataset")
    else:
        print("Dataset has no expiration settings")

def main() -> None:
    client = bigquery.Client(project=PROJECT_ID)
    clear_sandbox_expirations(client)    

    # MerRec events: Parquet already carries column names and types.
    merrec_config = bigquery.LoadJobConfig(
        source_format=bigquery.SourceFormat.PARQUET,
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
        clustering_fields=["domain", "event_id"],
    )
    if USE_PARTITIONING:
        merrec_config.time_partitioning = bigquery.TimePartitioning(
            type_=bigquery.TimePartitioningType.DAY, field="stime"
        )
    load_file(client, MERREC_FILE, f"{PROJECT_ID}.{DATASET}.merrec_events", merrec_config)

    # Wikipedia pageviews: JSON lines need an explicit schema so dates load as dates.
    wiki_files = sorted(WIKI_DIR.glob("pageviews_*.jsonl"))
    if not wiki_files:
        raise SystemExit(f"No Wikipedia files found in {WIKI_DIR}")
    wiki_config = bigquery.LoadJobConfig(
        source_format=bigquery.SourceFormat.NEWLINE_DELIMITED_JSON,
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
        schema=[
            bigquery.SchemaField("article", "STRING"),
            bigquery.SchemaField("date", "DATE"),
            bigquery.SchemaField("views", "INT64"),
            bigquery.SchemaField("fetched_at", "TIMESTAMP"),
        ],
    )
    load_file(
        client, wiki_files[-1], f"{PROJECT_ID}.{DATASET}.wikipedia_pageviews", wiki_config
    )


if __name__ == "__main__":
    main()