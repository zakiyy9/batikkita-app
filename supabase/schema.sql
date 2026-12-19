-- =====================================================================
-- BatikKita · skema database Supabase
-- Jalankan seluruh file ini sekali di Supabase: SQL Editor → New query →
-- tempel → Run. Aman dijalankan ulang (memakai IF NOT EXISTS / ON CONFLICT).
-- =====================================================================

-- ---------- Tabel ----------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  nama text not null default '',
  email text not null default '',
  telepon text not null default '',
  dibuat timestamptz not null default now()
);

create table if not exists public.stores (
  id text primary key,
  owner_id uuid references auth.users(id) on delete set null,
  nama text not null,
  lokasi text not null default '',
  deskripsi text not null default '',
  avatar text not null default '',
  jarak_km numeric not null default 0,
  dibuat timestamptz not null default now()
);

create table if not exists public.products (
  id text primary key,
  store_id text not null references public.stores(id) on delete cascade,
  nama text not null,
  kategori text not null check (kategori in ('kain','pakaian','aksesori')),
  harga integer not null check (harga >= 0),
  modal integer not null default 0 check (modal >= 0),
  meta text not null default '',
  deskripsi text not null default '',
  stok integer not null default 0 check (stok >= 0),
  stok_ukuran jsonb not null default '{}'::jsonb,
  gambar text[] not null default '{}',
  rating numeric not null default 0,
  jumlah_ulasan integer not null default 0,
  terjual integer not null default 0,
  favorit_toko boolean not null default false,
  aktif boolean not null default true,
  dibuat timestamptz not null default now()
);

create table if not exists public.reviews (
  id text primary key,
  product_id text not null references public.products(id) on delete cascade,
  user_id uuid references auth.users(id) on delete set null,
  nama text not null,
  bintang integer not null check (bintang between 1 and 5),
  teks text not null default '',
  varian text not null default '',
  dibuat timestamptz not null default now()
);

create table if not exists public.favorites (
  user_id uuid not null references auth.users(id) on delete cascade,
  product_id text not null references public.products(id) on delete cascade,
  primary key (user_id, product_id)
);

create table if not exists public.addresses (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  label text not null default 'Rumah',
  penerima text not null,
  telepon text not null,
  alamat text not null,
  kota text not null,
  utama boolean not null default false
);

create table if not exists public.orders (
  id text primary key,
  kode text not null,
  buyer_id uuid not null references auth.users(id) on delete cascade,
  buyer_nama text not null default '',
  store_id text not null references public.stores(id) on delete cascade,
  status text not null default 'menunggu_bayar'
    check (status in ('menunggu_bayar','dikemas','dikirim','selesai','batal')),
  alamat jsonb not null default '{}'::jsonb,
  kurir text not null default '',
  ongkir integer not null default 0,
  subtotal integer not null default 0,
  diskon integer not null default 0,
  total integer not null default 0,
  metode text not null default '',
  resi text not null default '',
  dikirim_pada timestamptz,
  selesai_pada timestamptz,
  dibuat timestamptz not null default now()
);

create table if not exists public.order_items (
  id text primary key,
  order_id text not null references public.orders(id) on delete cascade,
  product_id text references public.products(id) on delete set null,
  nama text not null,
  harga integer not null,
  modal integer not null default 0,
  jumlah integer not null check (jumlah > 0),
  ukuran text not null default '',
  gambar text not null default '',
  diulas boolean not null default false
);

create table if not exists public.cash_sales (
  id text primary key,
  store_id text not null references public.stores(id) on delete cascade,
  kode text not null,
  metode text not null check (metode in ('Tunai','QRIS')),
  total integer not null,
  diterima integer not null default 0,
  modal integer not null default 0,
  items jsonb not null default '[]'::jsonb,
  dibuat timestamptz not null default now()
);

create table if not exists public.finance_entries (
  id text primary key,
  store_id text not null references public.stores(id) on delete cascade,
  jenis text not null check (jenis in ('pemasukan','pengeluaran','modal')),
  nominal integer not null check (nominal > 0),
  keterangan text not null default '',
  tanggal date not null default current_date,
  dibuat timestamptz not null default now()
);

create table if not exists public.promos (
  id text primary key,
  store_id text not null references public.stores(id) on delete cascade,
  product_id text references public.products(id) on delete cascade,
  jenis text not null check (jenis in ('diskon','potongan','ongkir')),
  nilai integer not null default 0,
  mulai date not null default current_date,
  selesai date not null default current_date,
  target text not null default 'sekitar',
  status text not null default 'aktif' check (status in ('aktif','draf','selesai')),
  dibuat timestamptz not null default now()
);

create table if not exists public.partnerships (
  id text primary key,
  store_id text not null references public.stores(id) on delete cascade,
  mitra text not null,
  jenis text not null,
  status text not null default 'menunggu' check (status in ('menunggu','aktif')),
  dibuat timestamptz not null default now()
);

create table if not exists public.forum_topics (
  id text primary key,
  user_id uuid references auth.users(id) on delete set null,
  nama text not null,
  peran text not null default '',
  kategori text not null,
  judul text not null,
  isi text not null default '',
  dibuat timestamptz not null default now()
);

