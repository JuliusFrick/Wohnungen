from __future__ import annotations

import sqlite3
from datetime import datetime, timezone
from pathlib import Path

from .models import Listing, StoredListing

DB_PATH = Path(__file__).resolve().parents[2] / "data" / "listings.db"


def _connect() -> sqlite3.Connection:
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(str(DB_PATH))
    conn.row_factory = sqlite3.Row
    return conn


def init_db() -> None:
    conn = _connect()
    conn.executescript("""
        CREATE TABLE IF NOT EXISTS sources (
            url TEXT PRIMARY KEY,
            name TEXT,
            listings_page TEXT,
            last_scraped_at TEXT,
            status TEXT
        );

        CREATE TABLE IF NOT EXISTS listings (
            id TEXT PRIMARY KEY,
            source_url TEXT NOT NULL,
            title TEXT,
            address TEXT,
            rooms REAL,
            size_sqm REAL,
            rent_cold_eur REAL,
            rent_warm_eur REAL,
            description TEXT,
            listing_url TEXT,
            first_seen_at TEXT NOT NULL,
            last_seen_at TEXT NOT NULL,
            notified_at TEXT
        );
    """)
    conn.commit()
    conn.close()


def upsert_listing(source_url: str, listing: Listing) -> bool:
    """Insert or update a listing. Returns True if it's new."""
    lid = listing.dedup_id(source_url)
    now = datetime.now(timezone.utc).isoformat()
    conn = _connect()
    cur = conn.execute("SELECT id FROM listings WHERE id = ?", (lid,))
    existing = cur.fetchone()

    if existing:
        conn.execute(
            "UPDATE listings SET last_seen_at = ?, title = ?, listing_url = ? WHERE id = ?",
            (now, listing.title, listing.listing_url, lid),
        )
        conn.commit()
        conn.close()
        return False

    conn.execute(
        """INSERT INTO listings
           (id, source_url, title, address, rooms, size_sqm,
            rent_cold_eur, rent_warm_eur, description, listing_url,
            first_seen_at, last_seen_at)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
        (
            lid, source_url, listing.title, listing.address,
            listing.rooms, listing.size_sqm,
            listing.rent_cold_eur, listing.rent_warm_eur,
            listing.description, listing.listing_url,
            now, now,
        ),
    )
    conn.commit()
    conn.close()
    return True


def get_unnotified_listings() -> list[StoredListing]:
    conn = _connect()
    rows = conn.execute(
        "SELECT * FROM listings WHERE notified_at IS NULL ORDER BY first_seen_at DESC"
    ).fetchall()
    conn.close()
    return [StoredListing(**dict(row)) for row in rows]


def mark_notified(listing_ids: list[str]) -> None:
    if not listing_ids:
        return
    now = datetime.now(timezone.utc).isoformat()
    conn = _connect()
    placeholders = ",".join("?" for _ in listing_ids)
    conn.execute(
        f"UPDATE listings SET notified_at = ? WHERE id IN ({placeholders})",
        [now, *listing_ids],
    )
    conn.commit()
    conn.close()


def get_all_listings(source_filter: str | None = None) -> list[StoredListing]:
    conn = _connect()
    if source_filter:
        rows = conn.execute(
            "SELECT * FROM listings WHERE source_url LIKE ? ORDER BY first_seen_at DESC",
            (f"%{source_filter}%",),
        ).fetchall()
    else:
        rows = conn.execute(
            "SELECT * FROM listings ORDER BY first_seen_at DESC"
        ).fetchall()
    conn.close()
    return [StoredListing(**dict(row)) for row in rows]


def update_source_status(source_url: str, name: str, status: str) -> None:
    now = datetime.now(timezone.utc).isoformat()
    conn = _connect()
    conn.execute(
        """INSERT INTO sources (url, name, last_scraped_at, status)
           VALUES (?, ?, ?, ?)
           ON CONFLICT(url) DO UPDATE SET last_scraped_at = ?, status = ?""",
        (source_url, name, now, status, now, status),
    )
    conn.commit()
    conn.close()
