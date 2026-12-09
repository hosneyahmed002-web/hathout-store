-- Hathout Store — database setup. Run ONCE in Supabase > SQL Editor.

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

-- ---------- starting data (only added if missing) ----------
insert into public.products (id,sort,cat,brand,kind,style,color,name,price,old,tag,stock,colors,storage,specs,image,fits) values
($t$p1$t$,1,$t$phones$t$,$t$Apple$t$,$t$phone$t$,$t$pro17$t$,null,$t$iPhone 17 Pro Max$t$,82000,86500,$t$الأكثر طلبًا$t$,true,$j$[["Cosmic Orange","#D9773A"],["Deep Blue","#2F3D5C"],["Silver","#DCDDDF"]]$j$::jsonb,$j$[["256GB",0],["512GB",12000],["1TB",24000]]$j$::jsonb,$j${"screen":"6.9 بوصة ProMotion 120Hz","chip":"Apple A19 Pro","cam":"3 كاميرات 48MP","ram":"12GB","bat":"حتى 37 ساعة فيديو","sto":"من 256GB"}$j$::jsonb,null,null),
($t$p2$t$,2,$t$phones$t$,$t$Samsung$t$,$t$phone$t$,$t$ultra$t$,null,$t$Galaxy S25 Ultra$t$,64000,69000,$t$$t$,true,$j$[["Titanium Silverblue","#9AA7B8"],["Titanium Black","#2B2D31"],["Titanium Gray","#8D8A86"],["Titanium Whitesilver","#E3E3E0"]]$j$::jsonb,$j$[["256GB",0],["512GB",6000]]$j$::jsonb,$j${"screen":"6.9 بوصة AMOLED 120Hz","chip":"Snapdragon 8 Elite","cam":"200MP رئيسية","ram":"12GB","bat":"5000 mAh","sto":"من 256GB"}$j$::jsonb,null,null),
($t$p3$t$,3,$t$phones$t$,$t$Apple$t$,$t$phone$t$,$t$duo$t$,null,$t$iPhone 17$t$,52000,0,$t$جديد$t$,true,$j$[["Lavender","#CFC6E8"],["Sage","#BCC9B2"],["Mist Blue","#B9CCE0"],["Black","#2A2A2E"],["White","#F0F0F0"]]$j$::jsonb,$j$[["256GB",0],["512GB",11000]]$j$::jsonb,$j${"screen":"6.3 بوصة ProMotion 120Hz","chip":"Apple A19","cam":"كاميرتان 48MP","ram":"8GB","bat":"حتى 30 ساعة فيديو","sto":"من 256GB"}$j$::jsonb,null,null),
($t$p4$t$,4,$t$phones$t$,$t$Samsung$t$,$t$phone$t$,$t$pill$t$,null,$t$Galaxy A56 5G$t$,20500,22000,$t$$t$,true,$j$[["Graphite","#3A3B3F"],["Light Gray","#D7D8DA"],["Olive","#8E9572"],["Pink","#E7C8CE"]]$j$::jsonb,$j$[["256GB",0]]$j$::jsonb,$j${"screen":"6.7 بوصة AMOLED 120Hz","chip":"Exynos 1580","cam":"50MP رئيسية","ram":"8GB","bat":"5000 mAh","sto":"256GB"}$j$::jsonb,null,null),
($t$p5$t$,5,$t$phones$t$,$t$Xiaomi$t$,$t$phone$t$,$t$square$t$,null,$t$Redmi Note 14 Pro$t$,15999,17200,$t$$t$,true,$j$[["Midnight Black","#232326"],["Ocean Blue","#3A6E9E"],["Lavender Purple","#B7A6D6"]]$j$::jsonb,$j$[["256GB",0],["512GB",2500]]$j$::jsonb,$j${"screen":"6.67 بوصة AMOLED 120Hz","chip":"Dimensity 7300 Ultra","cam":"200MP رئيسية","ram":"8GB","bat":"5110 mAh","sto":"من 256GB"}$j$::jsonb,null,null),
($t$p6$t$,6,$t$phones$t$,$t$OPPO$t$,$t$phone$t$,$t$square$t$,null,$t$Reno 13 5G$t$,24500,0,$t$$t$,true,$j$[["Plume White","#ECEBE8"],["Luminous Blue","#8FB2D6"]]$j$::jsonb,$j$[["256GB",0]]$j$::jsonb,$j${"screen":"6.59 بوصة AMOLED 120Hz","chip":"Dimensity 8350","cam":"50MP رئيسية","ram":"12GB","bat":"5600 mAh","sto":"256GB"}$j$::jsonb,null,null),
($t$p7$t$,7,$t$phones$t$,$t$realme$t$,$t$phone$t$,$t$round$t$,null,$t$realme 14 Pro$t$,18900,0,$t$$t$,false,$j$[["Pearl White","#EEEDEA"],["Suede Grey","#7C7F84"]]$j$::jsonb,$j$[["256GB",0]]$j$::jsonb,$j${"screen":"6.77 بوصة OLED 120Hz","chip":"Dimensity 7300 Energy","cam":"50MP رئيسية","ram":"8GB","bat":"6000 mAh","sto":"256GB"}$j$::jsonb,null,null),
($t$a1$t$,8,$t$audio$t$,$t$Hathout Select$t$,$t$buds$t$,$t$square$t$,null,$t$سماعة لاسلكية بعزل ضوضاء$t$,1250,1600,$t$$t$,true,null,null,null,null,null),
($t$a2$t$,9,$t$audio$t$,$t$Hathout Select$t$,$t$head$t$,$t$square$t$,null,$t$سماعة رأس لاسلكية$t$,1850,0,$t$$t$,true,$j$[["Black","#232326"],["Sand","#D8CBB7"],["Navy","#2E3C58"]]$j$::jsonb,null,null,null,null),
($t$c1$t$,10,$t$power$t$,$t$Anker$t$,$t$charger$t$,$t$square$t$,null,$t$شاحن سريع USB-C ‏25W$t$,650,0,$t$$t$,true,null,null,null,null,null),
($t$c2$t$,11,$t$power$t$,$t$Anker$t$,$t$bank$t$,$t$square$t$,null,$t$باور بانك 20000mAh$t$,1150,1400,$t$$t$,true,$j$[["Black","#232326"],["White","#ECECEE"]]$j$::jsonb,null,null,null,null),
($t$c3$t$,12,$t$power$t$,$t$Hathout Select$t$,$t$cable$t$,$t$square$t$,null,$t$كابل USB-C مضفّر ‏1 متر$t$,280,0,$t$$t$,true,$j$[["Graphite","#3A3A40"],["White","#E9E9EC"]]$j$::jsonb,null,null,null,null),
($t$s1$t$,13,$t$protect$t$,$t$Hathout Select$t$,$t$case$t$,$t$square$t$,null,$t$جراب سيليكون لـ iPhone 17 Pro Max$t$,350,450,$t$$t$,true,$j$[["Navy","#2F3A4F"],["Stone","#B9B3A9"],["Black","#232326"],["Clay","#B76E57"]]$j$::jsonb,null,null,null,$j$["iPhone 17 Pro Max"]$j$::jsonb),
($t$s2$t$,14,$t$protect$t$,$t$Hathout Select$t$,$t$glass$t$,$t$square$t$,null,$t$واقي شاشة زجاجي 9H$t$,150,0,$t$تركيب مجاني$t$,true,null,null,null,null,null),
($t$s3$t$,16,$t$protect$t$,$t$Hathout Select$t$,$t$case$t$,$t$square$t$,$t$#CFE0F2$t$,$t$جراب شفاف MagSafe لـ iPhone 17$t$,450,0,$t$$t$,true,null,null,null,null,$j$["iPhone 17"]$j$::jsonb),
($t$s4$t$,17,$t$protect$t$,$t$Hathout Select$t$,$t$case$t$,$t$square$t$,null,$t$جراب ضد الصدمات لـ Galaxy S25 Ultra$t$,550,650,$t$$t$,true,$j$[["Black","#2B2D31"],["Blue","#2F3D5C"]]$j$::jsonb,null,null,null,$j$["Galaxy S25 Ultra"]$j$::jsonb),
($t$s5$t$,18,$t$protect$t$,$t$Hathout Select$t$,$t$glass$t$,$t$square$t$,$t$#5B6B86$t$,$t$اسكرينة خصوصية لـ iPhone 17 Pro Max$t$,250,0,$t$$t$,true,null,null,null,null,$j$["iPhone 17 Pro Max"]$j$::jsonb),
($t$s6$t$,19,$t$protect$t$,$t$Hathout Select$t$,$t$case$t$,$t$square$t$,null,$t$جراب جلد لـ Redmi Note 14 Pro$t$,300,0,$t$$t$,true,$j$[["Brown","#7A4E32"],["Black","#232326"]]$j$::jsonb,null,null,null,$j$["Redmi Note 14 Pro"]$j$::jsonb),
($t$s7$t$,20,$t$protect$t$,$t$Hathout Select$t$,$t$glass$t$,$t$square$t$,$t$#22E6FF$t$,$t$اسكرينة 9H لـ Galaxy S25 Ultra$t$,200,0,$t$$t$,true,null,null,null,null,$j$["Galaxy S25 Ultra"]$j$::jsonb),
($t$w1$t$,15,$t$watch$t$,$t$Hathout Select$t$,$t$watch$t$,$t$square$t$,null,$t$ساعة ذكية بمكالمات بلوتوث$t$,2300,2800,$t$$t$,true,$j$[["Midnight","#2B2B30"],["Starlight","#E5DED2"],["Blue","#3B4F72"]]$j$::jsonb,null,null,null,null)
on conflict (id) do nothing;

insert into public.settings (key, value) values
($t$contact$t$, $j${"whatsapp":"201023602024","phone":"01023602024","facebook":"https://www.facebook.com/share/1CXvdjomvR/?mibextid=wwXIfr","instagram":"","tiktok":""}$j$::jsonb),
($t$branches$t$, $j$[{"name":"فرع مول 4","addr":"مول 4 شوبينج، مدينة السادات","open":11,"close":24,"q":"Moll 4 shopping, Sadat City, Egypt","phone":"01023602024"},{"name":"فرع داون تاون مول","addr":"داون تاون مول، مدينة السادات","open":11,"close":24,"q":"Downtown Mall, Sadat City, Egypt","phone":"01023602024"}]$j$::jsonb),
($t$topbar$t$, $j$["توصيل لكل أنحاء مدينة السادات — والدفع عند الاستلام","جميع المنتجات أصلية ومعها فاتورة وضمان","استبدل هاتفك القديم واحصل على خصم فوري على الجديد"]$j$::jsonb),
($t$slides$t$, $j$[{"eyebrow":"وصل حديثًا","title":"iPhone 17 Pro Max","sub":"التصميم الأقوى. الكاميرا الأذكى. الأداء الأسرع.","pid":"p1"},{"eyebrow":"الأكثر مبيعًا من سامسونج","title":"Galaxy S25 Ultra","sub":"قوة الذكاء الاصطناعي، وكاميرا بدقة احترافية.","pid":"p2"},{"eyebrow":"إكسسوارات أصلية","title":"كل ما يكمّل هاتفك.","sub":"سماعات، شواحن، حماية وساعات ذكية — بضمان وبأسعار تنافسية.","pid":""}]$j$::jsonb),
($t$faq$t$, $j$[["كيف أطلب من الموقع؟","أضف المنتجات إلى السلة، أدخل اسمك ورقم هاتفك واختر طريقة الاستلام، ثم اضغط «إتمام الطلب عبر واتساب». يصلنا طلبك كاملًا ونتواصل معك للتأكيد."],["هل المنتجات أصلية؟","نعم، جميع منتجاتنا أصلية ومعها فاتورة وضمان."],["ما طرق الدفع المتاحة؟","الدفع نقدًا عند الاستلام، أو عبر المحافظ الإلكترونية وإنستاباي."],["هل يوجد توصيل؟","نوصّل لكل أنحاء مدينة السادات، وتكلفة التوصيل حسب المنطقة. وللمحافظات الأخرى نتفق معك على الشحن عبر واتساب."],["كيف يعمل برنامج الاستبدال؟","أرسل بيانات هاتفك من نموذج الاستبدال، ونرد عليك بعرض سعر يُخصم مباشرةً من سعر هاتفك الجديد."]]$j$::jsonb),
($t$delivery$t$, $j${"fee":0,"note":"حسب المنطقة"}$j$::jsonb)
on conflict (key) do nothing;

-- =====================================================================
--  Shop owner's login email (must match the user in
--     Authentication > Users). Change it here to add another admin.
-- =====================================================================
insert into public.admins(email) values ('khadega70112022@gmail.com') on conflict do nothing;