create table if not exists public.forum_replies (
  id text primary key,
  topic_id text not null references public.forum_topics(id) on delete cascade,
  user_id uuid references auth.users(id) on delete set null,
  nama text not null,
  isi text not null,
  dibuat timestamptz not null default now()
);

create table if not exists public.messages (
  id text primary key,
  store_id text not null references public.stores(id) on delete cascade,
  buyer_id uuid not null references auth.users(id) on delete cascade,
  dari text not null check (dari in ('pembeli','penjual')),
  isi text not null,
  dibuat timestamptz not null default now()
);

create table if not exists public.notifications (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  judul text not null,
  isi text not null default '',
  tujuan text not null default '',
  dibaca boolean not null default false,
  dibuat timestamptz not null default now()
);

create index if not exists products_store_idx on public.products(store_id);
create index if not exists orders_buyer_idx on public.orders(buyer_id);
create index if not exists orders_store_idx on public.orders(store_id);
create index if not exists order_items_order_idx on public.order_items(order_id);

-- ---------- Fungsi bantu ----------
create or replace function public.pemilik_toko(p_store text)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from stores where id = p_store and owner_id = auth.uid());
$$;

create or replace function public.bisa_lihat_pesanan(p_order text)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from orders o
    where o.id = p_order and (o.buyer_id = auth.uid() or public.pemilik_toko(o.store_id))
  );
$$;

-- Mengurangi (atau mengembalikan, jika p_jumlah negatif) stok produk dan
-- stok per ukuran. Boleh dipanggil pemilik toko, atau pembeli yang punya
-- pesanan berisi produk tersebut.
create or replace function public.ubah_stok(p_product text, p_ukuran text, p_jumlah integer)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_store text;
begin
  select store_id into v_store from products where id = p_product;
  if v_store is null then raise exception 'Produk tidak ditemukan'; end if;
  if not (public.pemilik_toko(v_store) or exists (
      select 1 from order_items i join orders o on o.id = i.order_id
      where i.product_id = p_product and o.buyer_id = auth.uid())) then
    raise exception 'Tidak diizinkan mengubah stok';
  end if;
  update products set
    stok = greatest(stok - p_jumlah, 0),
    terjual = greatest(terjual + p_jumlah, 0),
    stok_ukuran = case
      when coalesce(p_ukuran, '') = '' or not (stok_ukuran ? p_ukuran) then stok_ukuran
      else jsonb_set(stok_ukuran, array[p_ukuran],
             to_jsonb(greatest((stok_ukuran->>p_ukuran)::int - p_jumlah, 0)))
    end
  where id = p_product;
end;
$$;

-- Penjual baru: ambil alih toko contoh yang belum punya pemilik (mis. Butik
-- Zaki) bila namanya sama, atau buat toko baru.
create or replace function public.klaim_toko(p_id text, p_nama text, p_lokasi text)
returns text language plpgsql security definer set search_path = public as $$
declare
  v_id text;
begin
  select id into v_id from stores where owner_id = auth.uid() limit 1;
  if v_id is not null then return v_id; end if;
  select id into v_id from stores
    where owner_id is null and lower(nama) = lower(trim(p_nama)) limit 1;
  if v_id is not null then
    update stores set owner_id = auth.uid() where id = v_id;
    return v_id;
  end if;
  insert into stores (id, owner_id, nama, lokasi, deskripsi)
    values (p_id, auth.uid(), trim(p_nama), coalesce(p_lokasi, ''), 'UMKM batik');
  return p_id;
end;
$$;

-- Profil otomatis saat akun dibuat
create or replace function public.buat_profil()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into profiles (id, nama, email, telepon)
  values (new.id,
          coalesce(new.raw_user_meta_data->>'nama', ''),
          coalesce(new.email, ''),
          coalesce(new.raw_user_meta_data->>'telepon', ''))
  on conflict (id) do nothing;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.buat_profil();

-- ---------- Row Level Security ----------
alter table public.profiles enable row level security;
alter table public.stores enable row level security;
alter table public.products enable row level security;
alter table public.reviews enable row level security;
alter table public.favorites enable row level security;
alter table public.addresses enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.cash_sales enable row level security;
alter table public.finance_entries enable row level security;
alter table public.promos enable row level security;
alter table public.partnerships enable row level security;
alter table public.forum_topics enable row level security;
alter table public.forum_replies enable row level security;
alter table public.messages enable row level security;
alter table public.notifications enable row level security;

drop policy if exists "profil dibaca pengguna" on public.profiles;
create policy "profil dibaca pengguna" on public.profiles for select to authenticated using (true);
drop policy if exists "profil sendiri" on public.profiles;
create policy "profil sendiri" on public.profiles for all to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists "toko publik" on public.stores;
create policy "toko publik" on public.stores for select using (true);
drop policy if exists "toko pemilik ubah" on public.stores;
create policy "toko pemilik ubah" on public.stores for update to authenticated
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "toko dibuat pemilik" on public.stores;
create policy "toko dibuat pemilik" on public.stores for insert to authenticated
  with check (owner_id = auth.uid());

