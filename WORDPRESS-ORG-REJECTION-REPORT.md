# WordPress Plugin Directory - Security & Reliability Rejection Report

**Plugin:** The Event Calendar  
**Reviewer:** Lead Reviewer - WordPress Plugin Directory Team  
**Date:** 2024  
**Status:** ❌ **REJECTED** - Critical Security Violations Found

---

## EXECUTIVE SUMMARY

This plugin contains **CRITICAL SECURITY VIOLATIONS** in three mandatory categories that must be resolved before approval:

1. **File & Directory Resolution:** 1 violation (commented code still violates guidelines)
2. **Nonce + Permission Pair:** 8 violations (missing required security pairs)
3. **Late Escaping (Output Security):** 2 violations (unescaped JavaScript output)

**Total Violations:** 11 critical issues requiring immediate fixes.

---

## CATEGORY 1: File & Directory Resolution Violations

**Rule:** Cannot use `dirname(__DIR__, 2)` or hardcoded path separators. Must use `plugin_dir_path()`, `plugins_url()`, or `wp_upload_dir()`.

### Violations Found:

#### 1. `includes/class-twec-i18n.php` - Line 33
**Violation:** Commented code contains `dirname( dirname( plugin_basename( __FILE__ ) ) )` with hardcoded path separator `/languages/`
```php
// dirname( dirname( plugin_basename( __FILE__ ) ) ) . '/languages/'
```
**Issue:** Even though commented, this code violates the guideline. Commented code should be removed entirely or rewritten to use proper WordPress functions.
**Severity:** HIGH - Commented code should not contain violations
**Required Fix:** Remove the commented code or rewrite using `plugin_dir_path()` if needed.

---

## CATEGORY 2: The "Nonce + Permission" Pair Violations

**Rule:** Every `$_GET`, `$_POST`, `$_REQUEST` access MUST have BOTH:
1. Nonce Check: `check_admin_referer()`, `check_ajax_referer()`, or `wp_verify_nonce()`
2. Permission Check: `current_user_can('capability')`

**CRITICAL:** Accessing these superglobals in global scope (outside functions) is STRICTLY FORBIDDEN.

### Violations Found:

#### 2. `public/partials/twec-archive-events.php` - Line 31
**Violation:** `$_GET['event_category']` accessed in **GLOBAL SCOPE** (template file, outside any function)
```php
$get_category = isset( $_GET['event_category'] ) ? sanitize_text_field( wp_unslash( $_GET['event_category'] ) ) : '';
```
**Issue:** 
- ❌ Accessed in global scope (FORBIDDEN)
- ❌ No nonce verification
- ❌ No permission check
**Severity:** CRITICAL - Global scope access is strictly forbidden
**Required Fix:** Move to a function/method with proper nonce + permission checks, or use WordPress query vars.

#### 3. `public/partials/twec-archive-events.php` - Line 61
**Violation:** `$_GET['view']` accessed in **GLOBAL SCOPE** (template file, outside any function)
```php
$get_view = isset( $_GET['view'] ) ? sanitize_text_field( wp_unslash( $_GET['view'] ) ) : '';
```
**Issue:**
- ❌ Accessed in global scope (FORBIDDEN)
- ❌ No nonce verification
- ❌ No permission check
**Severity:** CRITICAL - Global scope access is strictly forbidden
**Required Fix:** Move to a function/method with proper nonce + permission checks, or use WordPress query vars.

#### 4. `public/partials/twec-calendar.php` - Line 20
**Violation:** `$_GET['date']` accessed in **GLOBAL SCOPE** (template file, outside any function)
```php
$get_date = isset( $_GET['date'] ) ? sanitize_text_field( wp_unslash( $_GET['date'] ) ) : '';
```
**Issue:**
- ❌ Accessed in global scope (FORBIDDEN)
- ❌ No nonce verification
- ❌ No permission check
**Severity:** CRITICAL - Global scope access is strictly forbidden
**Required Fix:** Move to a function/method with proper nonce + permission checks, or use WordPress query vars.

#### 5. `public/class-twec-public.php` - Line 168-169 (`ajax_get_calendar()` method)
**Violation:** `$_POST['view']` and `$_POST['date']` accessed with nonce check but **INSUFFICIENT permission check**
```php
// Line 157: Has nonce check ✓
if ( ! check_ajax_referer( 'twec_ajax_get_calendar', 'nonce', false ) ) { ... }

// Line 163: Permission check is CONDITIONAL (only for logged-in users) ❌
if ( is_user_logged_in() && ! current_user_can( 'read' ) ) { ... }

// Line 168-169: $_POST accessed
$view = isset( $_POST['view'] ) ? sanitize_text_field( wp_unslash( $_POST['view'] ) ) : 'month';
$date = isset( $_POST['date'] ) ? sanitize_text_field( wp_unslash( $_POST['date'] ) ) : current_time( 'Y-m-d' );
```
**Issue:**
- ✓ Has nonce check
- ❌ Permission check is conditional - only checks if user is logged in
- ❌ Public (non-logged-in) users can access `$_POST` without permission check
**Severity:** HIGH - Permission check must be unconditional or properly scoped
**Required Fix:** Ensure permission check applies to all users accessing `$_POST`, or document why public access is acceptable with proper validation.

