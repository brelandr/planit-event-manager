# Nonce Security Audit Report
**Date:** 2025-01-02  
**Plugin:** The Event Calendar  
**Status:** ✅ **ALL CHECKS PASSED**

## Summary

All nonce security checks have passed. The codebase follows WordPress security best practices for nonce handling.

---

## 1. ✅ wp_unslash() Usage Before Nonce Verification

**Status:** ✅ **PASSED**

All nonce verifications correctly use `wp_unslash()` and **do NOT sanitize** nonces (which is correct - nonces should never be sanitized).

### Verified Instances:

1. **`public/class-twec-public.php:162`**
   ```php
   if ( ! check_ajax_referer( 'twec_ajax_get_calendar', 'nonce', false ) )
   ```
   ✅ Uses `check_ajax_referer()` which handles unslashing internally.

2. **`admin/class-twec-admin.php:190`**
   ```php
   if ( ! isset( $_GET['_wpnonce'] ) || ! wp_verify_nonce( wp_unslash( $_GET['_wpnonce'] ), 'twec_download_csv_template' ) )
   ```
   ✅ Uses `wp_unslash()` correctly, no sanitization.

3. **`includes/class-twec-importer.php:76`**
   ```php
   if ( ! isset( $_POST['_wpnonce'] ) || ! wp_verify_nonce( wp_unslash( $_POST['_wpnonce'] ), 'twec_import' ) )
   ```
   ✅ Uses `wp_unslash()` correctly, no sanitization.

4. **`admin/class-twec-meta-boxes.php:359, 411, 443`**
   ```php
   if ( ! isset( $_POST['twec_event_meta_nonce'] ) || ! wp_verify_nonce( wp_unslash( $_POST['twec_event_meta_nonce'] ), 'twec_save_event_meta' ) )
   ```
   ✅ All use `wp_unslash()` correctly, no sanitization.

5. **`includes/class-twec-pro-features.php:82`**
   ```php
   if ( ! isset( $_POST['twec_featured_nonce'] ) || ! wp_verify_nonce( wp_unslash( $_POST['twec_featured_nonce'] ), 'twec_save_featured' ) )
   ```
   ✅ Uses `wp_unslash()` correctly, no sanitization.

6. **`includes/class-twec-recurring.php:110`**
   ```php
   if ( ! isset( $_POST['twec_recurring_nonce'] ) || ! wp_verify_nonce( wp_unslash( $_POST['twec_recurring_nonce'] ), 'twec_save_recurring' ) )
   ```
   ✅ Uses `wp_unslash()` correctly, no sanitization.

7. **`includes/class-twec-custom-fields.php:176`**
   ```php
   if ( ! isset( $_POST['twec_custom_fields_nonce'] ) || ! wp_verify_nonce( wp_unslash( $_POST['twec_custom_fields_nonce'] ), 'twec_save_custom_fields' ) )
   ```
   ✅ Uses `wp_unslash()` correctly, no sanitization.

**Note:** All instances correctly use `wp_unslash()` and avoid sanitization. PHPCS ignore comments are appropriately placed where needed.

---

## 2. ✅ Nonce Bypass Vulnerability Check

**Status:** ✅ **PASSED**

All nonce checks use the correct pattern that prevents bypass if the nonce parameter is missing.

### Correct Pattern Used:
```php
if ( ! isset( $_POST['nonce'] ) || ! wp_verify_nonce( wp_unslash( $_POST['nonce'] ), 'action' ) ) {
    wp_die( 'Security check failed' );
}
```

This pattern ensures:
- If nonce is missing (`! isset()` = true), the condition is true → security check fails.
- If nonce is invalid (`! wp_verify_nonce()` = true), the condition is true → security check fails.

### Verified Instances:

1. **`admin/class-twec-admin.php:190`**
   ```php
   if ( ! isset( $_GET['_wpnonce'] ) || ! wp_verify_nonce( wp_unslash( $_GET['_wpnonce'] ), 'twec_download_csv_template' ) )
   ```
   ✅ Cannot be bypassed - missing nonce triggers failure.

2. **`includes/class-twec-importer.php:76`**
   ```php
   if ( ! isset( $_POST['_wpnonce'] ) || ! wp_verify_nonce( wp_unslash( $_POST['_wpnonce'] ), 'twec_import' ) )
   ```
   ✅ Cannot be bypassed - missing nonce triggers failure.

