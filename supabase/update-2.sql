-- Hathout Store — update 2 (phone-model filter + visit analytics). Run ONCE in SQL Editor.
alter table public.products add column if not exists fits jsonb;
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


-- compatible phones for existing protection products + new demo cases (only added if missing)
update public.products set fits = $j$["iPhone 17 Pro Max"]$j$::jsonb where id = $t$s1$t$ and fits is null;
insert into public.products (id,sort,cat,brand,kind,style,color,name,price,old,tag,stock,colors,storage,specs,image,fits) values
($t$s3$t$,16,$t$protect$t$,$t$Hathout Select$t$,$t$case$t$,$t$square$t$,$t$#CFE0F2$t$,$t$جراب شفاف MagSafe لـ iPhone 17$t$,450,0,$t$$t$,true,null,null,null,null,$j$["iPhone 17"]$j$::jsonb),
($t$s4$t$,17,$t$protect$t$,$t$Hathout Select$t$,$t$case$t$,$t$square$t$,null,$t$جراب ضد الصدمات لـ Galaxy S25 Ultra$t$,550,650,$t$$t$,true,$j$[["Black","#2B2D31"],["Blue","#2F3D5C"]]$j$::jsonb,null,null,null,$j$["Galaxy S25 Ultra"]$j$::jsonb),
($t$s5$t$,18,$t$protect$t$,$t$Hathout Select$t$,$t$glass$t$,$t$square$t$,$t$#5B6B86$t$,$t$اسكرينة خصوصية لـ iPhone 17 Pro Max$t$,250,0,$t$$t$,true,null,null,null,null,$j$["iPhone 17 Pro Max"]$j$::jsonb),
($t$s6$t$,19,$t$protect$t$,$t$Hathout Select$t$,$t$case$t$,$t$square$t$,null,$t$جراب جلد لـ Redmi Note 14 Pro$t$,300,0,$t$$t$,true,$j$[["Brown","#7A4E32"],["Black","#232326"]]$j$::jsonb,null,null,null,$j$["Redmi Note 14 Pro"]$j$::jsonb),
($t$s7$t$,20,$t$protect$t$,$t$Hathout Select$t$,$t$glass$t$,$t$square$t$,$t$#22E6FF$t$,$t$اسكرينة 9H لـ Galaxy S25 Ultra$t$,200,0,$t$$t$,true,null,null,null,null,$j$["Galaxy S25 Ultra"]$j$::jsonb)
on conflict (id) do nothing;
