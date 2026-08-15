-- Малчы Pro v4: бир жолу иштетиңиз (кайталап иштетсе да зыяны жок)
alter table public.profiles add column if not exists rates jsonb not null default '{"sheep":100,"lamb":100,"goat":100,"kid":100,"cow":600,"calf":600,"horse":0,"foal":0}'::jsonb;

revoke execute on function public.handle_new_user() from public, anon, authenticated;
do $$ begin if exists(select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.proname='rls_auto_enable') then execute 'revoke execute on function public.rls_auto_enable() from public, anon, authenticated'; end if; end $$;

drop policy if exists "profiles own read" on public.profiles;
drop policy if exists "profiles own update" on public.profiles;
create policy "profiles own read" on public.profiles for select to authenticated using ((select auth.uid())=id);
create policy "profiles own update" on public.profiles for update to authenticated using ((select auth.uid())=id) with check ((select auth.uid())=id);

-- Сүрөт жана видео сактагыч
insert into storage.buckets (id, name, public) values ('media','media', true) on conflict (id) do nothing;

drop policy if exists "media public read" on storage.objects;
create policy "media public read" on storage.objects for select using (bucket_id='media');

drop policy if exists "media upload own" on storage.objects;
create policy "media upload own" on storage.objects for insert to authenticated with check (bucket_id='media' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "media delete own" on storage.objects;
create policy "media delete own" on storage.objects for delete to authenticated using (bucket_id='media' and (storage.foldername(name))[1] = (select auth.uid())::text);
