# External API and Third-Party Service Audit Report

**Plugin:** PlanIt Event Manager (Free Version)  
**Date:** 2024  
**Auditor:** Senior WordPress Developer

---

## Executive Summary

This audit identified **3 external third-party services** with external connections:
1. **Google Maps JavaScript API** (maps.googleapis.com)
2. **Google Calendar** (www.google.com/calendar)
3. **Land Tech Web Designs** (landtechwebdesigns.com) - Premium upgrade links

**No server-side HTTP requests** were found (no `wp_remote_get()`, `wp_remote_post()`, or `curl` calls).

---

## Detailed Findings

### 1. Google Maps JavaScript API

**Service:** Google Maps JavaScript API  
**Domain:** `maps.googleapis.com`  
**URL Pattern:** `https://maps.googleapis.com/maps/api/js?key={API_KEY}`

**Location in Code:**
- **File:** `public/class-twec-public.php`
- **Line:** 78
- **Function:** `TWEC_Public::enqueue_scripts()`

**Implementation Details:**
```php
if ( ! empty( $google_maps_api_key ) ) {
    $sanitized_key = sanitize_text_field( $google_maps_api_key );
    wp_enqueue_script(
        'google-maps',
        'https://maps.googleapis.com/maps/api/js?key=' . esc_attr( $sanitized_key ),
        array(),
        TWEC_VERSION,
        true
    );
}
```

**Data Being Sent:**
- **API Key:** Google Maps API key (stored in plugin settings)
  - Source: `twec_settings['google_maps_api_key']` (user-configured)
  - Sanitization: `sanitize_text_field()` before URL encoding
  - Escape: `esc_attr()` in URL

**How Data is Used:**
- The API key is sent as a URL query parameter to Google Maps API
- Used to load Google Maps JavaScript library on the frontend
- Required for displaying venue maps and calendar map view

**Client-Side Usage:**
- **File:** `public/js/twec-public.js`
- Uses `google.maps` JavaScript API after script loads
- Creates map instances, markers, and info windows
- Displays venue latitude/longitude coordinates

**Data Transmitted to Google:**
- API key (in URL)
- Venue coordinates (latitude/longitude) - passed from server to client-side JavaScript
- Event data (title, URL, venue name, date) - embedded in page HTML/JSON
- User's IP address (inherent in HTTP request)
- Referrer URL (inherent in HTTP request)

**Storage Location of API Key:**
- WordPress options table: `twec_settings['google_maps_api_key']`
- Settings page: Admin → Events → Settings → Google Maps API Key
- Default: Empty string (optional feature)

**Privacy & Security Notes:**
- ✅ API key is user-configurable (not hardcoded)
- ✅ API key is sanitized before use
- ✅ API key is passed to Google only when feature is enabled
- ⚠️ API key is exposed in HTML source (normal for Google Maps implementation)
- ⚠️ Venue coordinates and event data are transmitted to Google Maps API (required for map functionality)

---

### 2. Google Calendar Export (Redirect)

**Service:** Google Calendar  
**Domain:** `www.google.com`  
**URL Pattern:** `https://www.google.com/calendar/render?action=TEMPLATE&...`

**Location in Code:**
- **File:** `public/class-twec-public.php`
- **Line:** 828-838
- **Function:** `TWEC_Public::handle_google_calendar_export()`

**Implementation Details:**
```php
$url = 'https://www.google.com/calendar/render?action=TEMPLATE';
$url .= '&text=' . rawurlencode( $event->post_title );
$url .= '&dates=' . gmdate( 'Ymd\THis', strtotime( $start_date ) ) . '/' . gmdate( 'Ymd\THis', strtotime( $end_date ) );
$url .= '&details=' . rawurlencode( wp_strip_all_tags( $event->post_content ) );
$event_permalink = get_permalink( $event_id );
if ( $event_permalink ) {
    $url .= '&location=' . rawurlencode( $event_permalink );
}
wp_safe_redirect( esc_url_raw( $url ) );
```

**Data Being Sent:**
- **Event Title:** `$event->post_title` (rawurlencoded)
- **Start Date:** Formatted as `Ymd\THis` (UTC)
- **End Date:** Formatted as `Ymd\THis` (UTC)
- **Event Description:** `$event->post_content` (HTML stripped, rawurlencoded)
- **Event Permalink:** WordPress post permalink (rawurlencoded)

**How Data is Used:**
- User-initiated action (clicking "Add to Google Calendar" button)
- Redirects user to Google Calendar with pre-filled event data
- User must be logged into Google Calendar to save

**Data Transmitted to Google:**
- Event title
- Event start/end dates (times)
- Event description/content
- Event permalink URL
- User's IP address (inherent in HTTP redirect)
- Referrer URL (WordPress site URL)

**Privacy & Security Notes:**
- ✅ User-initiated action (requires explicit click)
- ✅ Nonce verification required before redirect
- ✅ Data is URL-encoded before transmission
- ✅ HTML tags stripped from description
- ⚠️ Event data is visible in URL query parameters
- ⚠️ Data transmitted to Google (required for calendar integration)

