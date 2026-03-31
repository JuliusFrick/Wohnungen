from __future__ import annotations

import argparse
import asyncio
import logging
import sys
from pathlib import Path

import yaml
from dotenv import load_dotenv

from .cleaner import clean_html
from .extractor import GeminiExtractor
from .fetcher import fetch_pages
from .models import Source
from .notifier import send_notification
from .storage import (
    get_all_listings,
    get_unnotified_listings,
    init_db,
    mark_notified,
    update_source_status,
    upsert_listing,
)

log = logging.getLogger("wohnungen")

CONFIG_PATH = Path(__file__).resolve().parents[2] / "config" / "sources.yaml"


def load_sources(path: Path = CONFIG_PATH) -> list[Source]:
    with open(path) as f:
        data = yaml.safe_load(f)
    return [Source(**s) for s in data.get("sources", [])]


async def run(dry_run: bool = False, source_filter: str | None = None) -> None:
    init_db()

    sources = load_sources()
    if source_filter:
        sources = [s for s in sources if source_filter in s.url or source_filter in s.name.lower()]
        if not sources:
            log.error("No sources matching '%s'", source_filter)
            return

    log.info("Scraping %d sources...", len(sources))

    # Build URL list
    url_map: dict[str, Source] = {}
    for src in sources:
        url_map[src.full_url] = src

    # Fetch all pages
    pages = await fetch_pages(list(url_map.keys()))

    # Extract listings
    extractor = GeminiExtractor()
    new_count = 0

    for url, html in pages.items():
        src = url_map[url]
        if html is None:
            update_source_status(src.url, src.name, "error")
            continue

        text = clean_html(html)
        if len(text) < 50:
            log.warning("Page %s has very little content (%d chars), skipping", url, len(text))
            update_source_status(src.url, src.name, "empty")
            continue

        listings = await extractor.extract(text, url)
        log.info("  %s: %d listings found", src.name, len(listings))

        for listing in listings:
            if not listing.listing_url:
                listing.listing_url = src.full_url
            elif not listing.listing_url.startswith("http"):
                listing.listing_url = f"{src.url.rstrip('/')}/{listing.listing_url.lstrip('/')}"

            is_new = upsert_listing(src.url, listing)
            if is_new:
                new_count += 1

        update_source_status(src.url, src.name, "ok")

    log.info("Done. %d new listings found.", new_count)

    # Send notifications
    if not dry_run and new_count > 0:
        unnotified = get_unnotified_listings()
        if unnotified:
            if send_notification(unnotified):
                mark_notified([l.id for l in unnotified])
    elif dry_run and new_count > 0:
        log.info("Dry run — skipping email notification")


def cli() -> None:
    parser = argparse.ArgumentParser(description="München Wohnungscraper")
    parser.add_argument("--dry-run", action="store_true", help="Don't send emails")
    parser.add_argument("--source", type=str, help="Filter to a specific source (name or URL substring)")
    parser.add_argument("--list-sources", action="store_true", help="List all configured sources")
    parser.add_argument("--show", action="store_true", help="Show stored listings as JSON")
    parser.add_argument("--new", action="store_true", help="With --show: only new/unnotified listings")
    parser.add_argument("-v", "--verbose", action="store_true", help="Verbose logging")
    args = parser.parse_args()

    level = logging.DEBUG if args.verbose else logging.INFO
    logging.basicConfig(
        level=level,
        format="%(asctime)s %(name)s %(levelname)s %(message)s",
        datefmt="%H:%M:%S",
    )

    load_dotenv()

    if args.list_sources:
        sources = load_sources()
        for s in sources:
            print(f"  {s.name}: {s.full_url}")
        return

    if args.show:
        import json
        if args.new:
            listings = get_unnotified_listings()
        else:
            listings = get_all_listings(source_filter=args.source)
        data = [l.model_dump(mode="json", exclude_none=True) for l in listings]
        print(json.dumps(data, indent=2, ensure_ascii=False))
        return

    asyncio.run(run(dry_run=args.dry_run, source_filter=args.source))


if __name__ == "__main__":
    cli()
