# CaptionBona AI

Caption + business name generator for sellers (WhatsApp, Instagram, TikTok, X).
Static site — one `index.html`, no build step, no API key, no backend.

**Honest positioning:** it is template-based. Captions mix hand-written patterns
(per category / tone / platform) with the seller's own words, entirely in the
browser. Nothing typed is sent to a server. Do not market it as a real AI model
or promise sales/revenue.

## Files

| File | Purpose |
|---|---|
| `index.html` | The whole app (HTML + CSS + JS inline) |
| `icon.svg` | Logo / favicon / PWA icon |
| `manifest.webmanifest` | PWA basics (installable, theme colour) |
| `vercel.json` | Static hosting config + cache/security headers |
| `robots.txt`, `sitemap.xml` | SEO basics |
| `README.md` | This file |

## Features

- **Caption generator:** product/service, optional location, optional price,
  category (fashion, food, beauty, phones & gadgets, services, general),
  tone (friendly, bold sales, luxury, funny), platform (WhatsApp, Instagram,
  TikTok, X). Generates **5 caption options with hashtags**, one-tap copy each,
  and a Regenerate button. X captions are shortened and get fewer hashtags.
- **Business name generator tab:** keyword + business type → **10 name ideas**,
  copy button each, with a check-availability disclaimer.
- **Free limit:** 5 generations/day (captions + names combined), counted in
  `localStorage`, resets daily, with a visible counter.
- **Premium:** ₦1,500/month or $5/month, unlimited generations on that device.
  Manual payment via WhatsApp **0802 452 4764**; owner sends an unlock code
  after payment; the code is stored in `localStorage` so it is entered once.
- Mobile responsive, flat bold design (cream / black / yellow / green),
  SEO meta + Open Graph + JSON-LD, PWA manifest.

## Before launch — owner checklist

1. **Change the unlock code.** In `index.html`, find `CONFIG` at the top of the
   `<script>` and change `PREMIUM_UNLOCK_CODE: "(set in index.html config — owner keeps private)"` to your
   own code. Give it to a customer only after they pay.
   - ⚠️ Client-side limitation: anyone who views the page source can see the
     code. It is a soft lock, not strong security. Change it regularly
     (e.g. monthly — existing Premium users keep their unlock because it is
     stored on their device), and do not rely on it for high-value access.
     Real per-user codes need a backend.
2. **WhatsApp number** is already set to `2348024524764` (0802 452 4764) in
   `CONFIG.WHATSAPP_NUMBER` and the footer. Change there if it ever changes.
3. **Paystack (optional, later):** the "Pay with Paystack" button is a disabled
   placeholder. When your Paystack account is approved for this product, put
   your **public** key in `CONFIG.PAYSTACK_PUBLIC_KEY`, set
   `PAYSTACK_ENABLED: true`, and wire the button to Paystack checkout.
   Never put a secret key (`sk_...`) in this file. Note: client-side checkout
   alone cannot securely grant Premium — verify payment server-side
   (webhook / Edge Function) before treating it as proof of payment.
4. **Domain:** canonical URL, Open Graph URL, `sitemap.xml` and `robots.txt`
   currently point at `https://captionbona-ai.vercel.app/`. Update them to the
   real domain after deployment, then submit the sitemap in Google Search Console.

## Deploy (Vercel)

```bash
cd captionbona-ai
vercel --prod
```

Or push this folder to GitHub and import it in Vercel — framework preset
"Other", no build command, output directory = this folder.

## Test locally

```bash
cd captionbona-ai
python3 -m http.server 8000
# open http://localhost:8000
```

Manual checks: generate captions in each tone/platform, copy a caption,
generate names, use up the 5 free generations and confirm the limit notice,
then unlock Premium with your code and confirm the counter switches to
unlimited. To reset during testing, clear site data / `localStorage` keys
`captionbona_usage` and `captionbona_premium`.

## Notes

- Prices typed as plain numbers are formatted as ₦ with thousand separators;
  anything else is shown as typed.
- Generated business names are ideas only — users are told to check social
  media and business-name (CAC) availability before committing.

## Accounts, unlock codes, Agent dashboard (2027-01-01)
- Shared Supabase project `uyzejyzlwptqivtltxkj`, tables `cb_settings`, `cb_profiles`, `cb_codes`.
- Run `supabase/schema.sql` once in Supabase SQL Editor, then add Auth redirect URLs `https://captionbona-ai.vercel.app` and `https://captionbona-ai.vercel.app/**`.
- Agent (`umarogunbona@gmail.com`) logs in → My account → Agent dashboard → choose duration/quantity → Generate code → copy or Send on WhatsApp.
- Buyer signs up/logs in → Premium → enters unique code once → `cb_redeem_code` marks it redeemed and extends account Premium. Codes are not readable by normal users.
- Agent can revoke unused codes, see users/codes, give/remove Premium, edit ₦/$ price and free/day.
