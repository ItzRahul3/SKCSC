# Verification checklist

- [ ] `npm install`
- [ ] `npm run typecheck`
- [ ] `npm run build`
- [ ] Verify homepage on desktop, tablet and mobile.
- [ ] Verify reduced-motion and WebGL-disabled behavior; provide a static fallback if needed.
- [ ] Configure Supabase and submit a valid/invalid membership application.
- [ ] Confirm anonymous users cannot select membership applications or unpublished content.
- [ ] Confirm non-admin authenticated users cannot access `/admin`.
- [ ] Confirm admin can sign in and see accurate counts.
- [ ] Verify storage policies, private certificate access and upload limits.
- [ ] Run Cloudflare preview and test all routes before deployment.