#### 6. `public/class-twec-public.php` - Line 724, 730 (`handle_ical_export()` method)
**Violation:** `$_GET['twec_export']` and `$_GET['event_id']` accessed **WITHOUT nonce + permission pair**
```php
// Line 724: $_GET accessed
$export = isset( $_GET['twec_export'] ) ? sanitize_text_field( wp_unslash( $_GET['twec_export'] ) ) : '';

// Line 730: $_GET accessed
$event_id = isset( $_GET['event_id'] ) ? absint( wp_unslash( $_GET['event_id'] ) ) : 0;
```
**Issue:**
- ❌ No nonce verification
- ❌ No permission check
- ❌ Comment says "Public-facing export link" but this does NOT exempt from security requirements
**Severity:** CRITICAL - Missing both required security checks
**Required Fix:** Add nonce verification AND permission check (or document why public read-only access is acceptable with proper validation).

#### 7. `public/class-twec-public.php` - Line 789, 795 (`handle_google_calendar_export()` method)
**Violation:** `$_GET['twec_export']` and `$_GET['event_id']` accessed **WITHOUT nonce + permission pair**
```php
// Line 789: $_GET accessed
$export = isset( $_GET['twec_export'] ) ? sanitize_text_field( wp_unslash( $_GET['twec_export'] ) ) : '';

// Line 795: $_GET accessed
$event_id = isset( $_GET['event_id'] ) ? absint( wp_unslash( $_GET['event_id'] ) ) : 0;
```
**Issue:**
- ❌ No nonce verification
- ❌ No permission check
- ❌ Comment says "Public-facing export link" but this does NOT exempt from security requirements
**Severity:** CRITICAL - Missing both required security checks
**Required Fix:** Add nonce verification AND permission check (or document why public read-only access is acceptable with proper validation).

#### 8. `admin/class-twec-admin.php` - Line 175 (`admin_init()` method)
**Violation:** `$_GET['action']` accessed **BEFORE nonce + permission checks**
```php
// Line 175: $_GET accessed BEFORE security checks
$action = isset( $_GET['action'] ) ? sanitize_text_field( wp_unslash( $_GET['action'] ) ) : '';

// Line 176: Then checks action value
if ( 'twec_download_csv_template' === $action ) {
    // Line 178: THEN checks permission
    if ( ! current_user_can( 'manage_options' ) ) { ... }
    // Line 183: THEN checks nonce
    if ( ! isset( $_GET['_wpnonce'] ) || ! wp_verify_nonce( ... ) ) { ... }
}
```
**Issue:**
- ❌ `$_GET['action']` is accessed BEFORE nonce verification
- ❌ `$_GET['action']` is accessed BEFORE permission check
- ❌ Security checks must come BEFORE any `$_GET`/`$_POST` access
**Severity:** HIGH - Security checks must precede superglobal access
**Required Fix:** Move nonce + permission checks to the very top, before accessing `$_GET['action']`.

#### 9. `admin/class-twec-admin.php` - Line 162 (`admin_init()` method)
**Violation:** `$_POST['twec_flush_rewrite_rules']` accessed **BEFORE nonce + permission checks**
```php
// Line 162: $_POST accessed
if ( isset( $_POST['twec_flush_rewrite_rules'] ) ) {
    // Line 163: THEN checks permission
    if ( ! current_user_can( 'manage_options' ) ) { ... }
    // Line 166: THEN checks nonce
    if ( ! check_admin_referer( 'twec_flush_rewrite_rules' ) ) { ... }
}
```
**Issue:**
- ❌ `$_POST['twec_flush_rewrite_rules']` is accessed BEFORE nonce verification
- ❌ `$_POST['twec_flush_rewrite_rules']` is accessed BEFORE permission check
- ❌ Security checks must come BEFORE any `$_GET`/`$_POST` access
**Severity:** HIGH - Security checks must precede superglobal access
**Required Fix:** Move nonce + permission checks to the very top, before accessing `$_POST`.

#### 10. `admin/class-twec-admin.php` - Line 191 (`admin_init()` method)
**Violation:** `$_POST['twec_create_test_events']` accessed **BEFORE nonce + permission checks**
```php
// Line 191: $_POST accessed
if ( isset( $_POST['twec_create_test_events'] ) ) {
    // Line 192: THEN checks permission
    if ( ! current_user_can( 'manage_options' ) ) { ... }
    // Line 195: THEN checks nonce
    if ( ! check_admin_referer( 'twec_create_test_events' ) ) { ... }
}
```
**Issue:**
- ❌ `$_POST['twec_create_test_events']` is accessed BEFORE nonce verification
- ❌ `$_POST['twec_create_test_events']` is accessed BEFORE permission check
**Severity:** HIGH - Security checks must precede superglobal access
**Required Fix:** Move nonce + permission checks to the very top, before accessing `$_POST`.

