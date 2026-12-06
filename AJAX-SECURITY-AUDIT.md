# AJAX Security Audit - check_ajax_referer() Usage

## ✅ FIXED: public/class-twec-public.php

**AJAX Hook:** `wp_ajax_twec_get_calendar` and `wp_ajax_nopriv_twec_get_calendar`
**Callback:** `ajax_get_calendar()` (line 150)

**Fixed Implementation:**
```php
public function ajax_get_calendar() {
    // Verify AJAX nonce at the very top (die = false to send custom JSON error).
    if ( ! check_ajax_referer( 'twec_ajax_get_calendar', 'nonce', false ) ) {
        wp_send_json_error( array( 'message' => esc_html__( 'Invalid nonce', 'the-event-calendar' ) ) );
        return;
    }
    
    // Check capability for logged-in users.
    if ( is_user_logged_in() && ! current_user_can( 'read' ) ) {
        wp_send_json_error( array( 'message' => esc_html__( 'You do not have permission to view events.', 'the-event-calendar' ) ) );
        return;
    }
    // ... rest of code
}
```

**Why check_ajax_referer() is better:**
1. Automatically handles the nonce field name (`_ajax_nonce` or custom)
2. More concise and follows WordPress conventions
3. Better security - handles edge cases automatically
4. Uses `die = false` parameter to allow custom JSON error response instead of default `-1`

## Summary

**Total AJAX Hooks Found:** 1
- ✅ `wp_ajax_twec_get_calendar` / `wp_ajax_nopriv_twec_get_calendar` → `ajax_get_calendar()` - **FIXED**

**Status:** All AJAX hooks now use `check_ajax_referer()` at the very top of their callbacks.
