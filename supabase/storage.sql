insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values
('sksc-media','sksc-media',true,10485760,array['image/jpeg','image/png','image/webp']),
('project-images','project-images',true,10485760,array['image/jpeg','image/png','image/webp']),
('article-images','article-images',true,10485760,array['image/jpeg','image/png','image/webp']),
('member-avatars','member-avatars',true,5242880,array['image/jpeg','image/png','image/webp']),
('event-gallery','event-gallery',true,10485760,array['image/jpeg','image/png','image/webp']),
('certificates','certificates',false,10485760,array['image/jpeg','image/png','image/webp','application/pdf'])
on conflict(id) do nothing;

create policy "public read public media" on storage.objects for select to anon,authenticated
using(bucket_id in ('sksc-media','project-images','article-images','member-avatars','event-gallery'));
create policy "admins upload media" on storage.objects for insert to authenticated
with check(public.is_admin() and bucket_id in ('sksc-media','project-images','article-images','member-avatars','event-gallery','certificates'));
create policy "admins update media" on storage.objects for update to authenticated
using(public.is_admin()) with check(public.is_admin());
create policy "admins delete media" on storage.objects for delete to authenticated using(public.is_admin());