#### 11. `admin/class-twec-admin.php` - Line 203 (`admin_init()` method)
**Violation:** `$_POST['twec_delete_test_events']` accessed **BEFORE nonce + permission checks**
```php
// Line 203: $_POST accessed
if ( isset( $_POST['twec_delete_test_events'] ) ) {
    // Line 204: THEN checks permission
    if ( ! current_user_can( 'manage_options' ) ) { ... }
    // Line 207: THEN checks nonce
    if ( ! check_admin_referer( 'twec_delete_test_events' ) ) { ... }
}
```
**Issue:**
- ❌ `$_POST['twec_delete_test_events']` is accessed BEFORE nonce verification
- ❌ `$_POST['twec_delete_test_events']` is accessed BEFORE permission check
**Severity:** HIGH - Security checks must precede superglobal access
**Required Fix:** Move nonce + permission checks to the very top, before accessing `$_POST`.

---

## CATEGORY 3: Late Escaping (Output Security) Violations

**Rule:** "Sanitize early, Escape Late." All data must be escaped at the exact moment it is echoed/printed. For `wp_add_inline_script` and `wp_localize_script`, PHP variables passed into JavaScript strings MUST be escaped (e.g., `esc_js()`, `esc_url()`).

### Violations Found:

#### 12. `public/class-twec-public.php` - Line 62 (`enqueue_scripts()` method)
**Violation:** PHP variable `$google_maps_api_key` passed to JavaScript via `wp_localize_script()` without proper JavaScript escaping
```php
wp_localize_script(
    'twec-public',
    'twecData',
    array(
        'ajaxUrl'          => esc_url( admin_url( 'admin-ajax.php' ) ), // ✓ Correctly escaped
        'nonce'            => wp_create_nonce( 'twec_ajax_get_calendar' ), // ✓ Safe (nonce)
        'googleMapsApiKey' => sanitize_text_field( $google_maps_api_key ), // ❌ WRONG - Should use esc_js()
    )
);
```
**Issue:**
- ❌ `sanitize_text_field()` is for HTML/input sanitization, NOT for JavaScript output
- ❌ Should use `esc_js()` for JavaScript string values
- ❌ This variable will be output in JavaScript context and must be properly escaped
**Severity:** HIGH - XSS vulnerability in JavaScript output
**Required Fix:** Change `sanitize_text_field( $google_maps_api_key )` to `esc_js( $google_maps_api_key )`

#### 13. `admin/class-twec-admin.php` - Line 62 (`enqueue_scripts()` method)
**Violation:** Translation string passed to JavaScript via `wp_localize_script()` - needs verification
```php
wp_localize_script(
    'twec-admin',
    'twecAdminData',
    array(
        'deleteTestEventsConfirm' => esc_html__( 'Are you sure you want to delete all test events? This action cannot be undone.', 'the-event-calendar' ),
    )
);
```
**Issue:**
- ⚠️ `esc_html__()` is for HTML output, NOT JavaScript
- ⚠️ Should use `esc_js()` for JavaScript string values
- ⚠️ Translation functions return strings that need JavaScript escaping
**Severity:** MEDIUM - Should use `esc_js()` instead of `esc_html__()` for JavaScript context
**Required Fix:** Change `esc_html__()` to `esc_js( __( '...', 'the-event-calendar' ) )` or use `wp_json_encode()` for proper escaping.

---

## SUMMARY OF VIOLATIONS

| Category | Violations | Severity |
|----------|-----------|----------|
| **Category 1: File & Directory Resolution** | 1 | HIGH |
| **Category 2: Nonce + Permission Pair** | 8 | CRITICAL |
| **Category 3: Late Escaping (Output Security)** | 2 | HIGH |
| **TOTAL** | **11** | **CRITICAL** |

---

## REQUIRED ACTIONS BEFORE RESUBMISSION

1. **Remove or fix all commented code** containing `dirname()` with hardcoded paths
2. **Move all `$_GET`/`$_POST` access from global scope** to functions with proper security
3. **Add nonce + permission checks BEFORE** accessing any superglobals
4. **Fix JavaScript escaping** in `wp_localize_script()` calls
5. **Verify all security checks** are in the correct order (nonce + permission BEFORE superglobal access)

---

## ADDITIONAL NOTES

- The plugin uses `TWEC_PLUGIN_DIR` and `TWEC_PLUGIN_URL` constants which are correctly defined using `plugin_dir_path(__FILE__)` and `plugin_dir_url(__FILE__)`. This is ACCEPTABLE.
- String concatenation with these constants (e.g., `TWEC_PLUGIN_DIR . 'includes/...'`) is ACCEPTABLE as the constant itself uses proper WordPress functions.
- Meta box save functions (`save_event_meta`, `save_venue_meta`, `save_organizer_meta`) have nonce checks and permission checks, but the ORDER needs verification - permission check should come BEFORE `$_POST` access.

---

**REVIEWER SIGNATURE:** Lead Reviewer - WordPress Plugin Directory Team  
**STATUS:** ❌ **REJECTED - DO NOT APPROVE UNTIL ALL VIOLATIONS ARE RESOLVED**
