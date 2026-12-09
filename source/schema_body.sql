
-- ---------- tables ----------
create table if not exists public.products(
  id text primary key default ('p' || substr(md5(random()::text), 1, 8)),
  sort integer not null default 0,
  cat text not null default 'phones',
  brand text not null default '',
  kind text not null default 'phone',
  style text not null default 'square',
  color text,
  name text not null check (char_length(name) between 1 and 200),
  price integer not null default 0 check (price >= 0),
  old integer not null default 0 check (old >= 0),
  tag text not null default '',
  stock boolean not null default true,
  colors jsonb,
  storage jsonb,
  specs jsonb,
  image text,
  fits jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.settings(
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.orders(
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  kind text not null default 'order' check (kind in ('order','trade','installment')),
  status text not null default 'new' check (status in ('new','confirmed','delivered','cancelled')),
  customer jsonb not null default '{}'::jsonb,
  items jsonb not null default '[]'::jsonb,
  total integer not null default 0,
  note text not null default '' check (char_length(note) < 500),
  constraint orders_size check (pg_column_size(customer) + pg_column_size(items) < 20000)
);

create table if not exists public.admins(email text primary key);

-- ---------- helpers ----------
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists(select 1 from public.admins a
                where lower(a.email) = lower(coalesce(auth.jwt() ->> 'email', '')));
$$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

create or replace function public.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$ begin new.updated_at = now(); return new; end $$;
drop trigger if exists products_touch on public.products;
create trigger products_touch before update on public.products for each row execute function public.touch_updated_at();
drop trigger if exists settings_touch on public.settings;
create trigger settings_touch before update on public.settings for each row execute function public.touch_updated_at();

-- ---------- security (row level security) ----------
alter table public.products enable row level security;
alter table public.settings enable row level security;
alter table public.orders   enable row level security;
alter table public.admins   enable row level security;   -- no policies: not readable through the API

grant select on public.products, public.settings to anon, authenticated;
grant insert, update, delete on public.products, public.settings to authenticated;
grant insert on public.orders to anon, authenticated;
grant select, update, delete on public.orders to authenticated;

drop policy if exists "read products" on public.products;
create policy "read products" on public.products for select to anon, authenticated using (true);
drop policy if exists "admin insert products" on public.products;
create policy "admin insert products" on public.products for insert to authenticated with check (public.is_admin());
drop policy if exists "admin update products" on public.products;
create policy "admin update products" on public.products for update to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "admin delete products" on public.products;
create policy "admin delete products" on public.products for delete to authenticated using (public.is_admin());

drop policy if exists "read settings" on public.settings;
create policy "read settings" on public.settings for select to anon, authenticated using (true);
drop policy if exists "admin insert settings" on public.settings;
create policy "admin insert settings" on public.settings for insert to authenticated with check (public.is_admin());
drop policy if exists "admin update settings" on public.settings;
create policy "admin update settings" on public.settings for update to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "place orders" on public.orders;
create policy "place orders" on public.orders for insert to anon, authenticated with check (status = 'new');
drop policy if exists "admin read orders" on public.orders;
create policy "admin read orders" on public.orders for select to authenticated using (public.is_admin());
drop policy if exists "admin update orders" on public.orders;
create policy "admin update orders" on public.orders for update to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "admin delete orders" on public.orders;
create policy "admin delete orders" on public.orders for delete to authenticated using (public.is_admin());


-- ---------- visit analytics (no personal data) ----------
create table if not exists public.events(
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  type text not null check (type in ('visit','view','cart','search','wa','checkout','fit')),
  sid text not null check (char_length(sid) <= 40),
  vid text not null check (char_length(vid) <= 40),
  data jsonb not null default '{}'::jsonb check (pg_column_size(data) < 2000)
);
create index if not exists events_created_idx on public.events (created_at desc);
alter table public.events enable row level security;
grant insert on public.events to anon, authenticated;
grant select, delete on public.events to authenticated;
drop policy if exists "log events" on public.events;
create policy "log events" on public.events for insert to anon, authenticated with check (true);
drop policy if exists "admin read events" on public.events;
create policy "admin read events" on public.events for select to authenticated using (public.is_admin());
drop policy if exists "admin delete events" on public.events;
create policy "admin delete events" on public.events for delete to authenticated using (public.is_admin());

-- ---------- product images (storage) ----------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('products', 'products', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

drop policy if exists "admin upload images" on storage.objects;
create policy "admin upload images" on storage.objects for insert to authenticated with check (bucket_id = 'products' and public.is_admin());
drop policy if exists "admin update images" on storage.objects;
create policy "admin update images" on storage.objects for update to authenticated using (bucket_id = 'products' and public.is_admin());
drop policy if exists "admin delete images" on storage.objects;
create policy "admin delete images" on storage.objects for delete to authenticated using (bucket_id = 'products' and public.is_admin());
