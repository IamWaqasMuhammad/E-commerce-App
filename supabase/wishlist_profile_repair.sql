begin;

set local lock_timeout = '5s';

alter table public.profiles add column location text;

create table public.wishlist_items (
    user_id uuid not null references auth.users(id) on delete cascade,
    product_id bigint not null check (product_id > 0),
    product jsonb not null check (
        jsonb_typeof(product) = 'object'
        and product @> jsonb_build_object('id', product_id)
    ),
    created_at timestamptz not null default now(),
    primary key (user_id, product_id)
);

alter table public.wishlist_items enable row level security;

revoke all on public.wishlist_items from public, anon, authenticated, service_role;
grant select, insert, delete on public.wishlist_items to authenticated;

create policy wishlist_read_own on public.wishlist_items
    for select to authenticated
    using ((select auth.uid()) = user_id);

create policy wishlist_save_own on public.wishlist_items
    for insert to authenticated
    with check ((select auth.uid()) = user_id);

create policy wishlist_remove_own on public.wishlist_items
    for delete to authenticated
    using ((select auth.uid()) = user_id);

commit;
