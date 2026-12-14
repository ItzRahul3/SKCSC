# SKCSC Official Website

Next.js App Router + TypeScript + Tailwind CSS + React Three Fiber + Supabase + Cloudflare Workers/OpenNext.

## Included in this delivery
- Responsive cinematic homepage with 3D planet/space scene and reduced rendering density on smaller devices.
- Supplied SKCSC logo placed unchanged in navigation, homepage, footer and favicon metadata.
- Public route shells for About, Projects, Articles, Events, Library, Team, Achievements and Contact.
- Membership application form with Zod server validation and Supabase insert endpoint.
- Supabase Auth login, role-checked admin route and live dashboard record counts.
- Initial normalized PostgreSQL schema, RLS policies and Storage bucket/policy SQL.
- Cloudflare OpenNext configuration, sitemap, robots and environment template.

## Important status
This is a working foundation, not a completed production CMS. The public content pages currently show explicit placeholders; CRUD interfaces for projects/articles/events/gallery/team/achievements, event registration workflow, contact submission, full Bengali translation coverage, audit logging triggers, abuse throttling/CAPTCHA and end-to-end tests still need implementation and verification. No production deployment has been performed. Do not advertise the website as production-ready until those items are completed and security-tested.

## Requirements
- Node.js 20.9+ (Node 22 LTS recommended)
- Supabase project
- Cloudflare account

## Local setup
1. Extract this ZIP and run `npm install`.
2. Copy `.env.example` to `.env.local`.
3. Set `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY` and `NEXT_PUBLIC_SITE_URL`.
4. In Supabase SQL Editor, run `supabase/migrations/0001_initial_schema.sql`, then `supabase/storage.sql`.
5. Create the first Auth user in Supabase. Assign its role using the SQL editor from a trusted owner account:
   `insert into public.user_roles(user_id, role) values ('AUTH_USER_UUID','super_admin');`
6. Run `npm run dev`.

Never put the Supabase service-role key in browser code. The current app does not require it.

## Cloudflare deployment
1. Configure the same public Supabase URL/key as Worker secrets/vars.
2. Run `npx wrangler login`.
3. Run `npm run cf:build`.
4. Preview with `npm run cf:preview`.
5. Deploy with `npm run cf:deploy`.
6. Attach the custom domain in Cloudflare after confirming the Worker deployment and environment variables.

## Supabase Storage
Run `supabase/storage.sql` after the schema migration. The public media buckets are publicly readable; certificates bucket is private and only admins can upload/update/delete. Review and adapt certificate download authorization before exposing any private document URLs.

## Brand assets
`public/sksc-logo.webp` is the exact logo image supplied by the club representative. The source artwork is not recreated or distorted.
