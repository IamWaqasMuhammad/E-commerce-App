-- Run against the Supabase project when deployment is authorized.
-- For the existing E-Commerce-App project, review wishlist_profile_repair.sql.
-- This draft also includes notification setup and was built for the original profile contract.
-- Extends the profiles table used by the app and adds account-owned storefront data.
begin;

create table if not exists public.profiles (
    id uuid primary key references auth.users(id) on delete cascade
);

alter table public.profiles
    add column if not exists name text,
    add column if not exists email text,
    add column if not exists phone text,
    add column if not exists location text,
    add column if not exists avatar_url text,
    add column if not exists auth_provider text;

create table if not exists public.wishlist_items (
    user_id uuid not null references auth.users(id) on delete cascade,
    product_id bigint not null check (product_id > 0),
    product jsonb not null check (
        jsonb_typeof(product) = 'object'
        and product @> jsonb_build_object('id', product_id)
    ),
    created_at timestamptz not null default now(),
    primary key (user_id, product_id)
);

create table if not exists public.app_notifications (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users(id) on delete cascade,
    title text not null check (char_length(title) between 1 and 120),
    message text not null check (char_length(message) between 1 and 500),
    created_at timestamptz not null default now()
);

create index if not exists app_notifications_user_id_idx
    on public.app_notifications (user_id);

alter table public.profiles enable row level security;
alter table public.wishlist_items enable row level security;
alter table public.app_notifications enable row level security;

revoke all on public.profiles, public.wishlist_items, public.app_notifications from anon;
revoke all on public.wishlist_items, public.app_notifications from authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select, insert, delete on public.wishlist_items to authenticated;
grant select on public.app_notifications to authenticated;
grant select, insert on public.app_notifications to service_role;

-- The restrictive profile policy also scopes any permissive legacy policies.
drop policy if exists storefront_profile_owner on public.profiles;
create policy storefront_profile_owner on public.profiles as restrictive
    for all to authenticated
    using ((select auth.uid()) = id)
    with check ((select auth.uid()) = id);

drop policy if exists storefront_profile_read on public.profiles;
create policy storefront_profile_read on public.profiles for select to authenticated
    using ((select auth.uid()) = id);
drop policy if exists storefront_profile_create on public.profiles;
create policy storefront_profile_create on public.profiles for insert to authenticated
    with check ((select auth.uid()) = id);
drop policy if exists storefront_profile_edit on public.profiles;
create policy storefront_profile_edit on public.profiles for update to authenticated
    using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

drop policy if exists storefront_wishlist_read on public.wishlist_items;
create policy storefront_wishlist_read on public.wishlist_items for select to authenticated
    using ((select auth.uid()) = user_id);
drop policy if exists storefront_wishlist_save on public.wishlist_items;
create policy storefront_wishlist_save on public.wishlist_items for insert to authenticated
    with check ((select auth.uid()) = user_id);
drop policy if exists storefront_wishlist_remove on public.wishlist_items;
create policy storefront_wishlist_remove on public.wishlist_items for delete to authenticated
    using ((select auth.uid()) = user_id);

drop policy if exists storefront_notifications_read on public.app_notifications;
create policy storefront_notifications_read on public.app_notifications for select to authenticated
    using ((select auth.uid()) = user_id);

do $$
begin
    if not exists (
        select 1 from pg_publication_tables
        where pubname = 'supabase_realtime'
          and schemaname = 'public'
          and tablename = 'app_notifications'
    ) then
        alter publication supabase_realtime add table public.app_notifications;
    end if;
end;
$$;

commit;
