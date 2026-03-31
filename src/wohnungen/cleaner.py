from __future__ import annotations

import re

from bs4 import BeautifulSoup

_REMOVE_TAGS = {"script", "style", "nav", "footer", "header", "noscript", "svg", "iframe"}


def clean_html(html: str) -> str:
    """Strip non-content elements and return cleaned text-like HTML."""
    soup = BeautifulSoup(html, "html.parser")

    # Remove unwanted tags entirely
    for tag in soup.find_all(_REMOVE_TAGS):
        tag.decompose()

    # Remove HTML comments
    from bs4 import Comment
    for comment in soup.find_all(string=lambda t: isinstance(t, Comment)):
        comment.extract()

    # Preserve links as markdown-style references so the LLM can see URLs
    for a in soup.find_all("a", href=True):
        href = a["href"]
        a.replace_with(f"{a.get_text()} [{href}]")

    # Try to extract main content area only
    main = soup.find("main") or soup.find("article") or soup.find(id="content")
    if main:
        text = main.get_text(separator="\n", strip=True)
    else:
        body = soup.find("body")
        text = (body or soup).get_text(separator="\n", strip=True)

    # Normalize whitespace: collapse multiple blank lines
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text.strip()
