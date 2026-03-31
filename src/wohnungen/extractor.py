from __future__ import annotations

import json
import logging
import os
from abc import ABC, abstractmethod


from .models import Listing

log = logging.getLogger(__name__)

SYSTEM_PROMPT = """\
Du analysierst den Text einer Website einer Münchner Hausverwaltung.
Extrahiere ALLE Mietwohnungsangebote die du findest.

Für jedes Angebot extrahiere:
- title: Kurze Beschreibung / Überschrift
- address: Adresse oder Lage (Straße, Stadtteil)
- rooms: Anzahl Zimmer (als Zahl, z.B. 2.0)
- size_sqm: Wohnfläche in Quadratmetern
- rent_cold_eur: Kaltmiete in Euro
- rent_warm_eur: Warmmiete in Euro (falls angegeben)
- description: Kurze Beschreibung / Details
- listing_url: Direkter Link zum Inserat (aus [href] im Text). Relative URLs sind OK.

Extrahiere NUR Wohnungen in München und dem Münchner Umland.
Ignoriere Angebote in anderen Städten (z.B. Augsburg, Nürnberg, etc.).

Falls keine Wohnungsangebote vorhanden sind, gib ein leeres Array zurück.
Gib NUR valides JSON zurück — ein Array von Objekten."""

class Extractor(ABC):
    @abstractmethod
    async def extract(self, text: str, source_url: str) -> list[Listing]:
        ...


class GeminiExtractor(Extractor):
    def __init__(self) -> None:
        self._client = None
        self.model = "gemini-2.0-flash"

    def _get_client(self):
        if self._client is None:
            from google import genai
            api_key = os.environ.get("GOOGLE_API_KEY", "")
            self._client = genai.Client(api_key=api_key)
        return self._client

    async def extract(self, text: str, source_url: str) -> list[Listing]:
        from google.genai import types

        try:
            response = self._get_client().models.generate_content(
                model=self.model,
                contents=f"Website-URL: {source_url}\n\n{text[:15000]}",
                config=types.GenerateContentConfig(
                    system_instruction=SYSTEM_PROMPT,
                    response_mime_type="application/json",
                    response_schema={
                        "type": "ARRAY",
                        "items": {
                            "type": "OBJECT",
                            "properties": {
                                "title": {"type": "STRING"},
                                "address": {"type": "STRING"},
                                "rooms": {"type": "NUMBER"},
                                "size_sqm": {"type": "NUMBER"},
                                "rent_cold_eur": {"type": "NUMBER"},
                                "rent_warm_eur": {"type": "NUMBER"},
                                "description": {"type": "STRING"},
                                "listing_url": {"type": "STRING"},
                            },
                            "required": ["title"],
                        },
                    },
                    temperature=0.0,
                ),
            )
            data = json.loads(response.text)
            return [Listing(**item) for item in data]
        except Exception as e:
            log.error("Gemini extraction failed for %s: %s", source_url, e)
            return []


