begin;
create table public.offbeat_gallery_photos (
 id uuid primary key default gen_random_uuid(),
 photo_path text not null unique check (photo_path ~ '^[a-f0-9-]+\.(jpg|png|webp)$'),
 title text not null check (char_length(title) between 1 and 150),
 category text not null check (category in ('drinkware','glass','crystal','metal','wood','cutting','leather','awards','apparel','sublimation','decals','gifts')),
 description text not null default '' check (char_length(description)<=1000),
 published boolean not null default false,
 featured boolean not null default false,
 created_at timestamptz not null default now(),
 check (not featured or published)
);
alter table public.offbeat_gallery_photos enable row level security;
grant select on public.offbeat_gallery_photos to anon,authenticated;
grant insert,update on public.offbeat_gallery_photos to authenticated;
create policy gallery_published_read on public.offbeat_gallery_photos for select to anon,authenticated using (published);
create policy gallery_admin_read on public.offbeat_gallery_photos for select to authenticated using (exists(select 1 from public.offbeat_admin_users where user_id=(select auth.uid())));
create policy gallery_admin_insert on public.offbeat_gallery_photos for insert to authenticated with check (exists(select 1 from public.offbeat_admin_users where user_id=(select auth.uid())));
create policy gallery_admin_update on public.offbeat_gallery_photos for update to authenticated using (exists(select 1 from public.offbeat_admin_users where user_id=(select auth.uid()))) with check (exists(select 1 from public.offbeat_admin_users where user_id=(select auth.uid())));
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('offbeat-gallery','offbeat-gallery',false,10485760,array['image/jpeg','image/png','image/webp']);
create policy gallery_storage_read_published on storage.objects for select to anon,authenticated using (bucket_id='offbeat-gallery' and exists(select 1 from public.offbeat_gallery_photos g where g.photo_path=objects.name and g.published));
create policy gallery_storage_admin_read on storage.objects for select to authenticated using (bucket_id='offbeat-gallery' and exists(select 1 from public.offbeat_admin_users where user_id=(select auth.uid())));
create policy gallery_storage_admin_insert on storage.objects for insert to authenticated with check (bucket_id='offbeat-gallery' and exists(select 1 from public.offbeat_admin_users where user_id=(select auth.uid())));
create policy gallery_storage_admin_delete on storage.objects for delete to authenticated using (bucket_id='offbeat-gallery' and exists(select 1 from public.offbeat_admin_users where user_id=(select auth.uid())));
commit;