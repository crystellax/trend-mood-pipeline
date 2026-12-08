"""Fetch daily Wikipedia pageviews for a list of articles and save them as raw JSON lines."""

from __future__ import annotations

import json
import time
from dataclasses import asdict, dataclass
from datetime import date, timedelta
from pathlib import Path
from urllib.parse import quote

import requests

BASE_URL = "https://wikimedia.org/api/rest_v1/metrics/pageviews/per-article"
# Wikimedia asks every client to identify itself. Put your own contact here.
HEADERS = {"User-Agent": "trend-mood-pipeline/0.1 (crystel.laxamana@gmail.com)"}
ARTICLES = ["Pilates", "Indoor_cycling", "Charity_shop", "Minimalism", "Maximalism"]
RAW_DIR = Path("data/raw/wikipedia_pageviews")


@dataclass
class PageviewRow:
    article: str
    date: str  # YYYY-MM-DD
    views: int
    fetched_at: str  # when we pulled it, for debugging later


def build_url(article: str, start: date, end: date) -> str:
    title = quote(article, safe="")
    return (
        f"{BASE_URL}/en.wikipedia.org/all-access/user/{title}"
        f"/daily/{start:%Y%m%d}/{end:%Y%m%d}"
    )


def fetch_pageviews(
    article: str, start: date, end: date, max_retries: int = 3
) -> list[PageviewRow]:
    """Return one row per day for an article, retrying on temporary errors."""
    url = build_url(article, start, end)
    for attempt in range(1, max_retries + 1):
        try:
            response = requests.get(url, headers=HEADERS, timeout=30)
        except requests.RequestException as error:
            print(f"{article}: network error ({error})")
        else:
            if response.status_code == 200:
                fetched_at = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
                rows = []
                for item in response.json().get("items", []):
                    stamp = item["timestamp"]  # looks like 2026120700
                    day = f"{stamp[:4]}-{stamp[4:6]}-{stamp[6:8]}"
                    rows.append(PageviewRow(article, day, item["views"], fetched_at))
                return rows
            if response.status_code == 404:
                print(f"{article}: no data. Check the exact article title.")
                return []
            print(f"{article}: status {response.status_code}")
        wait_seconds = 2**attempt
        print(f"{article}: retrying in {wait_seconds}s (attempt {attempt})")
        time.sleep(wait_seconds)
    raise RuntimeError(f"{article}: failed after {max_retries} attempts")


def main() -> None:
    end = date.today() - timedelta(days=1)
    start = end - timedelta(days=365)
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    out_file = RAW_DIR / f"pageviews_{end:%Y%m%d}.jsonl"

    total = 0
    with out_file.open("w", encoding="utf-8") as f:
        for article in ARTICLES:
            rows = fetch_pageviews(article, start, end)
            for row in rows:
                f.write(json.dumps(asdict(row)) + "\n")
            total += len(rows)
            print(f"{article}: {len(rows)} days")
            time.sleep(0.5)  # be polite to the API

    print(f"Saved {total} rows to {out_file}")


if __name__ == "__main__":
    main()
