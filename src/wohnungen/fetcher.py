from __future__ import annotations

import asyncio
import logging

from playwright.async_api import async_playwright

log = logging.getLogger(__name__)

_TIMEOUT_MS = 30_000
_DELAY_BETWEEN_REQUESTS = 2.5  # seconds


async def fetch_page(url: str) -> str | None:
    """Fetch a page using Playwright and return the HTML content."""
    try:
        async with async_playwright() as p:
            browser = await p.chromium.launch(headless=True)
            page = await browser.new_page()
            page.set_default_timeout(_TIMEOUT_MS)
            await page.goto(url, wait_until="domcontentloaded")
            await page.wait_for_timeout(3000)
            html = await page.content()
            await browser.close()
            return html
    except Exception as e:
        log.error("Failed to fetch %s: %s", url, e)
        return None


async def fetch_pages(urls: list[str]) -> dict[str, str | None]:
    """Fetch multiple pages sequentially with rate limiting."""
    results: dict[str, str | None] = {}
    async with async_playwright() as p:
        browser = await p.chromium.launch(headless=True)
        page = await browser.new_page()
        page.set_default_timeout(_TIMEOUT_MS)

        for i, url in enumerate(urls):
            if i > 0:
                await asyncio.sleep(_DELAY_BETWEEN_REQUESTS)
            try:
                log.info("Fetching %s (%d/%d)", url, i + 1, len(urls))
                await page.goto(url, wait_until="domcontentloaded")
                await page.wait_for_timeout(3000)
                results[url] = await page.content()
            except Exception as e:
                log.error("Failed to fetch %s: %s", url, e)
                results[url] = None

        await browser.close()
    return results
