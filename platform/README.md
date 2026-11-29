# VilliShop multi-app platform workspace
- Customer mobile app: existing Flutter project at repository root.
- Shop Owner Flutter app: apps/shop_owner.
- Rider Flutter app: apps/rider.
- Customer storefront: apps/web.
- Admin console: apps/admin.
## Backend
Review the existing Supabase schema migration in supabase/migrations/202611060001_initial_villishop_schema.sql and the new auth/policy migration in supabase/migrations/202611290001_platform_security_and_profiles.sql before applying to a dedicated VilliShop Supabase project.
Deploy Edge Functions create-order and transition-order with Supabase CLI. Set SUPABASE_SERVICE_ROLE_KEY as a server-side secret only.
## Environment
Flutter: --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
Web apps: NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY.
## Not production complete yet
The customer Flutter app still contains legacy Firebase auth and mock catalogue/cart/payment adapters. New mobile apps need sign-in and role provisioning. Admin requires an authenticated admin-only gate before deployment. COD only is wired in this initial checkout function. Payment gateway, SMS provider, push notifications, maps, CI, signing, security review and end-to-end tests remain.
