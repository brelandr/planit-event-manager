=== PlanIt Event Manager ===
Contributors: brelandr
Tags: event calendar, event manager, events, calendar, booking
Requires at least: 6.5
Tested up to: 7.2
Requires PHP: 7.4
Stable tag: 1.0.30
License: GPLv2 or later
License URI: http://www.gnu.org/licenses/gpl-2.0.txt

Free WordPress event calendar with calendar views, event management, venues, and organizers. The perfect event calendar solution for any website.

== Description ==

**Try it live (free)**

[Preview on WordPress Playground](https://playground.wordpress.net/?blueprint-url=https://raw.githubusercontent.com/brelandr/planit-event-manager/main/blueprint.json)

Interactive demo with sample events—no install required.

**Try Premium live**

[Launch PlanIt Premium on InstaWP](https://app.instawp.io/launch?s=planit---demo&d=v2)

Temporary sandbox with Premium and the free companion (week/year views, recurring events, and more). Separate from the Playground preview above.

---

PlanIt Event Manager is a free WordPress event calendar for creating, managing, and displaying events with day/month views, lists, venues, and organizers. Responsive layout and flexible shortcodes fit most themes and sites.

**Upgrade to Premium** for week/year/photo/map views, recurring events, custom fields, series, featured events, CSV import, and more: [landtechwebdesigns.com/planit-event-manager-premium](https://landtechwebdesigns.com/planit-event-manager-premium)

= Free features =

* Day and month calendar views; chronological list view
* Full event CRUD with venues, organizers, categories, and tags
* Hide past events; featured images
* Google Maps for venues (API key required)
* iCal and Google Calendar export
* Upcoming-events widget; calendar and list shortcodes
* Search and filter; optional AI Event Search (Events → Settings → AI)
* SEO Event JSON-LD bridge (Rank Math, SEOPress, Yoast, AIOSEO) with Auto mode to avoid duplicates
* Optional HTML event sitemap page (Events → Settings)

= Premium (separate plugin) =

Week, year, photo, and map views; recurring events; custom fields; event series; featured events; CSV and The Events Calendar import; cost/website/timezone fields; events RSS; advanced widgets; RSVP door check-in (QR).

== External services ==

This plugin makes use of the following third-party services:

=== Google Maps JavaScript API ===

What it is: Google Maps JavaScript API for displaying event locations.

Data sent: The user's browser sends the site's API key and the visitor's IP address to Google when viewing a map.

* [Terms of Service](https://developers.google.com/maps/terms)
* [Privacy Policy](https://policies.google.com/privacy)

=== InstaWP (optional Premium live demo) ===

What it is: **InstaWP** provides temporary WordPress sites. The **“Launch PlanIt Premium on InstaWP”** link opens their launcher so you can try Premium without installing it on your server.

Data sent: Your browser loads InstaWP; standard web data (for example IP address, referrer) may be processed per InstaWP’s policies.

* [InstaWP](https://instawp.com/)
* [Privacy Policy](https://instawp.com/privacy-policy/)

=== WordPress AI / Connectors (optional) ===

What it is: When you enable AI under **Events → Settings → AI**, PlanIt uses WordPress 7.0’s **WP AI Client** and your site’s configured **connector** (for example OpenAI or Anthropic via **Settings → Connectors**). PlanIt does not ship API keys.

Data sent: Prompt text and event context (titles, dates, venue names, categories, excerpts) for admin assist; for the public Event Assistant and Event Search blocks, upcoming event titles/dates/URLs and the visitor’s question or search phrase. Visitor IP is used locally for rate limiting only and is not sent to the AI provider. RSVP emails, payment data, and attendee PII are not sent to AI providers.

When: Only when you opt in via settings and a connector is configured.

* [WordPress AI documentation](https://developer.wordpress.org/advanced-administration/wordpress-ai/)
* Review your chosen connector plugin’s Terms of Service and Privacy Policy (for example OpenAI or Anthropic policies on their respective sites).

== Installation ==

1. Upload the plugin folder to `/wp-content/plugins/`
2. Activate via Plugins
3. Configure under Events → Settings
4. See Events → Documentation for shortcodes and help
5. Create events

== Frequently Asked Questions ==

= How do I display the calendar? =

Use `[twec_calendar]` or the events archive. Examples: `[twec_calendar view="month"]`, `[twec_calendar view="day"]`.

= Does free include recurring events? =

No—recurring events are Premium. Free covers single events fully.

= Can I hide past events? =

Yes. Events → Settings → enable “Hide Past Events”.

= Is it mobile-friendly? =

Yes. Layouts are responsive on desktop, tablet, and phone.

= Requirements? =

WordPress 6.5+, PHP 7.4+. Google Maps needs a Maps API key.

= Stripe / PayPal payment history? =

Successful Checkout/captures via webhooks appear under **Events → Payments**. Older charges from before that feature are not backfilled.

= Can non-admins manage Payments or Emails? =

Default capability is `manage_options`. Developers can filter `twec_manage_payment_log_cap` and `twec_manage_emails_cap` (Emails also uses `option_page_capability_twec_settings_group`).

== Changelog ==

= 1.0.30 =
* Security: Password-protected event body text is no longer exposed via ICS subscribe, iCal/Google Calendar export, SEO JSON-LD, Abilities API, or RSS. Reported by independent security researcher kta1kri.
* Fix: Plugin Check — payment-log list/privacy queries bind filters per clause (no unfinished prepare / wrong replacement counts).

= 1.0.27 =
* Security: RSVP cancel no longer accepts an email address alone. Cancelling requires a signed per-reservation link from email (or a matching logged-in account / staff). The shortcode offers "Email me a cancel link". Reported by independent security researcher kta1kri.
* Fix: Safer prepared SQL in the payment privacy export for Plugin Check.

Earlier releases: see changelog.txt in the plugin folder.

== Upgrade Notice ==

= 1.0.30 =
Security: password-protected event descriptions stay hidden from public feeds and exports (reported by kta1kri). Update promptly.

= 1.0.27 =
Security release: RSVP cancel now requires a signed email link (reported by kta1kri). Update promptly. Back up first.
