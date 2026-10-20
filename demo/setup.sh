#!/usr/bin/env bash
# Builds the demo workspace the VHS tape records in: a git repo of
# notification templates, a fake Admin (see replay.mjs) that has drifted from
# it, and a `shopify-email-syncer` on PATH that replays against that Admin.
set -euo pipefail

DEMO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WS="$DEMO/.workspace"
rm -rf "$WS"
mkdir -p "$WS/northwind-emails/emails" "$WS/admin" "$WS/bin"
cd "$WS/northwind-emails"

ln -s "$DEMO/replay.mjs" "$WS/bin/shopify-email-syncer"
chmod +x "$DEMO/replay.mjs"

# template <file> <subject> <title> <heading> <paragraph> <cta-label> <cta-url>
template() {
  cat > "emails/$1" <<EOF
{% comment %}
  $3 — maintained in git, synced with shopify-email-syncer.
  Subject: $2
{% endcomment %}
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>$3</title>
</head>
<body style="margin:0; background:#f6f5f2;">
  <table width="100%" role="presentation" cellpadding="0" cellspacing="0">
    <tr>
      <td align="center" style="padding:48px 24px; font-family:Helvetica, Arial, sans-serif;">
        <img src="{{ shop.email_logo_url }}" alt="{{ shop.name }}" width="120">
        <h1 style="font-size:22px; margin:32px 0 12px;">$4</h1>
        <p style="font-size:15px; line-height:1.5; margin:0 0 28px;">
          $5
        </p>
        <a href="$7" style="display:inline-block; padding:14px 28px; background:#151515; color:#ffffff; text-decoration:none;">
          $6
        </a>
      </td>
    </tr>
  </table>
</body>
</html>
EOF
}

template order-confirmation.liquid 'Order {% raw %}{{ name }}{% endraw %} confirmed' 'Order confirmation' \
  'Thanks for your order, {{ customer.first_name }}!' \
  'We received order {{ name }} and we are getting it ready to ship.' 'View your order' '{{ order_status_url }}'
template shipping-confirmation.liquid 'Order {% raw %}{{ name }}{% endraw %} shipped' 'Shipping confirmation' \
  'Your order is on its way' \
  '{{ fulfillment.item_count }} items from order {{ name }} have shipped with {{ fulfillment.tracking_company }}.' 'Track your package' '{{ fulfillment.tracking_url }}'
template shipping-update.liquid 'Order {% raw %}{{ name }}{% endraw %}: shipping update' 'Shipping update' \
  'Your tracking details changed' \
  'The shipment for order {{ name }} has a new tracking number.' 'Track your package' '{{ fulfillment.tracking_url }}'
template refund-notification.liquid 'Refund for order {% raw %}{{ name }}{% endraw %}' 'Refund notification' \
  'Your refund is on its way' \
  'We refunded {{ refund.amount | money }} to your original payment method.' 'View your order' '{{ order_status_url }}'
template customer-account-welcome.liquid 'Welcome to {% raw %}{{ shop.name }}{% endraw %}' 'Customer account welcome' \
  'Welcome, {{ customer.first_name }}' \
  'Your account is ready: track orders and check out faster next time.' 'Visit the store' '{{ shop.url }}'
template customer-account-reset.liquid 'Reset your {% raw %}{{ shop.name }}{% endraw %} password' 'Customer account password reset' \
  'Reset your password' \
  'Follow the link below to choose a new password. It expires in 24 hours.' 'Reset password' '{{ customer.reset_password_url }}'

git init -q -b main
git -c user.name=Northwind -c user.email=dev@northwind.example add .
git -c user.name=Northwind -c user.email=dev@northwind.example commit -qm "Notification templates"

# The fake Admin starts at what is committed...
for f in emails/*.liquid; do
  handle="$(basename "$f" .liquid | tr - _)"
  cp "$f" "$WS/admin/$handle.liquid"
  node -e '
    const raw = require("fs").readFileSync(process.argv[1], "utf8");
    const m = (raw.split("{% endcomment %}")[0] || "").match(/^\s*Subject:\s*(.+)\s*$/m);
    process.stdout.write(m[1].replace(/\{%-?\s*(end)?raw\s*-?%\}/g, "").trim());
  ' "$f" > "$WS/admin/$handle.subject"
done
# ...then someone retypes a subject by hand in Admin.
printf 'Shipped!!' > "$WS/admin/shipping_confirmation.subject"

# Meanwhile, a local change waiting to be pushed.
perl -0pi -e 's|(          We received order \{\{ name \}\} and we are getting it ready to ship.\n        </p>\n)|$1        <p style="font-size:13px; color:#6b6b6b; margin:0 0 28px;">\n          Free returns within 30 days. Just reply to this email.\n        </p>\n|' emails/order-confirmation.liquid