drop policy if exists "produk publik" on public.products;
create policy "produk publik" on public.products for select using (true);
drop policy if exists "produk dikelola pemilik" on public.products;
create policy "produk dikelola pemilik" on public.products for all to authenticated
  using (public.pemilik_toko(store_id)) with check (public.pemilik_toko(store_id));

drop policy if exists "ulasan publik" on public.reviews;
create policy "ulasan publik" on public.reviews for select using (true);
drop policy if exists "ulasan ditulis sendiri" on public.reviews;
create policy "ulasan ditulis sendiri" on public.reviews for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists "favorit sendiri" on public.favorites;
create policy "favorit sendiri" on public.favorites for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "alamat sendiri" on public.addresses;
create policy "alamat sendiri" on public.addresses for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "pesanan dilihat" on public.orders;
create policy "pesanan dilihat" on public.orders for select to authenticated
  using (buyer_id = auth.uid() or public.pemilik_toko(store_id));
drop policy if exists "pesanan dibuat pembeli" on public.orders;
create policy "pesanan dibuat pembeli" on public.orders for insert to authenticated
  with check (buyer_id = auth.uid());
drop policy if exists "pesanan diubah" on public.orders;
create policy "pesanan diubah" on public.orders for update to authenticated
  using (buyer_id = auth.uid() or public.pemilik_toko(store_id))
  with check (buyer_id = auth.uid() or public.pemilik_toko(store_id));

drop policy if exists "item pesanan dilihat" on public.order_items;
create policy "item pesanan dilihat" on public.order_items for select to authenticated
  using (public.bisa_lihat_pesanan(order_id));
drop policy if exists "item pesanan dibuat" on public.order_items;
create policy "item pesanan dibuat" on public.order_items for insert to authenticated
  with check (exists (select 1 from public.orders o where o.id = order_id and o.buyer_id = auth.uid()));
drop policy if exists "item pesanan diubah" on public.order_items;
create policy "item pesanan diubah" on public.order_items for update to authenticated
  using (public.bisa_lihat_pesanan(order_id)) with check (public.bisa_lihat_pesanan(order_id));

drop policy if exists "kasir pemilik" on public.cash_sales;
create policy "kasir pemilik" on public.cash_sales for all to authenticated
  using (public.pemilik_toko(store_id)) with check (public.pemilik_toko(store_id));

drop policy if exists "keuangan pemilik" on public.finance_entries;
create policy "keuangan pemilik" on public.finance_entries for all to authenticated
  using (public.pemilik_toko(store_id)) with check (public.pemilik_toko(store_id));

drop policy if exists "promo aktif publik" on public.promos;
create policy "promo aktif publik" on public.promos for select
  using (status = 'aktif' or public.pemilik_toko(store_id));
drop policy if exists "promo pemilik" on public.promos;
create policy "promo pemilik" on public.promos for all to authenticated
  using (public.pemilik_toko(store_id)) with check (public.pemilik_toko(store_id));

drop policy if exists "kemitraan pemilik" on public.partnerships;
create policy "kemitraan pemilik" on public.partnerships for all to authenticated
  using (public.pemilik_toko(store_id)) with check (public.pemilik_toko(store_id));

drop policy if exists "forum publik" on public.forum_topics;
create policy "forum publik" on public.forum_topics for select using (true);
drop policy if exists "forum ditulis" on public.forum_topics;
create policy "forum ditulis" on public.forum_topics for insert to authenticated
  with check (user_id = auth.uid());
drop policy if exists "balasan publik" on public.forum_replies;
create policy "balasan publik" on public.forum_replies for select using (true);
drop policy if exists "balasan ditulis" on public.forum_replies;
create policy "balasan ditulis" on public.forum_replies for insert to authenticated
  with check (user_id = auth.uid());

drop policy if exists "pesan dilihat" on public.messages;
create policy "pesan dilihat" on public.messages for select to authenticated
  using (buyer_id = auth.uid() or public.pemilik_toko(store_id));
drop policy if exists "pesan dikirim" on public.messages;
create policy "pesan dikirim" on public.messages for insert to authenticated
  with check ((dari = 'pembeli' and buyer_id = auth.uid())
           or (dari = 'penjual' and public.pemilik_toko(store_id)));

drop policy if exists "notifikasi sendiri" on public.notifications;
create policy "notifikasi sendiri" on public.notifications for select to authenticated
  using (user_id = auth.uid());
drop policy if exists "notifikasi diubah sendiri" on public.notifications;
create policy "notifikasi diubah sendiri" on public.notifications for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "notifikasi dikirim" on public.notifications;
create policy "notifikasi dikirim" on public.notifications for insert to authenticated
  with check (true);

grant execute on function public.ubah_stok(text, text, integer) to authenticated;
grant execute on function public.klaim_toko(text, text, text) to authenticated;

-- Hak akses dasar (RLS di atas tetap membatasi baris yang boleh dibaca/diubah)
grant usage on schema public to anon, authenticated;
grant select on all tables in schema public to anon;
grant select, insert, update, delete on all tables in schema public to authenticated;
