# Security Refactoring Template for WordPress.org Compliance

This template shows how to refactor any function that processes `$_POST` data to pass WordPress.org security review.

## Requirements Checklist

1. ✅ Add unique nonce check using `check_admin_referer()`
2. ✅ Add permission check using `current_user_can('manage_options')`
3. ✅ Ensure all `$_POST` variables are unslashed and sanitized before use
4. ✅ Ensure nonce field is added to the corresponding HTML form

---

## Template: Secure Function Pattern

### PHP Function (Backend Handler)

```php
/**
 * Handle form submission.
 * 
 * This function processes form data with proper security checks.
 */
public function handle_form_submission() {
	// 1. Check user capability FIRST (authorization)
	if ( ! current_user_can( 'manage_options' ) ) {
		wp_die( esc_html__( 'You do not have permission to perform this action.', 'the-event-calendar' ) );
	}

	// 2. Verify nonce (CSRF protection)
	if ( ! check_admin_referer( 'unique_action_name', 'nonce_field_name' ) ) {
		wp_die( esc_html__( 'Security check failed. Please try again.', 'the-event-calendar' ) );
	}

	// 3. Check if form was submitted
	if ( ! isset( $_POST['submit_button_name'] ) ) {
		return;
	}

	// 4. Unslash and sanitize all $_POST variables BEFORE use
	$field1 = isset( $_POST['field1'] ) ? sanitize_text_field( wp_unslash( $_POST['field1'] ) ) : '';
	$field2 = isset( $_POST['field2'] ) ? absint( wp_unslash( $_POST['field2'] ) ) : 0;
	$field3 = isset( $_POST['field3'] ) ? sanitize_email( wp_unslash( $_POST['field3'] ) ) : '';
	$field4 = isset( $_POST['field4'] ) ? sanitize_textarea_field( wp_unslash( $_POST['field4'] ) ) : '';

	// 5. Validate sanitized data
	if ( empty( $field1 ) ) {
		add_settings_error( 'twec_settings', 'twec_error', esc_html__( 'Field1 is required.', 'the-event-calendar' ), 'error' );
		return;
	}

	// 6. Perform database operations or settings changes
	update_option( 'twec_setting_name', $field1 );

	// 7. Success message
	add_settings_error( 'twec_settings', 'twec_success', esc_html__( 'Settings saved successfully.', 'the-event-calendar' ), 'updated' );
}
```

---

## Template: HTML Form (Frontend)

### Form with Nonce Field

```php
<?php
/**
 * Display settings form.
 */
public function display_settings_form() {
	// Get current settings
	$settings = get_option( 'twec_setting_name', '' );
	?>
	<div class="wrap">
		<h1><?php esc_html_e( 'Settings', 'the-event-calendar' ); ?></h1>

		<?php
		// Display any settings errors
		settings_errors( 'twec_settings' );
		?>

		<form method="post" action="">
			<?php
			// CRITICAL: Add nonce field - must match the action name in check_admin_referer()
			wp_nonce_field( 'unique_action_name', 'nonce_field_name' );
			?>

			<table class="form-table">
				<tr>
					<th scope="row">
						<label for="field1"><?php esc_html_e( 'Field 1', 'the-event-calendar' ); ?></label>
					</th>
					<td>
						<input 
							type="text" 
							id="field1" 
							name="field1" 
							value="<?php echo esc_attr( $settings ); ?>" 
							class="regular-text" 
						/>
					</td>
				</tr>
				<tr>
					<th scope="row">
						<label for="field2"><?php esc_html_e( 'Field 2', 'the-event-calendar' ); ?></label>
					</th>
					<td>
						<input 
							type="number" 
							id="field2" 
							name="field2" 
							value="<?php echo esc_attr( get_option( 'twec_field2', 0 ) ); ?>" 
							class="small-text" 
						/>
					</td>
				</tr>
			</table>

			<?php submit_button( esc_html__( 'Save Settings', 'the-event-calendar' ), 'primary', 'submit_button_name' ); ?>
		</form>
	</div>
	<?php
}
```

---

## Key Security Points

### 1. Nonce Field in Form
```php
wp_nonce_field( 'unique_action_name', 'nonce_field_name' );
```
- **Action name:** Must be unique (e.g., `'twec_save_settings'`)
- **Field name:** Name of the nonce field in the form (e.g., `'nonce_field_name'`)

### 2. Nonce Verification in Handler
```php
check_admin_referer( 'unique_action_name', 'nonce_field_name' );
```
- **Action name:** Must match the action name in `wp_nonce_field()`
- **Field name:** Must match the field name in `wp_nonce_field()`

### 3. Capability Check
```php
if ( ! current_user_can( 'manage_options' ) ) {
	wp_die( esc_html__( 'You do not have permission...', 'text-domain' ) );
}
```
- Always check capability **BEFORE** processing any data
- Use `wp_die()` to terminate execution if check fails

