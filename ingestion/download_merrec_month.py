"""Download a small number of MerRec shards from one month."""

from pathlib import Path

from huggingface_hub import HfApi, hf_hub_download

REPO_ID = "mercari-us/merrec"
MONTH_FOLDER = "20230501"  # from explore_merrec_files.py May data
N_SHARDS = 10  # start small: roughly 1 GB; raise later. How many of a month's files to fetch. A shard is one piece of a dataset that has been split into many files
LOCAL_DIR = Path("data/raw/merrec")


def main() -> None:
    api = HfApi()
    files = api.list_repo_files(REPO_ID, repo_type="dataset")
    month_files = sorted(
        f for f in files if f.startswith(f"{MONTH_FOLDER}/") and f.endswith(".parquet")
    )
    if not month_files:
        raise SystemExit(f"No parquet files found in folder '{MONTH_FOLDER}'")

    selected = month_files[:N_SHARDS]
    print(f"Downloading {len(selected)} of {len(month_files)} shards from {MONTH_FOLDER}")
    for path_in_repo in selected:
        local_path = hf_hub_download(
            repo_id=REPO_ID,
            repo_type="dataset",
            filename=path_in_repo,
            local_dir=LOCAL_DIR,
        )
        print("  saved", local_path)


if __name__ == "__main__":
    main()
