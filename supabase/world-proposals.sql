begin;
create table if not exists public.world_proposals (
 id uuid primary key default gen_random_uuid(),
 author_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 category text not null check (category in ('Nation','City','Technology','Law','Other')),
 title text not null check (char_length(title) between 1 and 100),
 description text not null check (char_length(description) between 1 and 4000),
 latitude double precision check (latitude between -90 and 90),
 longitude double precision check (longitude between -180 and 180),
 created_at timestamptz not null default now(),
 check ((latitude is null) = (longitude is null))
);
alter table public.world_proposals enable row level security;
revoke all on public.world_proposals from anon, authenticated;
grant select on public.world_proposals to anon, authenticated;
grant insert (category,title,description,latitude,longitude) on public.world_proposals to authenticated;
grant update (category,title,description,latitude,longitude) on public.world_proposals to authenticated;
grant delete on public.world_proposals to authenticated;
create policy "Public read proposals" on public.world_proposals for select using (true);
create policy "Own insert" on public.world_proposals for insert to authenticated with check (author_id = (select auth.uid()));
create policy "Own update" on public.world_proposals for update to authenticated using (author_id = (select auth.uid())) with check (author_id = (select auth.uid()));
create policy "Own delete" on public.world_proposals for delete to authenticated using (author_id = (select auth.uid()));
commit;
