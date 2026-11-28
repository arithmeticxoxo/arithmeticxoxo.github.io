-- LOSTNFOUND database setup (run in Supabase SQL Editor)
create table if not exists public.items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 70),
  type text not null check (type in ('lost','found')),
  category text not null,
  description text not null check (char_length(description) between 1 and 500),
  location text not null,
  item_date date not null,
  contact text not null,
  image_url text,
  poster_name text,
  status text not null default 'active' check (status in ('active','returned')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists items_created_at_idx on public.items (created_at desc);
create index if not exists items_type_status_idx on public.items (type, status);

alter table public.items enable row level security;
-- Anyone (including signed-out visitors) can read listings, which makes the board public.
drop policy if exists "Anyone can view listings" on public.items;
create policy "Anyone can view listings" on public.items for select using (true);
-- Only the authenticated owner can create, update, or delete their own listing.
drop policy if exists "Members can create their own listings" on public.items;
create policy "Members can create their own listings" on public.items for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Members can update their own listings" on public.items;
create policy "Members can update their own listings" on public.items for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "Members can delete their own listings" on public.items;
create policy "Members can delete their own listings" on public.items for delete to authenticated using (auth.uid() = user_id);

-- Enable realtime updates for inserts, updates and deletes.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'items'
  ) then
    alter publication supabase_realtime add table public.items;
  end if;
end $$;
