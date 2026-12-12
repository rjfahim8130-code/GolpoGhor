-- Referrals + dynamic links (run in Supabase SQL editor)

create table if not exists public.referrals (
  id uuid primary key default gen_random_uuid(),
  referrer_id uuid not null references public.profiles(id) on delete cascade,
  referred_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (referred_id)
);

create table if not exists public.dynamic_links (
  id uuid primary key default gen_random_uuid(),
  label text not null,
  url text not null,
  icon text default 'link',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- optional column on profiles
alter table public.profiles
  add column if not exists referred_by uuid references public.profiles(id);

alter table public.profiles
  add column if not exists account_status text default 'active';
