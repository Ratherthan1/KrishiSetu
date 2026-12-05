-- KrishiSetu MVP schema for Supabase (Postgres + Auth).
-- Run this in the Supabase SQL editor. Browser apps must only use the anon key.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('farmer','wholesaler')),
  name text not null default '',
  business text not null default '',
  municipality text not null default '',
  district text not null default '',
  phone text not null default '',
  language text not null default 'नेपाली',
  photo text not null default '',
  about text not null default '',
  buyer_type text not null default '',
  preferred_crops text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Retain existing legacy rows, but prevent any new profile from using the removed consumer role.
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check
  check (role in ('farmer','wholesaler')) not valid;

create or replace function public.create_profile_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare selected_role text;
begin
  selected_role := coalesce(new.raw_user_meta_data->>'role', 'farmer');
  if selected_role not in ('farmer','wholesaler') then selected_role := 'farmer'; end if;
  insert into public.profiles (id, role, name)
  values (new.id, selected_role, coalesce(new.raw_user_meta_data->>'name',''))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_krishisetu on auth.users;
create trigger on_auth_user_created_krishisetu
  after insert on auth.users
  for each row execute procedure public.create_profile_for_new_user();

create or replace function public.current_krishisetu_role()
returns text
language sql
stable
security definer
set search_path = public
as $$ select role from public.profiles where id = auth.uid() $$;

create or replace function public.protect_profile_role()
returns trigger
language plpgsql
as $$
begin
  if new.role <> old.role then
    raise exception 'Profile role cannot be changed after account creation';
  end if;
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists protect_krishisetu_profile_role on public.profiles;
create trigger protect_krishisetu_profile_role
  before update on public.profiles
  for each row execute procedure public.protect_profile_role();

