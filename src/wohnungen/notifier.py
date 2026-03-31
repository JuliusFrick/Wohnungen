from __future__ import annotations

import logging
import os
import smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText

from .models import StoredListing

log = logging.getLogger(__name__)


def _format_listing_html(listing: StoredListing) -> str:
    parts = [f"<b>{listing.title}</b>"]
    if listing.address:
        parts.append(f"Adresse: {listing.address}")
    details = []
    if listing.rooms is not None:
        details.append(f"{listing.rooms} Zimmer")
    if listing.size_sqm is not None:
        details.append(f"{listing.size_sqm} m²")
    if listing.rent_cold_eur is not None:
        details.append(f"{listing.rent_cold_eur:.0f}€ kalt")
    if listing.rent_warm_eur is not None:
        details.append(f"{listing.rent_warm_eur:.0f}€ warm")
    if details:
        parts.append(" | ".join(details))
    if listing.description:
        parts.append(f"<i>{listing.description[:200]}</i>")
    if listing.listing_url:
        parts.append(f'<a href="{listing.listing_url}">Zum Inserat</a>')
    return "<br>".join(parts)


def send_notification(listings: list[StoredListing]) -> bool:
    if not listings:
        return False

    gmail_user = os.environ.get("GMAIL_USER", "")
    gmail_password = os.environ.get("GMAIL_APP_PASSWORD", "")
    notify_email = os.environ.get("NOTIFY_EMAIL", gmail_user)

    if not gmail_user or not gmail_password:
        log.error("Gmail credentials not configured — skipping email")
        return False

    subject = f"{len(listings)} neue Wohnung{'en' if len(listings) != 1 else ''} in München gefunden"

    listings_html = "<hr>".join(_format_listing_html(l) for l in listings)
    body = f"""<html><body>
<h2>{subject}</h2>
{listings_html}
<hr>
<p><small>Wohnungscraper — automatisch generiert</small></p>
</body></html>"""

    msg = MIMEMultipart("alternative")
    msg["Subject"] = subject
    msg["From"] = gmail_user
    msg["To"] = notify_email
    msg.attach(MIMEText(body, "html"))

    try:
        with smtplib.SMTP_SSL("smtp.gmail.com", 465) as server:
            server.login(gmail_user, gmail_password)
            server.sendmail(gmail_user, [notify_email], msg.as_string())
        log.info("Notification email sent to %s", notify_email)
        return True
    except Exception as e:
        log.error("Failed to send email: %s", e)
        return False