**Trigger:**
- Nonce-protected link: `?twec_export=google&event_id={ID}&_wpnonce={nonce}`
- Nonce action: `twec_export_google`

---

### 3. Land Tech Web Designs (Premium Upgrade Links)

**Service:** Land Tech Web Designs (Premium Plugin Sales)  
**Domain:** `landtechwebdesigns.com`  
**URL:** `https://landtechwebdesigns.com/planit-event-manager-premium`

**Location in Code:**
- **File:** `includes/class-twec-premium.php`
- **Line:** 25
- **Constant:** `TWEC_Premium::UPGRADE_URL`

**Implementation Details:**
- Used in upgrade notices and links
- Displayed in admin settings, meta boxes, and frontend upgrade prompts
- Links open in new tab (`target="_blank"`)

**Data Being Sent:**
- None (link only, no data transmitted)
- User's IP address (inherent in HTTP request)
- Referrer URL (WordPress site URL)

**Privacy & Security Notes:**
- ✅ No user data transmitted
- ✅ Link-only (no API calls)
- ✅ Opens in new tab (no data sharing)

**Other External URLs (Information Only):**
- `https://wordpress.org/plugins/planit-event-manager/` - Documentation link (no data sent)

---

## Data Flow Summary

### Google Maps API Data Flow:
1. **Server-Side:**
   - Reads API key from WordPress options: `get_option('twec_settings')`
   - Reads venue coordinates from post meta: `get_post_meta($venue_id, '_twec_venue_latitude/longitude')`
   - Reads event data: titles, URLs, dates

2. **Client-Side:**
   - API key embedded in script tag URL
   - Venue coordinates embedded in HTML data attributes
   - Event data embedded in JSON within HTML data attributes
   - JavaScript uses Google Maps API to render maps

3. **Transmitted to Google:**
   - API key (query parameter)
   - User's browser automatically sends IP, referrer, user-agent
   - Map API requests may include coordinates (handled by Google Maps library)

### Google Calendar Export Data Flow:
1. **User Action:**
   - User clicks "Add to Google Calendar" button
   - JavaScript/nonced link triggers PHP function

2. **Server-Side Processing:**
   - Nonce verification: `wp_verify_nonce($_GET['_wpnonce'], 'twec_export_google')`
   - Loads event data from database
   - Formats dates, strips HTML, URL-encodes data

3. **Redirect:**
   - `wp_safe_redirect()` sends user to Google Calendar
   - Event data in URL query parameters
   - User's browser makes request to Google

---

## Security Assessment

### ✅ Secure Practices Found:
1. **No server-side HTTP requests** - No `wp_remote_get/post()` calls found
2. **Nonce protection** - Google Calendar export requires nonce verification
3. **Input sanitization** - API key sanitized with `sanitize_text_field()`
4. **Output escaping** - URLs properly escaped with `esc_url()` and `esc_attr()`
5. **User consent** - Google Calendar export is user-initiated action
6. **Safe redirects** - Uses `wp_safe_redirect()` for Google Calendar

### ⚠️ Privacy Considerations:
1. **Google Maps API:**
   - API key exposed in HTML source (standard practice, but should use restricted keys)
   - Venue coordinates transmitted to Google (required for functionality)
   - Consider implementing API key restrictions in Google Cloud Console

2. **Google Calendar Export:**
   - Event data visible in URL (users can see it)
   - Data transmitted to Google (required for integration)

### 📋 Recommendations:
1. **Google Maps API Key:**
   - Recommend users restrict API key in Google Cloud Console
   - Add documentation about setting up restricted API keys
   - Consider adding option to load Maps API only on pages that need it

2. **Privacy Policy:**
   - Document Google Maps API usage in privacy policy
   - Document Google Calendar export functionality
   - Note that venue coordinates are transmitted to Google

3. **GDPR Compliance:**
   - Consider adding user consent for Google Maps (if required by jurisdiction)
   - Document data sharing in privacy policy

---

## Summary Table

| Service | Type | Data Sent | User Consent | Privacy Risk |
|---------|------|-----------|--------------|--------------|
| Google Maps API | External Script | API key, coordinates, IP, referrer | Optional (admin config) | Low-Medium |
| Google Calendar | Redirect/URL | Event data, IP, referrer | Explicit (user clicks) | Low |
| Land Tech Web Designs | Link | IP, referrer | N/A (link only) | None |

---

## Files Modified/Affected

**PHP Files:**
- `public/class-twec-public.php` (Lines 60-83, 828-838)
- `includes/class-twec-premium.php` (Line 25)
- `admin/class-twec-admin.php` (Lines 100-107, 505-506)
- `admin/partials/twec-admin-settings.php` (Lines 19, 54-58)

**JavaScript Files:**
- `public/js/twec-public.js` (Lines 185-250) - Google Maps usage

**Database:**
- `wp_options` table: `twec_settings['google_maps_api_key']` (user-configured)

---

**Report Generated:** $(date)  
**Status:** Complete Audit - No server-side remote requests found. All external connections are client-side (browser) initiated.

