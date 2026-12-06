# Nonce Action Names Audit

## Issues Found

### ❌ TOO GENERIC: `twec_nonce` (public/class-twec-public.php)
**Location:** Line 56 (creation) and line 152 (verification)
**Current:** `wp_create_nonce( 'twec_nonce' )` and `wp_verify_nonce( ..., 'twec_nonce' )`
**Issue:** Too generic - doesn't specify what action it's protecting
**Fix:** Should be `twec_ajax_get_calendar` to be specific about the AJAX action

### ⚠️ SHARED NONCE: `twec_test_events` (admin/class-twec-admin.php)
**Location:** Lines 100, 111 (creation) and lines 190, 202 (verification)
**Current:** Same nonce used for both creating and deleting test events
**Issue:** While functional, it's better security practice to have separate nonces for different actions
**Recommendation:** Split into:
- `twec_create_test_events` for creation
- `twec_delete_test_events` for deletion

### ✅ ACCEPTABLE: `twec_import` (includes/class-twec-importer.php)
**Location:** Lines 53, 69 (creation) and line 64 (verification)
**Status:** Acceptable - used for multiple import types on the same import page, scoped to import functionality

## ✅ Specific Action Names (Good)

All other nonce action names are specific and descriptive:
- `twec_flush_rewrite_rules` - Specific to permalink flush
- `twec_download_csv_template` - Specific to CSV template download
- `twec_save_event_meta` - Specific to event meta save
- `twec_save_venue_meta` - Specific to venue meta save
- `twec_save_organizer_meta` - Specific to organizer meta save
- `twec_save_recurring` - Specific to recurring settings save
- `twec_save_custom_fields` - Specific to custom fields save
- `twec_save_featured` - Specific to featured status save