### 4. Input Sanitization Pattern
```php
$value = isset( $_POST['field_name'] ) ? sanitize_text_field( wp_unslash( $_POST['field_name'] ) ) : '';
```
- **Always use `wp_unslash()`** before sanitization
- **Choose appropriate sanitization function:**
  - `sanitize_text_field()` - Single-line text
  - `sanitize_textarea_field()` - Multi-line text
  - `sanitize_email()` - Email addresses
  - `absint()` - Positive integers
  - `intval()` - Integers (can be negative)
  - `sanitize_key()` - Database keys/IDs
  - `esc_url_raw()` - URLs for storage

### 5. Order of Security Checks
1. **Capability check** (authorization)
2. **Nonce verification** (CSRF protection)
3. **Form submission check** (optional, for specific buttons)
4. **Input sanitization** (data cleaning)
5. **Data validation** (business logic)
6. **Database operations** (data persistence)

---

## Example: Complete Refactored Function

### Before (Insecure)
```php
public function save_settings() {
	if ( isset( $_POST['save'] ) ) {
		$setting = $_POST['setting'];
		update_option( 'my_setting', $setting );
	}
}
```

### After (Secure)
```php
/**
 * Save plugin settings.
 */
public function save_settings() {
	// 1. Check user capability
	if ( ! current_user_can( 'manage_options' ) ) {
		wp_die( esc_html__( 'You do not have permission to perform this action.', 'the-event-calendar' ) );
	}

	// 2. Verify nonce
	if ( ! check_admin_referer( 'twec_save_settings', 'twec_settings_nonce' ) ) {
		wp_die( esc_html__( 'Security check failed. Please try again.', 'the-event-calendar' ) );
	}

	// 3. Check if form was submitted
	if ( ! isset( $_POST['save'] ) ) {
		return;
	}

	// 4. Unslash and sanitize input
	$setting = isset( $_POST['setting'] ) ? sanitize_text_field( wp_unslash( $_POST['setting'] ) ) : '';

	// 5. Validate (optional)
	if ( empty( $setting ) ) {
		add_settings_error( 'twec_settings', 'twec_error', esc_html__( 'Setting cannot be empty.', 'the-event-calendar' ), 'error' );
		return;
	}

	// 6. Save to database
	update_option( 'my_setting', $setting );

	// 7. Success message
	add_settings_error( 'twec_settings', 'twec_success', esc_html__( 'Settings saved successfully.', 'the-event-calendar' ), 'updated' );
}
```

### Corresponding Form
```php
<form method="post" action="">
	<?php wp_nonce_field( 'twec_save_settings', 'twec_settings_nonce' ); ?>
	
	<input type="text" name="setting" value="<?php echo esc_attr( get_option( 'my_setting', '' ) ); ?>" />
	
	<?php submit_button( esc_html__( 'Save', 'the-event-calendar' ), 'primary', 'save' ); ?>
</form>
```

---

## Common Mistakes to Avoid

### ❌ Wrong: Missing capability check
```php
if ( ! check_admin_referer( 'action' ) ) {
	return;
}
// Missing current_user_can() check
```

### ✅ Correct: Both checks present
```php
if ( ! current_user_can( 'manage_options' ) ) {
	wp_die( 'Unauthorized' );
}
if ( ! check_admin_referer( 'action' ) ) {
	wp_die( 'Security check failed' );
}
```

### ❌ Wrong: Not unslashing before sanitization
```php
$value = sanitize_text_field( $_POST['field'] );
```

### ✅ Correct: Unslash then sanitize
```php
$value = sanitize_text_field( wp_unslash( $_POST['field'] ) );
```

### ❌ Wrong: Nonce field missing in form
```php
<form method="post">
	<!-- Missing wp_nonce_field() -->
	<input type="text" name="field" />
</form>
```

### ✅ Correct: Nonce field present
```php
<form method="post">
	<?php wp_nonce_field( 'action_name', 'nonce_field' ); ?>
	<input type="text" name="field" />
</form>
```

---

## Testing Checklist

After refactoring, verify:

- [ ] Function has `current_user_can('manage_options')` check
- [ ] Function has `check_admin_referer()` with unique action name
- [ ] All `$_POST` variables use `wp_unslash()` before sanitization
- [ ] All `$_POST` variables use appropriate sanitization functions
- [ ] HTML form includes `wp_nonce_field()` with matching action name
- [ ] Nonce action name in form matches handler
- [ ] Nonce field name in form matches handler
- [ ] Function properly handles missing/invalid nonce
- [ ] Function properly handles unauthorized users
- [ ] All output is properly escaped

---

## Summary

**Security Pattern:**
1. Capability check → `current_user_can('manage_options')`
2. Nonce verification → `check_admin_referer('action', 'field')`
3. Input sanitization → `sanitize_*( wp_unslash( $_POST['field'] ) )`
4. Form nonce field → `wp_nonce_field('action', 'field')`

**All four requirements must be met for WordPress.org approval.**
