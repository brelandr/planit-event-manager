# WordPress Plugin Directory - Security & Reliability Rejection Report
**COMPREHENSIVE AUDIT**

**Plugin:** The Event Calendar  
**Reviewer:** Lead Reviewer - WordPress Plugin Directory Team  
**Date:** 2025-01-02  
**Status:** ❌ **REJECTED** - Critical Security Violations Found

---

## EXECUTIVE SUMMARY

This plugin contains **CRITICAL SECURITY VIOLATIONS** in three mandatory categories that must be resolved before approval:

1. **File & Directory Resolution:** 1 violation (commented code still violates guidelines)
2. **Nonce + Permission Pair:** 6 violations (missing required security pairs, global scope access)
3. **Late Escaping (Output Security):** 2 violations (improper JavaScript escaping in wp_localize_script)

**Total Violations:** 9 critical issues requiring immediate fixes.

---

## CATEGORY 1: File & Directory Resolution Violations

**Rule:** Cannot use `dirname(__DIR__, 2)` or hardcoded path separators (like `/` or `\\`) to define paths. Must use `plugin_dir_path()`, `plugins_url()`, or `wp_upload_dir()`.

### Violations Found:

#### 1. `includes/class-twec-i18n.php` - Line 33
**Violation:** Commented code contains `dirname( dirname( plugin_basename( __FILE__ ) ) )` with hardcoded path separator `/languages/`
```php
// load_plugin_textdomain(
// 'the-event-calendar',
// false,
// dirname( dirname( plugin_basename( __FILE__ ) ) ) . '/languages/'
// ); // WordPress automatically loads translations since 4.6.
```
**Issue:** 
- ❌ Even though commented, this code violates the guideline
- ❌ Uses `dirname()` with hardcoded path separator `/languages/`
- ❌ Commented code should be removed entirely or rewritten to use proper WordPress functions

**Severity:** HIGH - Commented code should not contain violations

**Required Fix:** Remove the commented code entirely or rewrite using `plugin_dir_path()` if needed.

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
$selected_category = isset( $_GET['event_category'] ) ? sanitize_key( wp_unslash( $_GET['event_category'] ) ) : '';
```
**Issue:**
- ❌ Accessed in global scope (FORBIDDEN)
- ❌ No nonce verification
- ❌ No permission check
- ❌ Template files cannot have security checks, so this must be moved to a function/method

**Severity:** CRITICAL - Global scope access is strictly forbidden

**Required Fix:** Move to a function/method in the public class and pass sanitized variable to the template, or use WordPress query vars (`get_query_var()`).

---

#### 3. `public/partials/twec-archive-events.php` - Line 56
**Violation:** `$_GET['view']` accessed in **GLOBAL SCOPE** (template file, outside any function)
```php
$view = isset( $_GET['view'] ) ? sanitize_key( wp_unslash( $_GET['view'] ) ) : '';
```
**Issue:**
- ❌ Accessed in global scope (FORBIDDEN)
- ❌ No nonce verification
- ❌ No permission check
- ❌ Template files cannot have security checks, so this must be moved to a function/method

**Severity:** CRITICAL - Global scope access is strictly forbidden

**Required Fix:** Move to a function/method in the public class and pass sanitized variable to the template, or use WordPress query vars (`get_query_var()`).

---

#### 4. `public/partials/twec-calendar.php` - Line 18
**Violation:** `$_GET['date']` accessed in **GLOBAL SCOPE** (template file, outside any function)
```php
$current_date = isset( $_GET['date'] ) ? sanitize_text_field( wp_unslash( $_GET['date'] ) ) : current_time( 'Y-m-d' );
```
**Issue:**
- ❌ Accessed in global scope (FORBIDDEN)
- ❌ No nonce verification
- ❌ No permission check
- ❌ Template files cannot have security checks, so this must be moved to a function/method

**Severity:** CRITICAL - Global scope access is strictly forbidden

**Required Fix:** Move to a function/method in the public class and pass sanitized variable to the template, or use WordPress query vars (`get_query_var()`).

---

#### 5. `public/class-twec-public.php` - Lines 173-174 (`ajax_get_calendar()` method)
**Violation:** `$_POST['view']` and `$_POST['date']` accessed with nonce check but **INSUFFICIENT permission check**
```php
// Line 162: Has nonce check ✓
if ( ! check_ajax_referer( 'twec_ajax_get_calendar', 'nonce', false ) ) { ... }

