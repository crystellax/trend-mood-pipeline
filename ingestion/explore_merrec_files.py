"""List the MerRec dataset's folders and shard counts, without downloading any data."""

from collections import Counter

from huggingface_hub import HfApi

REPO_ID = "mercari-us/merrec"


def main() -> None:
    api = HfApi()
    files = api.list_repo_files(REPO_ID, repo_type="dataset")
    parquet_files = sorted(f for f in files if f.endswith(".parquet"))
    folders = Counter(f.split("/")[0] for f in parquet_files)

    print(f"{len(parquet_files)} parquet files in {len(folders)} folders")
    for folder, count in sorted(folders.items()):
        print(f"  {folder}: {count} files")
    print("First file:", parquet_files[0])


if __name__ == "__main__":
    main()
