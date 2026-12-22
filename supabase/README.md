# Supabase backend

Everything the app needs is in two SQL files:

| File | What it does |
| --- | --- |
| `migrations/20261222000000_init.sql` | Tables, Row Level Security, the `place_order` / `cancel_order` / `delete_account` functions, notification triggers, realtime, and the `tick()` simulator (pg_cron) |
| `seed.sql` | The demo menu: 8 categories, 7 restaurants, 26 dishes and 2 couriers. Safe to re-run. |

## One-time setup

1. **Create a project** at supabase.com (free tier is fine). Pick the region closest to your users.
2. **Run the SQL.** Open SQL Editor → New query, paste `migrations/20261222000000_init.sql`, then Run. Do the same with `seed.sql`.
   With the Supabase CLI you can run `supabase link` + `supabase db push` instead, then run the seed.
3. **Auth → URL Configuration:**
   * *Redirect URLs:* add `com.wisdomdzontoh.foodapp://reset-password` and `com.wisdomdzontoh.foodapp://login-callback`.
   * *Site URL:* set to `com.wisdomdzontoh.foodapp://login-callback`. It is the fallback for any email without its own link; the default `localhost:3000` only works for web apps.
   The default reset email's link opens the app on Reset Password. This works on the free plan, with no template change.
   The link must be opened on the same phone that asked for it (PKCE).
   *Optional, needs custom SMTP:* to use the 6-digit code screen instead, make the Reset Password template send `{{ .Token }}` and add `"PASSWORD_RESET_WITH_CODE": true` to `env/supabase.json`.
4. **Auth → Providers → Email:**
   * *Confirm email* ON (production): after sign-up the app asks the user to open the link, then log in.
     OFF (quick testing): sign-up logs straight in.
5. **Keys:** Project Settings → API. Copy `env/supabase.example.json` to `env/supabase.json` (git-ignored) and fill in:
   * `SUPABASE_URL`: the Project URL
   * `SUPABASE_ANON_KEY`: the **anon / publishable** key. Never use the `service_role` / secret key in the app.
6. Run the app with `--dart-define-from-file=env/supabase.json`. Cursor's Run (F5) already passes it; see `.vscode/launch.json`.

## How an order flows

1. **Payment** calls `place_order`. It re-prices every line from `foods`, checks the address and card belong to the user, and refuses if the total differs from what the app showed. Then it creates the order, its items and a delivery route.
2. **Triggers** add an "Order received" notification and the courier's first chat message.
3. **`tick()`** runs every 5 s. It moves the order through received → preparing → picked up → arriving → completed, based on the restaurant's delivery time. It also answers chat messages and replies to reviews after a minute.
4. **Realtime** pushes each change to Tracking, My Orders, Chat and Notifications.

Test card `4000 0000 0000 0002` saves fine but is declined when paying.

## Before going live

* **Payments:** charge through a real provider, e.g. a Stripe PaymentIntent in an Edge Function, called from `place_order`. Store only the provider's token in `saved_cards`.
* **Simulator:** remove `tick()` and its cron job once real restaurant and courier apps update orders: `select cron.unschedule('food-delivery-tick');`
* **Email:** set up custom SMTP (Auth → SMTP). The built-in sender is rate-limited and meant only for testing.
* **Maps:** switch from OSM tiles to a paid tile provider (see `CREDITS.md`).
