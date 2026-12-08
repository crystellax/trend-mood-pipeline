from datetime import date

from ingestion.fetch_wikipedia_pageviews import build_url


def test_build_url_formats_dates_and_title():
    url = build_url("Pilates", date(2026, 1, 1), date(2026, 1, 31))
    assert url.endswith("/en.wikipedia.org/all-access/user/Pilates/daily/20260101/20260131")


def test_build_url_escapes_special_characters():
    url = build_url("Café_culture", date(2026, 1, 1), date(2026, 1, 2))
    assert "Caf%C3%A9_culture" in url