create table if not exists public.produce_listings (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null references public.profiles(id) on delete cascade,
  seller_name text not null default '',
  seller_business text not null default '',
  seller_municipality text not null default '',
  seller_district text not null default '',
  crop text not null,
  kind text not null check (kind in ('Fruit','Vegetable','Grain')),
  emoji text not null default '🥬',
  quantity numeric(12,2) not null check (quantity > 0),
  unit text not null default 'kg',
  grade text not null default '',
  asking_price numeric(12,2) not null check (asking_price > 0),
  minimum_order numeric(12,2) not null check (minimum_order > 0 and minimum_order <= quantity),
  harvest_date date,
  municipality text not null default '',
  district text not null default '',
  fulfillment text not null default 'Farm pickup',
  note text not null default '',
  status text not null default 'available' check (status in ('available','reserved','sold','expired','removed')),
  expires_at timestamptz not null default now() + interval '14 days',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Safe to rerun on an existing project. Listing photos are resized in-browser for this prototype.
alter table public.produce_listings add column if not exists photo_url text not null default '';

create or replace function public.validate_krishisetu_listing()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if public.current_krishisetu_role() <> 'farmer' or new.seller_id <> auth.uid() then
    raise exception 'Only farmers may publish their own listings';
  end if;
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists validate_krishisetu_listing on public.produce_listings;
create trigger validate_krishisetu_listing
  before insert or update on public.produce_listings
  for each row execute procedure public.validate_krishisetu_listing();

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.produce_listings(id),
  buyer_id uuid not null references public.profiles(id),
  seller_id uuid not null references public.profiles(id),
  quantity numeric(12,2) not null check (quantity > 0),
  offer_price numeric(12,2) not null check (offer_price > 0),
  agreed_price numeric(12,2) check (agreed_price is null or agreed_price > 0),
  transport_estimate numeric(12,2) not null default 0 check (transport_estimate >= 0),
  fulfillment text not null default 'Buyer pickup',
  note text not null default '',
  seller_name text not null default '',
  buyer_name text not null default '',
  seller_municipality text not null default '',
  seller_district text not null default '',
  buyer_municipality text not null default '',
  buyer_district text not null default '',
  status text not null default 'offer' check (status in ('offer','counteroffer','accepted','collection_scheduled','in_transit','delivered','completed','cancelled','disputed')),
  events jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.orders add column if not exists seller_name text not null default '';
alter table public.orders add column if not exists buyer_name text not null default '';
alter table public.orders add column if not exists seller_municipality text not null default '';
alter table public.orders add column if not exists seller_district text not null default '';
alter table public.orders add column if not exists buyer_municipality text not null default '';
alter table public.orders add column if not exists buyer_district text not null default '';

create or replace function public.validate_krishisetu_order()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare listing public.produce_listings%rowtype;
  already_reserved numeric(12,2);
begin
  if tg_op = 'INSERT' then
    select * into listing from public.produce_listings where id = new.listing_id for update;
    if not found or listing.status <> 'available' or listing.expires_at <= now() then
      raise exception 'This listing is no longer available';
    end if;
    if public.current_krishisetu_role() <> 'wholesaler' or new.buyer_id <> auth.uid() then
      raise exception 'Only a wholesaler may make an offer';
    end if;
    if new.seller_id <> listing.seller_id or new.buyer_id = new.seller_id then
      raise exception 'Order participants do not match the listing';
    end if;
    if new.quantity < listing.minimum_order or new.quantity > listing.quantity then
      raise exception 'Order quantity is outside the listing range';
    end if;
    select coalesce(sum(quantity),0) into already_reserved from public.orders where listing_id = new.listing_id and status <> 'cancelled';
    if already_reserved + new.quantity > listing.quantity then
      raise exception 'This listing no longer has enough unreserved quantity';
    end if;
  else
    if auth.uid() not in (old.buyer_id, old.seller_id) then
      raise exception 'Only order participants may update this order';
    end if;
    if new.listing_id <> old.listing_id or new.buyer_id <> old.buyer_id or new.seller_id <> old.seller_id then
      raise exception 'Order listing and participants cannot be changed';
    end if;
    select * into listing from public.produce_listings where id = old.listing_id for update;
    select coalesce(sum(quantity),0) into already_reserved from public.orders where listing_id = old.listing_id and id <> old.id and status <> 'cancelled';
    if new.quantity < listing.minimum_order then
      raise exception 'Order quantity is below the listing minimum';
    end if;
    if new.status <> 'cancelled' and already_reserved + new.quantity > listing.quantity then
      raise exception 'This listing no longer has enough unreserved quantity';
    end if;
    new.updated_at := now();
  end if;
  return new;
end;
$$;

drop trigger if exists validate_krishisetu_order on public.orders;
create trigger validate_krishisetu_order
  before insert or update on public.orders
  for each row execute procedure public.validate_krishisetu_order();

create index if not exists produce_listings_market_idx on public.produce_listings(status, kind, district, crop);
create index if not exists produce_listings_seller_idx on public.produce_listings(seller_id, created_at desc);
create index if not exists orders_buyer_idx on public.orders(buyer_id, created_at desc);
create index if not exists orders_seller_idx on public.orders(seller_id, created_at desc);

alter table public.profiles enable row level security;
alter table public.produce_listings enable row level security;
alter table public.orders enable row level security;

drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own" on public.profiles for insert to authenticated with check (id = auth.uid());
drop policy if exists "profiles_read_own" on public.profiles;
create policy "profiles_read_own" on public.profiles for select to authenticated using (id = auth.uid());
drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists "listings_read_available" on public.produce_listings;
create policy "listings_read_available" on public.produce_listings for select to anon, authenticated using ((status = 'available' and expires_at > now()) or seller_id = auth.uid());
drop policy if exists "farmers_insert_listings" on public.produce_listings;
create policy "farmers_insert_listings" on public.produce_listings for insert to authenticated with check (seller_id = auth.uid() and public.current_krishisetu_role() = 'farmer');
drop policy if exists "farmers_update_own_listings" on public.produce_listings;
create policy "farmers_update_own_listings" on public.produce_listings for update to authenticated using (seller_id = auth.uid() and public.current_krishisetu_role() = 'farmer') with check (seller_id = auth.uid() and public.current_krishisetu_role() = 'farmer');
drop policy if exists "farmers_delete_own_listings" on public.produce_listings;
create policy "farmers_delete_own_listings" on public.produce_listings for delete to authenticated using (seller_id = auth.uid() and public.current_krishisetu_role() = 'farmer');

drop policy if exists "orders_read_participants" on public.orders;
create policy "orders_read_participants" on public.orders for select to authenticated using (buyer_id = auth.uid() or seller_id = auth.uid());
drop policy if exists "wholesalers_create_offers" on public.orders;
create policy "wholesalers_create_offers" on public.orders for insert to authenticated with check (buyer_id = auth.uid() and public.current_krishisetu_role() = 'wholesaler');
drop policy if exists "participants_update_orders" on public.orders;
create policy "participants_update_orders" on public.orders for update to authenticated using (buyer_id = auth.uid() or seller_id = auth.uid()) with check (buyer_id = auth.uid() or seller_id = auth.uid());

grant usage on schema public to anon, authenticated;
grant select on public.produce_listings to anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant insert, update, delete on public.produce_listings to authenticated;
grant select, insert, update on public.orders to authenticated;
grant execute on function public.current_krishisetu_role() to authenticated;

