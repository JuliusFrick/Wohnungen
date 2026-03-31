from __future__ import annotations

import hashlib
from datetime import datetime

from pydantic import BaseModel, Field


class Listing(BaseModel):
    title: str = ""
    address: str = ""
    rooms: float | None = None
    size_sqm: float | None = None
    rent_cold_eur: float | None = None
    rent_warm_eur: float | None = None
    description: str = ""
    listing_url: str = ""

    def dedup_id(self, source_url: str) -> str:
        raw = f"{source_url}|{self.address}|{self.rooms}|{self.size_sqm}"
        return hashlib.sha256(raw.encode()).hexdigest()[:16]


class Source(BaseModel):
    name: str
    url: str
    listings_page: str = ""

    @property
    def full_url(self) -> str:
        page = self.listings_page.lstrip("/")
        base = self.url.rstrip("/")
        if page:
            return f"{base}/{page}"
        return base


class StoredListing(BaseModel):
    id: str
    source_url: str
    title: str = ""
    address: str = ""
    rooms: float | None = None
    size_sqm: float | None = None
    rent_cold_eur: float | None = None
    rent_warm_eur: float | None = None
    description: str = ""
    listing_url: str = ""
    first_seen_at: datetime
    last_seen_at: datetime
    notified_at: datetime | None = None