// Line 168: Permission check is CONDITIONAL (only for logged-in users) ❌
if ( is_user_logged_in() && ! current_user_can( 'read' ) ) { ... }

// Line 173-174: $_POST accessed
$view = isset( $_POST['view'] ) ? sanitize_text_field( wp_unslash( $_POST['view'] ) ) : 'month';
$date = isset( $_POST['date'] ) ? sanitize_text_field( wp_unslash( $_POST['date'] ) ) : current_time( 'Y-m-d' );
```
**Issue:**
- ✓ Has nonce check
- ❌ Permission check is conditional - only checks if user is logged in
- ❌ For public AJAX (`wp_ajax_nopriv_`), permission check should be unconditional or explicitly documented why it's public-only
- ❌ WordPress.org requires explicit permission checks for all user input processing

**Severity:** HIGH - Conditional permission checks are insufficient

**Required Fix:** 
- If this is truly public (read-only), add explicit comment: `// Public read-only operation - no permission check required for public data`
- If logged-in users need permission, check `current_user_can('read')` unconditionally before accessing `$_POST`

---

#### 6. `public/class-twec-public.php` - Lines 723, 729 (`handle_ical_export()` method)
**Violation:** `$_GET['twec_export']` and `$_GET['event_id']` accessed **WITHOUT nonce verification or permission check**
```php
// Line 722: phpcs:ignore comment claims "Public-facing export link, not a form submission"
$export = isset( $_GET['twec_export'] ) ? sanitize_text_field( wp_unslash( $_GET['twec_export'] ) ) : '';
// ...
$event_id = isset( $_GET['event_id'] ) ? absint( wp_unslash( $_GET['event_id'] ) ) : 0;
```
**Issue:**
- ❌ No nonce verification
- ❌ No permission check
- ❌ Even for public exports, WordPress.org requires nonce verification to prevent CSRF
- ❌ Comment claims it's "not a form submission" but it's still user input that triggers an action

**Severity:** HIGH - All user input processing requires nonce + permission checks

**Required Fix:** Add nonce verification using `wp_verify_nonce()` with a public-facing nonce, and document why permission check is skipped (if data is strictly public).

---

#### 7. `public/class-twec-public.php` - Lines 788, 794 (`handle_google_calendar_export()` method)
**Violation:** `$_GET['twec_export']` and `$_GET['event_id']` accessed **WITHOUT nonce verification or permission check**
```php
// Line 787: phpcs:ignore comment claims "Public-facing export link, not a form submission"
$export = isset( $_GET['twec_export'] ) ? sanitize_text_field( wp_unslash( $_GET['twec_export'] ) ) : '';
// ...
$event_id = isset( $_GET['event_id'] ) ? absint( wp_unslash( $_GET['event_id'] ) ) : 0;
```
**Issue:**
- ❌ No nonce verification
- ❌ No permission check
- ❌ Even for public exports, WordPress.org requires nonce verification to prevent CSRF
- ❌ Comment claims it's "not a form submission" but it's still user input that triggers an action

**Severity:** HIGH - All user input processing requires nonce + permission checks

**Required Fix:** Add nonce verification using `wp_verify_nonce()` with a public-facing nonce, and document why permission check is skipped (if data is strictly public).

---

## CATEGORY 3: Late Escaping (Output Security) Violations

**Rule:** "Sanitize early, Escape Late." All data must be escaped at the exact moment it is echoed/printed. For `wp_add_inline_script` and `wp_localize_script`, PHP variables passed into JavaScript strings MUST be escaped (e.g., `esc_js()`, `esc_url()`).

### Violations Found:

#### 8. `public/class-twec-public.php` - Line 67 (`enqueue_scripts()` method)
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
- ❌ `sanitize_text_field()` is for HTML/text sanitization, NOT JavaScript escaping
- ❌ Data passed to JavaScript via `wp_localize_script()` must use `esc_js()` for string values
- ❌ This can lead to XSS if the API key contains JavaScript-breaking characters

