create extension if not exists pgcrypto;
do $$ begin create type public.app_role as enum ('admin','super_admin'); exception when duplicate_object then null; end $$;
do $$ begin create type public.publish_status as enum ('draft','published','archived'); exception when duplicate_object then null; end $$;
do $$ begin create type public.application_status as enum ('pending','approved','rejected'); exception when duplicate_object then null; end $$;

create table if not exists public.profiles(id uuid primary key references auth.users(id) on delete cascade,full_name text,avatar_url text,created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table if not exists public.user_roles(user_id uuid primary key references auth.users(id) on delete cascade,role public.app_role not null default 'admin',created_at timestamptz not null default now());
create table if not exists public.project_categories(id uuid primary key default gen_random_uuid(),name text not null unique,slug text not null unique);
create table if not exists public.projects(id uuid primary key default gen_random_uuid(),title text not null,slug text not null unique,summary text not null default '',description jsonb not null default '{}'::jsonb,cover_url text,category_id uuid references public.project_categories(id),technologies text[] not null default '{}',team_members text[] not null default '{}',status public.publish_status not null default 'draft',published_at timestamptz,created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table if not exists public.article_categories(id uuid primary key default gen_random_uuid(),name text not null unique,slug text not null unique);
create table if not exists public.articles(id uuid primary key default gen_random_uuid(),title text not null,slug text not null unique,excerpt text not null default '',content jsonb not null default '{}'::jsonb,cover_url text,author_id uuid references auth.users(id),category_id uuid references public.article_categories(id),tags text[] not null default '{}',reading_minutes int not null default 1,seo_title text,seo_description text,featured boolean not null default false,status public.publish_status not null default 'draft',published_at timestamptz,created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table if not exists public.article_tags(id uuid primary key default gen_random_uuid(),name text not null unique,slug text not null unique);
create table if not exists public.events(id uuid primary key default gen_random_uuid(),title text not null,slug text not null unique,description jsonb not null default '{}'::jsonb,cover_url text,venue text,starts_at timestamptz,ends_at timestamptz,registration_enabled boolean not null default false,registration_limit int,status public.publish_status not null default 'draft',created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table if not exists public.event_registrations(id uuid primary key default gen_random_uuid(),event_id uuid not null references public.events(id) on delete cascade,full_name text not null,email text not null,phone text,metadata jsonb not null default '{}'::jsonb,created_at timestamptz not null default now(),unique(event_id,email));
create table if not exists public.gallery_albums(id uuid primary key default gen_random_uuid(),title text not null,slug text not null unique,description text default '',category text not null default 'memories',is_public boolean not null default true,created_at timestamptz not null default now());
create table if not exists public.gallery_photos(id uuid primary key default gen_random_uuid(),album_id uuid references public.gallery_albums(id) on delete set null,storage_path text not null,public_url text,caption text,alt_text text not null default '',is_public boolean not null default true,created_at timestamptz not null default now());
create table if not exists public.team_members(id uuid primary key default gen_random_uuid(),full_name text not null,designation text not null,biography text default '',avatar_url text,social_links jsonb not null default '{}'::jsonb,sort_order int not null default 0,is_public boolean not null default true,created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table if not exists public.membership_applications(id uuid primary key default gen_random_uuid(),full_name text not null,email text not null,phone text not null,class_department text not null,student_id text not null,interests text[] not null default '{}',motivation text not null,profile_photo_path text,status public.application_status not null default 'pending',reviewer_id uuid references auth.users(id),reviewed_at timestamptz,created_at timestamptz not null default now());
create table if not exists public.achievements(id uuid primary key default gen_random_uuid(),title text not null,description text default '',award_date date,issuer text,certificate_url text,cover_url text,status public.publish_status not null default 'draft',created_at timestamptz not null default now());
create table if not exists public.social_links(id uuid primary key default gen_random_uuid(),platform text not null unique,url text not null,sort_order int not null default 0,is_active boolean not null default true);
create table if not exists public.site_settings(key text primary key,value jsonb not null default '{}'::jsonb,updated_at timestamptz not null default now(),updated_by uuid references auth.users(id));
create table if not exists public.activity_logs(id uuid primary key default gen_random_uuid(),actor_id uuid references auth.users(id),action text not null,entity_type text not null,entity_id uuid,metadata jsonb not null default '{}'::jsonb,created_at timestamptz not null default now());

create index if not exists projects_status_published_idx on public.projects(status,published_at desc);
create index if not exists articles_status_published_idx on public.articles(status,published_at desc);
create index if not exists events_status_starts_idx on public.events(status,starts_at);
create index if not exists applications_status_created_idx on public.membership_applications(status,created_at desc);

create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.user_roles where user_id=auth.uid() and role in ('admin','super_admin')) $$;
revoke all on function public.is_admin() from public;grant execute on function public.is_admin() to authenticated;

do $$ declare t text; begin
 foreach t in array array['profiles','user_roles','project_categories','projects','article_categories','articles','article_tags','events','event_registrations','gallery_albums','gallery_photos','team_members','membership_applications','achievements','social_links','site_settings','activity_logs'] loop
  execute format('alter table public.%I enable row level security',t);
 end loop;
end $$;

create policy "profile own or admin read" on public.profiles for select to authenticated using(id=auth.uid() or public.is_admin());
create policy "profile own update" on public.profiles for update to authenticated using(id=auth.uid() or public.is_admin()) with check(id=auth.uid() or public.is_admin());
create policy "roles admin read" on public.user_roles for select to authenticated using(public.is_admin());
create policy "roles superadmin manage" on public.user_roles for all to authenticated using(exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role='super_admin')) with check(exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role='super_admin'));

do $$ declare t text; begin
 foreach t in array array['projects','articles','events','achievements'] loop
  execute format('create policy "public published read %1$s" on public.%1$I for select to anon,authenticated using(status=''published'' or public.is_admin())',t);
  execute format('create policy "admin manage %1$s" on public.%1$I for all to authenticated using(public.is_admin()) with check(public.is_admin())',t);
 end loop;
end $$;
create policy "public project categories" on public.project_categories for select to anon,authenticated using(true);
create policy "admin project categories" on public.project_categories for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "public article categories" on public.article_categories for select to anon,authenticated using(true);
create policy "admin article categories" on public.article_categories for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "public article tags" on public.article_tags for select to anon,authenticated using(true);
create policy "admin article tags" on public.article_tags for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "public albums" on public.gallery_albums for select to anon,authenticated using(is_public or public.is_admin());
create policy "admin albums" on public.gallery_albums for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "public photos" on public.gallery_photos for select to anon,authenticated using(is_public or public.is_admin());
create policy "admin photos" on public.gallery_photos for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "public team" on public.team_members for select to anon,authenticated using(is_public or public.is_admin());
create policy "admin team" on public.team_members for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "public membership submit" on public.membership_applications for insert to anon,authenticated with check(status='pending' and reviewer_id is null and reviewed_at is null);
create policy "admin membership read" on public.membership_applications for select to authenticated using(public.is_admin());
create policy "admin membership update" on public.membership_applications for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "admin social links" on public.social_links for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "public active social links" on public.social_links for select to anon,authenticated using(is_active);
create policy "admin settings" on public.site_settings for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "admin activity logs" on public.activity_logs for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "public event registrations insert" on public.event_registrations for insert to anon,authenticated with check(true);
create policy "admin event registrations" on public.event_registrations for select to authenticated using(public.is_admin());
