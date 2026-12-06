# PlanIt Event Manager – Event structured data (JSON-LD)

This plugin outputs **Schema.org** `Event` data on single event pages. Configure **SEO: Event schema output** under *Events → Settings*:

| Mode | Behavior |
|------|----------|
| **Auto** (default) | Feeds a supported SEO plugin when active; otherwise prints PlanIt native JSON-LD |
| **PlanIt native** | Always prints PlanIt JSON-LD in `wp_head` |
| **SEO plugin only** | Delegates to SEO plugin adapters only (no native script tag) |
| **Off** | No Event JSON-LD from PlanIt |

## What is output

- **`@type`**: `Event` (Google rich results for events expect `Event` with valid dates and location/attendance where applicable; see [Google Event structured data](https://developers.google.com/search/docs/appearance/structured-data/event)).
- **`eventStatus`**: `https://schema.org/EventScheduled` (cancelled/postponed can be added later).
- **`eventAttendanceMode`**: driven by the per-event **Attendance** field:
  - In person → `OfflineEventAttendanceMode`
  - Online → `OnlineEventAttendanceMode` (location uses `VirtualLocation` with your online URL)
  - Hybrid → `MixedEventAttendanceMode` (location can include place + virtual)
- **`location`**: `Place` (venue) and/or `VirtualLocation` (online/hybrid) as required.
- **`organizer`**: `Organization` from the linked **Organizer** (name, email, phone, url when present). If no organizer is selected, the **site** is used as a fallback `Organization` (name + URL, optional logo from the theme/site logo).
- **`offers`**: when a **cost** is set (Premium), an `Offer` is included; validate price formats for your region in Search Console.
- **Filters**: `twec_event_json_ld` filters native JSON-LD; `twec_event_schema_entity` filters the Event entity passed to SEO plugins; `twec_seo_output_event_meta` can disable all output; `twec_seo_event_currency` filters offer currency (default `USD`).
- **Extensibility**: `twec_seo_schema_providers` registers additional SEO plugin slugs; `twec_seo_register_schema_providers` fires after built-in adapters load.

### Public API (for custom integrations)

```php
$data   = TWEC_SEO::get_event_data( $event_id );
$entity = TWEC_SEO::get_event_schema_entity( $event_id ); // no @context
$json   = TWEC_SEO::get_event_schema( $event_id );          // full native document
```

## SEO plugin setup

- **Rank Math**: set the event post type schema to **Event** (optional); PlanIt merges venue, dates, and organizer via `rank_math/json_ld`.
- **SEOPress**: enable Event schema for `twec_event` posts; PlanIt enriches manual and automatic Event output.
- **Yoast SEO**: PlanIt adds an Event graph piece via `wpseo_schema_graph_pieces` and links the WebPage node with `wpseo_schema_webpage`.
- **All in One SEO**: PlanIt merges or appends Event data via `aioseo_schema_graph` (Pro Event UI optional).

## Admin notices

PlanIt shows a dismissible warning on Events admin screens when:

- **PlanIt native** is selected while an SEO plugin is active (duplicate Event JSON-LD risk), or
- **SEO plugin only** is selected but no supported plugin is detected (missing markup).

## Testing

1. **Google Rich Results Test**: paste a published single-event URL.
2. **Settings**: Use **Auto** when an SEO plugin is active to avoid duplicate Event JSON-LD.
3. **View source**: confirm a single Event block (or one Event node inside the SEO plugin graph).

## VirtualEvent / ScheduledEvent

Google’s current documentation centers on the **`Event`** type with `eventAttendanceMode` and dates—not separate `@type` values such as `VirtualEvent` for general rich results. This plugin therefore keeps `Event` and maps attendance correctly. You can still adjust the graph via `twec_event_json_ld` if a future spec or regional requirement needs a different shape.