**Severity:** HIGH - Improper escaping in JavaScript context

**Required Fix:** Change `sanitize_text_field( $google_maps_api_key )` to `esc_js( $google_maps_api_key )`

---

#### 9. `admin/class-twec-admin.php` - Line 67 (`enqueue_scripts()` method)
**Violation:** Translation string passed to JavaScript via `wp_localize_script()` using wrong escaping function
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
- ❌ `esc_html__()` is for HTML output, NOT JavaScript
- ❌ Should use `esc_js()` for JavaScript string values
- ❌ Translation functions should be wrapped: `esc_js( __( '...', 'text-domain' ) )`

**Severity:** HIGH - Improper escaping in JavaScript context

**Required Fix:** Change `esc_html__( ... )` to `esc_js( __( 'Are you sure you want to delete all test events? This action cannot be undone.', 'the-event-calendar' ) )`

---

## SUMMARY OF VIOLATIONS

| Category | File | Line(s) | Issue | Severity |
|----------|------|---------|-------|----------|
| **1. File & Directory Resolution** |
| 1 | `includes/class-twec-i18n.php` | 33 | Commented code with `dirname()` and hardcoded path | HIGH |
| **2. Nonce + Permission Pair** |
| 2 | `public/partials/twec-archive-events.php` | 31 | `$_GET['event_category']` in global scope, no nonce/permission | CRITICAL |
| 3 | `public/partials/twec-archive-events.php` | 56 | `$_GET['view']` in global scope, no nonce/permission | CRITICAL |
| 4 | `public/partials/twec-calendar.php` | 18 | `$_GET['date']` in global scope, no nonce/permission | CRITICAL |
| 5 | `public/class-twec-public.php` | 173-174 | `$_POST['view']`/`$_POST['date']` - conditional permission check | HIGH |
| 6 | `public/class-twec-public.php` | 723, 729 | `$_GET` in export handler - no nonce/permission | HIGH |
| 7 | `public/class-twec-public.php` | 788, 794 | `$_GET` in export handler - no nonce/permission | HIGH |
| **3. Late Escaping** |
| 8 | `public/class-twec-public.php` | 67 | `wp_localize_script()` - `sanitize_text_field()` instead of `esc_js()` | HIGH |
| 9 | `admin/class-twec-admin.php` | 67 | `wp_localize_script()` - `esc_html__()` instead of `esc_js()` | HIGH |

---

## REQUIRED FIXES

### Priority 1: CRITICAL (Must Fix Immediately)

1. **Remove or fix commented code** in `includes/class-twec-i18n.php` line 33
2. **Move `$_GET` access out of global scope** in:
   - `public/partials/twec-archive-events.php` lines 31, 56
   - `public/partials/twec-calendar.php` line 18
3. **Add nonce + permission checks** to export handlers in `public/class-twec-public.php`

### Priority 2: HIGH (Must Fix Before Approval)

4. **Fix conditional permission check** in `ajax_get_calendar()` method
5. **Fix JavaScript escaping** in `wp_localize_script()` calls (2 instances)

---

## ADDITIONAL NOTES

- The plugin uses `TWEC_PLUGIN_DIR` and `TWEC_PLUGIN_URL` constants which are correctly defined using `plugin_dir_path(__FILE__)` and `plugin_dir_url(__FILE__)`. This is ACCEPTABLE.
- String concatenation with these constants (e.g., `TWEC_PLUGIN_DIR . 'includes/...'`) is ACCEPTABLE as the constant itself uses proper WordPress functions.
- Meta box save functions have both nonce checks and permission checks - these are ACCEPTABLE.
- Most other `$_POST`/`$_GET` accesses in admin/includes files have proper security checks - these are ACCEPTABLE.

---

## NEXT STEPS

1. Fix all 9 violations listed above
2. Re-submit the plugin for review
3. Ensure all fixes follow WordPress.org security guidelines exactly

**This plugin cannot be approved until all violations are resolved.**
