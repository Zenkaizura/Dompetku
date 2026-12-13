-- =====================================================================
-- Database Dompetku untuk Supabase
-- Cara pakai: Supabase > SQL Editor > New query > tempel semua isi file
-- ini > Run. Cukup dijalankan sekali.
-- =====================================================================

-- Tabel transaksi: satu baris = satu pemasukan/pengeluaran
create table if not exists public.transactions (
  id       text primary key,
  user_id  uuid not null default auth.uid() references auth.users(id) on delete cascade,
  type     text not null check (type in ('in', 'out')),   -- in = pemasukan, out = pengeluaran
  amount   bigint not null check (amount >= 0),           -- dalam rupiah
  cat      text not null,                                 -- kategori
  date     date not null,                                 -- tanggal transaksi
  note     text not null default '',                      -- alasan / catatan
  ts       bigint not null default 0                      -- waktu dicatat
);
create index if not exists transactions_user_date on public.transactions (user_id, date desc);

-- Tabel pengaturan: saldo awal, anggaran, target tabungan, skenario planning
create table if not exists public.settings (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  cfg        jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- Izin akses tabel untuk pengguna yang sudah login
grant usage on schema public to authenticated;
grant select, insert, update, delete on table public.transactions to authenticated;
grant select, insert, update, delete on table public.settings     to authenticated;

-- Keamanan: setiap akun HANYA bisa membaca dan mengubah datanya sendiri
alter table public.transactions enable row level security;
alter table public.settings     enable row level security;

drop policy if exists "transaksi milik sendiri - baca"   on public.transactions;
drop policy if exists "transaksi milik sendiri - tambah" on public.transactions;
drop policy if exists "transaksi milik sendiri - ubah"   on public.transactions;
drop policy if exists "transaksi milik sendiri - hapus"  on public.transactions;
create policy "transaksi milik sendiri - baca"   on public.transactions for select to authenticated using ((select auth.uid()) = user_id);
create policy "transaksi milik sendiri - tambah" on public.transactions for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "transaksi milik sendiri - ubah"   on public.transactions for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "transaksi milik sendiri - hapus"  on public.transactions for delete to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "pengaturan milik sendiri - baca"   on public.settings;
drop policy if exists "pengaturan milik sendiri - tambah" on public.settings;
drop policy if exists "pengaturan milik sendiri - ubah"   on public.settings;
create policy "pengaturan milik sendiri - baca"   on public.settings for select to authenticated using ((select auth.uid()) = user_id);
create policy "pengaturan milik sendiri - tambah" on public.settings for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "pengaturan milik sendiri - ubah"   on public.settings for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
