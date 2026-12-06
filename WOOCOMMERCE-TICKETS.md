# WooCommerce event tickets (PlanIt)

This guide covers **attendee ticket sales** via WooCommerce. It is separate from **PlanIt’s direct Stripe/PayPal** options in **Events → Settings**, which are for **featured listing / promotion** fees, not ticket checkout.

## Requirements

- WordPress with **PlanIt Event Manager** (and **PlanIt Premium** if you use Premium-only views).
- **WooCommerce** installed and activated.
- A payment gateway configured in **WooCommerce → Settings → Payments**.

## One-time setup

1. **WooCommerce → Products** — Create a **Simple** or **Variable** product for each ticket type (price, tax class, **Inventory** / stock quantity if you cap seats).
2. **Events → Settings** — Under **WooCommerce: event tickets (optional)**:
   - Enable **“Enable WooCommerce product field and ticket shortcode on events”**.
3. For each **Event** edit screen — In the **WooCommerce ticket product** box, enter the **product ID** or **variation ID** that should receive add-to-cart for that event.

## Showing the “Get tickets” button

- **Single event content or template** — Add the shortcode:
  - `[twec_wc_add_to_cart]`  
  - Optional: `[twec_wc_add_to_cart label="Book now"]` or `[twec_wc_add_to_cart event_id="123"]` when not on the single event page.

- **Event list** (`[twec_list]`):
  - Global default: **Events → Settings** — **Show ticket links on event list** (when WooCommerce tickets are enabled).
  - Per shortcode: `[twec_list tickets="yes"]` or `[twec_list tickets="no"]` overrides the default.

- **Calendar** (`[twec_calendar]`):
  - Global default: **Events → Settings** — **Show ticket links on calendar**.
  - Per shortcode: `[twec_calendar tickets="yes"]` or `[twec_calendar tickets="no"]` overrides.

If the linked product is **out of stock**, PlanIt shows a **Sold out** label instead of a dead button (inventory is managed in WooCommerce).

## Reporting sales on the event

PlanIt increments **reported quantity** when WooCommerce orders are counted (see below). Event edit screen shows **Reported sales** and **Last order** for linked products.

- **Fulfillment elsewhere:** Use **WooCommerce → Orders** as the source of truth for refunds, customer emails, and taxes.

### When does PlanIt count a sale?

Counts run **once per order** using WooCommerce hooks:

- **`woocommerce_payment_complete`** (typical paid card/wallet flows), and/or  
- **`woocommerce_order_status_completed`**

Duplicates are prevented with order meta **`_twec_wc_ticket_sales_recorded`**.

**Cash on delivery / workflows that skip “payment complete”:** ensure the order eventually reaches **`completed`** so PlanIt records it, **or** rely on WooCommerce order reports for totals.

### PlanIt submenu: Woo ticket orders

With WooCommerce tickets enabled: **Events → Woo ticket orders** — pick an event that has a linked product to list matching orders (export CSV).

## Troubleshooting

- **No button:** Confirm settings toggle, WooCommerce active, valid product/variation ID, and stock available.
- **Calendar AJAX lost ticket links:** Ensure you use a current PlanIt build; ticket display is synchronized via `data-twec-ticket-cta` and the AJAX request.
- **Shortcode shows nothing:** Typography — use straight ASCII quotes in shortcode attributes (`tickets="yes"`).
