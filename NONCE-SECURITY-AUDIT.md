# Nonce Security Audit - Missing Parameter Bypass Check

## Security Issue Found

### ❌ VULNERABLE: admin/class-twec-admin.php (line 178)

**Current Code:**
```php
if ( isset( $_GET['_wpnonce'] ) && ! wp_verify_nonce( wp_unslash( $_GET['_wpnonce'] ), 'twec_download_csv_template' ) ) {
    wp_die( esc_html__( 'Security check failed. Please try again.', 'the-event-calendar' ) );
}
```

**Problem:** If `$_GET['_wpnonce']` is NOT set, the condition evaluates to `false`, and the nonce check is bypassed. The code continues execution without verifying the nonce.

**Vulnerability:** An attacker can bypass the nonce check by simply not including the `_wpnonce` parameter in the request.

**Fix Required:**
```php
if ( ! isset( $_GET['_wpnonce'] ) || ! wp_verify_nonce( wp_unslash( $_GET['_wpnonce'] ), 'twec_download_csv_template' ) ) {
    wp_die( esc_html__( 'Security check failed. Please try again.', 'the-event-calendar' ) );
}
```

## ✅ Secure Nonce Verifications

All other nonce verifications correctly use the pattern:
```php
if ( ! isset( $_POST['nonce'] ) || ! wp_verify_nonce(...) )
```

This pattern ensures:
1. If nonce is missing → condition is `true` → security check fails
2. If nonce is invalid → condition is `true` → security check fails
3. Only if nonce exists AND is valid → condition is `false` → security check passes

**Secure Files:**
- ✅ includes/class-twec-pro-features.php (line 70)
- ✅ public/class-twec-public.php (line 152)
- ✅ includes/class-twec-importer.php (line 64)
- ✅ admin/class-twec-meta-boxes.php (lines 347, 397, 427)
- ✅ includes/class-twec-recurring.php (line 108)
- ✅ includes/class-twec-custom-fields.php (line 164)
- ✅ admin/class-twec-admin.php (lines 161, 190, 202) - Uses `check_admin_referer()` which handles this correctly