3. **All meta box save handlers** (lines 359, 411, 443 in `class-twec-meta-boxes.php`)
   ```php
   if ( ! isset( $_POST['twec_event_meta_nonce'] ) || ! wp_verify_nonce( ... ) )
   ```
   ✅ Cannot be bypassed - missing nonce triggers failure.

4. **`check_admin_referer()` and `check_ajax_referer()` usage**
   - These functions automatically handle missing nonces correctly.
   - ✅ `admin/class-twec-admin.php:171, 202, 214` - Uses `check_admin_referer()`
   - ✅ `public/class-twec-public.php:162` - Uses `check_ajax_referer()`

**No bypass vulnerabilities found.**

---

## 3. ✅ Specific Nonce Action Names

**Status:** ✅ **PASSED**

All nonce actions use specific, descriptive names rather than generic ones.

### Nonce Action Names Found:

| Action Name | Location | Purpose |
|------------|----------|---------|
| `twec_ajax_get_calendar` | `public/class-twec-public.php` | AJAX calendar request |
| `twec_flush_rewrite_rules` | `admin/class-twec-admin.php` | Flush permalink structure |
| `twec_download_csv_template` | `admin/class-twec-admin.php` | Download CSV template |
| `twec_create_test_events` | `admin/class-twec-admin.php` | Create test events |
| `twec_delete_test_events` | `admin/class-twec-admin.php` | Delete test events |
| `twec_save_event_meta` | `admin/class-twec-meta-boxes.php` | Save event metadata |
| `twec_save_venue_meta` | `admin/class-twec-meta-boxes.php` | Save venue metadata |
| `twec_save_organizer_meta` | `admin/class-twec-meta-boxes.php` | Save organizer metadata |
| `twec_save_featured` | `includes/class-twec-pro-features.php` | Save featured event |
| `twec_save_recurring` | `includes/class-twec-recurring.php` | Save recurring event |
| `twec_save_custom_fields` | `includes/class-twec-custom-fields.php` | Save custom fields |
| `twec_import` | `includes/class-twec-importer.php` | Import events |
| `twec_settings_group-options` | `admin/class-twec-admin.php` | Save settings |

**All action names are specific and descriptive. No generic names (like `twec_nonce`) found.**

---

## 4. ✅ AJAX Handlers with check_ajax_referer()

**Status:** ✅ **PASSED**

The AJAX handler correctly uses `check_ajax_referer()` at the very top of the callback.

### Verified Instance:

**File:** `public/class-twec-public.php`  
**Method:** `ajax_get_calendar()`  
**Lines:** 160-165

```php
public function ajax_get_calendar() {
    // Verify AJAX nonce at the very top (die = false to send custom JSON error).
    if ( ! check_ajax_referer( 'twec_ajax_get_calendar', 'nonce', false ) ) {
        wp_send_json_error( array( 'message' => esc_html__( 'Invalid nonce', 'the-event-calendar' ) ) );
        return;
    }
    // ... rest of the method
}
```

✅ **PASSED:**
- `check_ajax_referer()` is called at the very top of the method (line 162).
- Uses specific action name: `'twec_ajax_get_calendar'`.
- Uses correct nonce parameter name: `'nonce'`.
- Uses `die = false` to allow custom JSON error response.
- Properly sends JSON error on failure.

### AJAX Hook Registration:

**File:** `includes/class-twec.php`  
**Lines:** 135-136

```php
$this->loader->add_action( 'wp_ajax_twec_get_calendar', $plugin_public, 'ajax_get_calendar' );
$this->loader->add_action( 'wp_ajax_nopriv_twec_get_calendar', $plugin_public, 'ajax_get_calendar' );
```

✅ **PASSED:**
- Registered for both logged-in (`wp_ajax_`) and public (`wp_ajax_nopriv_`) users.
- Points to the correct callback method.

---

## Conclusion

✅ **All security checks passed.**

The codebase follows WordPress security best practices:
1. ✅ All nonces use `wp_unslash()` and are NOT sanitized.
2. ✅ All nonce checks prevent bypass if the nonce parameter is missing.
3. ✅ All nonce actions use specific, descriptive names.
4. ✅ AJAX handlers use `check_ajax_referer()` at the very top.

**No security issues found. The plugin is ready for WordPress.org submission.**
