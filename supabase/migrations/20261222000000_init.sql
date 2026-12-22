-- =====================================================================
-- 20261222000000_init.sql - Food Delivery App database.
--
-- Security model:
--   * Row Level Security (RLS) is ON for every table. The app uses the
--     public (anon/publishable) key, so policies are the only thing
--     protecting data: users see and change only their own rows.
--   * Money and order state are NEVER written by the client directly.
--     place_order / cancel_order run on the server (SECURITY DEFINER),
--     recompute prices from the menu and validate everything.
--   * public.tick() (pg_cron, every 5 s) stands in for the restaurant
--     and courier apps: it advances orders and answers chat messages.
--     Remove it once real partner apps exist.
-- =====================================================================

create extension if not exists pg_cron with schema pg_catalog;

-- ---------------------------------------------------------------------
-- Catalog (read-only for customers)
-- ---------------------------------------------------------------------

create table public.categories (
  id         text primary key,
  name       text not null,
  image_url  text not null,
  sort       int  not null default 0
);

create table public.restaurants (
  id                  text primary key,
  name                text not null,
  tags                text[] not null default '{}',
  description         text not null default '',
  image_urls          text[] not null check (cardinality(image_urls) > 0),
  rating              numeric(2,1) not null default 0,
  delivery_fee_cents  int not null default 0 check (delivery_fee_cents >= 0),
  delivery_minutes    int not null check (delivery_minutes > 0),
  category_ids        text[] not null default '{}',
  price_tier          smallint not null check (price_tier between 1 and 3),
  offers              text[] not null default '{}',
  lat                 double precision not null,
  lng                 double precision not null
);

-- sizes:       [{"inches": 14, "extra_cents": 800}, ...]
-- ingredients: [{"name": "Salt", "emoji": "🧂", "allergen": false}, ...]
create table public.foods (
  id                text primary key,
  restaurant_id     text not null references public.restaurants on delete cascade,
  category_id       text not null references public.categories,
  name              text not null,
  description       text not null default '',
  image_url         text not null,
  price_cents       int not null check (price_cents > 0),
  rating            numeric(2,1) not null default 0,
  delivery_minutes  int not null check (delivery_minutes > 0),
  sizes             jsonb not null default '[]',
  ingredients       jsonb not null default '[]',
  is_available      boolean not null default true
);
create index foods_restaurant_idx on public.foods (restaurant_id);
create index foods_category_idx on public.foods (category_id);

-- Category chips show "Starting $x"; 'all' covers the whole menu.
create view public.category_summaries
with (security_invoker = on) as
select c.id, c.name, c.image_url, c.sort,
       coalesce(
         case when c.id = 'all'
              then (select min(price_cents) from public.foods where is_available)
              else min(f.price_cents) end,
         0) as starting_price_cents
from public.categories c
left join public.foods f on f.category_id = c.id and f.is_available
group by c.id;

create table public.couriers (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  phone      text not null,
  photo_url  text not null,
  active     boolean not null default true
);

-- ---------------------------------------------------------------------
-- Customer data
-- ---------------------------------------------------------------------

create table public.profiles (
  id          uuid primary key references auth.users on delete cascade,
  full_name   text not null default '',
  phone       text not null default '',
  bio         text not null default '',
  avatar_url  text not null default '',
  updated_at  timestamptz not null default now()
);

-- id is text so the app can create ids offline ('addr-...').
create table public.addresses (
  id          text primary key default gen_random_uuid()::text,
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  label       text not null check (label in ('home', 'work', 'other')),
  line        text not null check (length(line) between 1 and 300),
  street      text not null default '',
  post_code   text not null default '',
  apartment   text not null default '',
  latitude    double precision not null check (latitude between -90 and 90),
  longitude   double precision not null check (longitude between -180 and 180),
  created_at  timestamptz not null default now()
);
create index addresses_user_idx on public.addresses (user_id);

-- Card METADATA only. Real numbers must go to a payment provider
-- (e.g. Stripe) which returns a token; never store PANs here.
-- test_decline marks the 4000 0000 0000 0002 test card.
create table public.saved_cards (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null default auth.uid() references auth.users on delete cascade,
  brand         text not null check (brand in ('visa', 'mastercard')),
  holder_name   text not null check (length(holder_name) between 1 and 100),
  last4         text not null check (last4 ~ '^[0-9]{4}$'),
  expiry        text not null check (expiry ~ '^(0[1-9]|1[0-2])/[0-9]{4}$'),
  test_decline  boolean not null default false,
  created_at    timestamptz not null default now()
);
create index saved_cards_user_idx on public.saved_cards (user_id);

create table public.favourites (
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  food_id     text not null references public.foods on delete cascade,
  created_at  timestamptz not null default now(),
  primary key (user_id, food_id)
);

-- ---------------------------------------------------------------------
-- Orders
-- ---------------------------------------------------------------------

create sequence public.order_number_seq start 300000;

create table public.orders (
  id              text primary key default nextval('public.order_number_seq')::text,
  user_id         uuid not null references auth.users on delete cascade,
  restaurant_id   text not null references public.restaurants,
  category        text not null default 'Food',
  status          text not null default 'ongoing'
                    check (status in ('ongoing', 'completed', 'canceled')),
  step            text not null default 'received'
                    check (step in ('received', 'preparing', 'pickedUp', 'arriving')),
  subtotal_cents  int not null,
  delivery_cents  int not null,
  total_cents     int not null,
  payment_method  text not null check (payment_method in ('cash', 'visa', 'mastercard', 'paypal')),
  card_id         uuid references public.saved_cards on delete set null,
  address         jsonb not null,
  courier_id      uuid references public.couriers,
  route           jsonb not null default '[]',
  placed_at       timestamptz not null default now(),
  eta_at          timestamptz not null,
  updated_at      timestamptz not null default now()
);
create index orders_user_idx on public.orders (user_id, placed_at desc);

create table public.order_items (
  id                bigint generated always as identity primary key,
  order_id          text not null references public.orders on delete cascade,
  food_id           text references public.foods on delete set null,
  name              text not null,
  size_inches       int,
  quantity          int not null check (quantity between 1 and 99),
  unit_price_cents  int not null
);
create index order_items_order_idx on public.order_items (order_id);

create table public.chat_messages (
  id            uuid primary key default gen_random_uuid(),
  order_id      text not null references public.orders on delete cascade,
  from_courier  boolean not null default false,
  body          text not null check (length(body) between 1 and 1000),
  sent_at       timestamptz not null default now(),
  read_at       timestamptz
);
create index chat_messages_order_idx on public.chat_messages (order_id, sent_at);

create table public.reviews (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null default auth.uid() references auth.users on delete cascade,
  order_id       text not null references public.orders on delete cascade,
  restaurant_id  text not null references public.restaurants,
  stars          smallint not null check (stars between 1 and 5),
  comment        text not null default '' check (length(comment) <= 1000),
  reply          text,
  created_at     timestamptz not null default now(),
  unique (user_id, order_id)
);

create table public.notifications (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  type        text not null check (type in ('order', 'delivery', 'offer', 'system')),
  title       text not null,
  body        text not null,
  order_id    text references public.orders on delete cascade,
  image_url   text,
  read        boolean not null default false,
  created_at  timestamptz not null default now()
);
create index notifications_user_idx on public.notifications (user_id, created_at desc);

-- ---------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------

alter table public.categories    enable row level security;
alter table public.restaurants   enable row level security;
alter table public.foods         enable row level security;
alter table public.couriers      enable row level security;
alter table public.profiles      enable row level security;
alter table public.addresses     enable row level security;
alter table public.saved_cards   enable row level security;
alter table public.favourites    enable row level security;
alter table public.orders        enable row level security;
alter table public.order_items   enable row level security;
alter table public.chat_messages enable row level security;
alter table public.reviews       enable row level security;
alter table public.notifications enable row level security;

-- Menu is public (browsing works before login too).
create policy "menu readable" on public.categories  for select to anon, authenticated using (true);
create policy "menu readable" on public.restaurants for select to anon, authenticated using (true);
create policy "menu readable" on public.foods       for select to anon, authenticated using (true);

-- Couriers: only the one delivering one of your orders.
create policy "own courier" on public.couriers for select to authenticated
  using (exists (select 1 from public.orders o
                 where o.courier_id = couriers.id and o.user_id = (select auth.uid())));

create policy "own profile read" on public.profiles for select to authenticated
  using (id = (select auth.uid()));
create policy "own profile update" on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

create policy "own addresses" on public.addresses for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create policy "own cards read" on public.saved_cards for select to authenticated
  using (user_id = (select auth.uid()));
create policy "own cards insert" on public.saved_cards for insert to authenticated
  with check (user_id = (select auth.uid()));
create policy "own cards delete" on public.saved_cards for delete to authenticated
  using (user_id = (select auth.uid()));

create policy "own favourites" on public.favourites for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- Orders: read only. Writes go through place_order / cancel_order.
create policy "own orders" on public.orders for select to authenticated
  using (user_id = (select auth.uid()));
create policy "own order items" on public.order_items for select to authenticated
  using (exists (select 1 from public.orders o
                 where o.id = order_items.order_id and o.user_id = (select auth.uid())));

create policy "own chat read" on public.chat_messages for select to authenticated
  using (exists (select 1 from public.orders o
                 where o.id = chat_messages.order_id and o.user_id = (select auth.uid())));
-- Customers may only post as themselves, on their own ongoing order.
create policy "own chat send" on public.chat_messages for insert to authenticated
  with check (not from_courier and read_at is null and exists (
    select 1 from public.orders o
    where o.id = chat_messages.order_id and o.user_id = (select auth.uid())
      and o.status = 'ongoing'));

create policy "own reviews read" on public.reviews for select to authenticated
  using (user_id = (select auth.uid()));
create policy "own reviews delete" on public.reviews for delete to authenticated
  using (user_id = (select auth.uid()));
-- Only completed orders you placed, for that order's restaurant;
-- replies are written by the restaurant, never the customer.
create policy "review completed order" on public.reviews for insert to authenticated
  with check (user_id = (select auth.uid()) and reply is null and exists (
    select 1 from public.orders o
    where o.id = reviews.order_id and o.user_id = (select auth.uid())
      and o.status = 'completed' and o.restaurant_id = reviews.restaurant_id));
create policy "edit own review" on public.reviews for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and reply is null);

create policy "own notifications" on public.notifications for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- Column-level guard: customers can't change who owns a profile row.
revoke update on public.profiles from authenticated;
grant update (full_name, phone, bio, avatar_url, updated_at) on public.profiles to authenticated;
revoke update on public.notifications from authenticated;
grant update (read) on public.notifications to authenticated;
revoke insert, update, delete on public.orders, public.order_items from anon, authenticated;

-- ---------------------------------------------------------------------
-- New user: profile + welcome notification
-- ---------------------------------------------------------------------

create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''));

  insert into public.notifications (user_id, type, title, body, image_url)
  values (new.id, 'offer', 'Welcome! 25% off your first order',
          'Use code 1243CD2 at checkout on any restaurant.',
          'https://images.unsplash.com/photo-1773944052254-7ec12df45471?w=300&q=75&fm=webp&fit=crop');
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------
-- Placing an order
-- p_items: [{"food_id": "pizza-calzone", "size_inches": 14, "quantity": 2}]
-- p_expected_total_cents: what the app showed; if the menu changed
-- since, the order is refused instead of charging a surprise amount.
-- ---------------------------------------------------------------------

create function public.place_order(
  p_items jsonb,
  p_address_id text,
  p_payment_method text,
  p_card_id uuid,
  p_expected_total_cents int
)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid        uuid := auth.uid();
  v_address    public.addresses;
  v_card       public.saved_cards;
  v_item       jsonb;
  v_food       public.foods;
  v_extra      int;
  v_qty        int;
  v_size       int;
  v_subtotal   int := 0;
  v_delivery   int := 0;
  v_minutes    int := 0;
  v_rest       public.restaurants;
  v_courier    uuid;
  v_order_id   text;
  v_route      jsonb;
begin
  if v_uid is null then
    raise exception 'Please log in to place an order.';
  end if;
  if p_items is null or jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'Your cart is empty.';
  end if;
  if jsonb_array_length(p_items) > 50 then
    raise exception 'Too many items in one order.';
  end if;

  select * into v_address from public.addresses where id = p_address_id and user_id = v_uid;
  if not found then
    raise exception 'Please choose a delivery address.';
  end if;

  -- Price every line from the menu (never trust client prices).
  for v_item in select * from jsonb_array_elements(p_items) loop
    v_qty  := (v_item ->> 'quantity')::int;
    v_size := (v_item ->> 'size_inches')::int;
    if v_qty is null or v_qty not between 1 and 99 then
      raise exception 'Invalid quantity.';
    end if;
    select * into v_food from public.foods where id = v_item ->> 'food_id' and is_available;
    if not found then
      raise exception 'An item in your cart is no longer available.';
    end if;
    v_extra := 0;
    if v_size is not null then
      select (s ->> 'extra_cents')::int into v_extra
      from jsonb_array_elements(v_food.sizes) s
      where (s ->> 'inches')::int = v_size;
      if v_extra is null then
        raise exception 'That size is not available for %.', v_food.name;
      end if;
    end if;
    v_subtotal := v_subtotal + (v_food.price_cents + v_extra) * v_qty;

    select * into v_rest from public.restaurants where id = v_food.restaurant_id;
    v_delivery := greatest(v_delivery, v_rest.delivery_fee_cents);
    v_minutes  := greatest(v_minutes, v_rest.delivery_minutes);
  end loop;

  if v_subtotal + v_delivery <> p_expected_total_cents then
    raise exception 'Prices have changed. Please review your cart.';
  end if;

  -- Payment. Demo rule: card orders succeed unless it is the decline
  -- test card. Replace with a provider charge (Edge Function + Stripe).
  if p_payment_method in ('visa', 'mastercard') then
    select * into v_card from public.saved_cards
    where id = p_card_id and user_id = v_uid and brand = p_payment_method;
    if not found then
      raise exception 'Please add a card first.';
    end if;
    if v_card.test_decline then
      raise exception 'Your card was declined. Try another card.';
    end if;
  elsif p_payment_method not in ('cash', 'paypal') then
    raise exception 'Unsupported payment method.';
  end if;

  -- The first item's restaurant is the pickup point.
  select r.* into v_rest from public.restaurants r
  join public.foods f on f.restaurant_id = r.id
  where f.id = p_items -> 0 ->> 'food_id';

  select id into v_courier from public.couriers where active order by random() limit 1;

  -- Six points from restaurant to door, with a slight zigzag so the
  -- map looks like streets. Real routes come from a routing API.
  select jsonb_agg(jsonb_build_object(
           'lat', v_rest.lat + (v_address.latitude  - v_rest.lat) * i / 5.0
                  + case when i in (1, 3) then 0.0006 else 0 end,
           'lng', v_rest.lng + (v_address.longitude - v_rest.lng) * i / 5.0
                  - case when i in (2, 4) then 0.0006 else 0 end)
         order by i)
  into v_route
  from generate_series(0, 5) i;

  insert into public.orders (
    user_id, restaurant_id, subtotal_cents, delivery_cents, total_cents,
    payment_method, card_id, address, courier_id, route, eta_at)
  values (
    v_uid, v_rest.id, v_subtotal, v_delivery, v_subtotal + v_delivery,
    p_payment_method, v_card.id, to_jsonb(v_address) - 'user_id', v_courier, v_route,
    now() + make_interval(mins => v_minutes))
  returning id into v_order_id;

  insert into public.order_items (order_id, food_id, name, size_inches, quantity, unit_price_cents)
  select v_order_id, f.id, f.name, (i ->> 'size_inches')::int, (i ->> 'quantity')::int,
         f.price_cents + coalesce((
           select (s ->> 'extra_cents')::int from jsonb_array_elements(f.sizes) s
           where (s ->> 'inches')::int = (i ->> 'size_inches')::int), 0)
  from jsonb_array_elements(p_items) i
  join public.foods f on f.id = i ->> 'food_id';

  return v_order_id;
end;
$$;

-- Cancel is allowed until the courier picks the food up.
create function public.cancel_order(p_order_id text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.orders
  set status = 'canceled', updated_at = now()
  where id = p_order_id and user_id = auth.uid()
    and status = 'ongoing' and step in ('received', 'preparing');
  if not found then
    raise exception 'This order can no longer be canceled.';
  end if;
end;
$$;

-- Deletes the auth user; every table cascades from auth.users.
create function public.delete_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Please log in first.';
  end if;
  delete from auth.users where id = auth.uid();
end;
$$;

-- Search menu: name, tags or category, case-insensitive.
create function public.search_restaurants(q text)
returns setof public.restaurants
language sql stable
set search_path = ''
as $$
  select r.* from public.restaurants r
  where r.name ilike '%' || replace(replace(q, '%', '\%'), '_', '\_') || '%'
     or exists (select 1 from unnest(r.tags || r.category_ids) t
                where t ilike '%' || replace(replace(q, '%', '\%'), '_', '\_') || '%')
  order by r.rating desc
  limit 20;
$$;

create function public.search_foods(q text)
returns setof public.foods
language sql stable
set search_path = ''
as $$
  select f.* from public.foods f
  where f.is_available
    and (f.name ilike '%' || replace(replace(q, '%', '\%'), '_', '\_') || '%'
      or f.category_id ilike '%' || replace(replace(q, '%', '\%'), '_', '\_') || '%')
  order by f.rating desc
  limit 30;
$$;

revoke execute on function public.place_order, public.cancel_order, public.delete_account
  from public, anon;
grant execute on function public.place_order, public.cancel_order, public.delete_account
  to authenticated;
revoke execute on function public.handle_new_user from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- Notifications from order events
-- ---------------------------------------------------------------------

create function public.notify_order_event()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text;
  v_title text;
  v_body text;
  v_type text := 'order';
  v_courier text;
begin
  select name into v_name from public.restaurants where id = new.restaurant_id;
  select name into v_courier from public.couriers where id = new.courier_id;

  if tg_op = 'INSERT' then
    v_title := 'Order received';
    v_body  := v_name || ' has received order #' || new.id || '.';
    -- Courier says hi in the chat.
    insert into public.chat_messages (order_id, from_courier, body)
    values (new.id, true, 'Hi! I''m ' || coalesce(v_courier, 'your courier')
            || ' and I''ll be delivering your order.');
  elsif new.status = 'canceled' and old.status <> 'canceled' then
    v_title := 'Order canceled';
    v_body  := 'Order #' || new.id || ' was canceled. You have not been charged.';
  elsif new.status = 'completed' and old.status <> 'completed' then
    v_title := 'Order delivered';
    v_body  := v_name || ' delivered order #' || new.id || '. Enjoy your meal!';
  elsif new.step = 'pickedUp' and old.step <> 'pickedUp' then
    v_type  := 'delivery';
    v_title := 'Your order is on the way';
    v_body  := coalesce(v_courier, 'Your courier') || ' is heading to you with order #' || new.id || '.';
  else
    return new;
  end if;

  insert into public.notifications (user_id, type, title, body, order_id)
  values (new.user_id, v_type, v_title, v_body, new.id);
  return new;
end;
$$;

create trigger orders_notify
  after insert or update of status, step on public.orders
  for each row execute function public.notify_order_event();

-- ---------------------------------------------------------------------
-- Simulation of restaurant + courier (pg_cron, every 5 seconds)
-- Timeline as a share of the restaurant's delivery time:
--   0-10% received, 10-40% preparing, 40-80% picked up, 80-100% arriving,
--   then completed.
-- ---------------------------------------------------------------------

create function public.tick()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  replies text[] := array[
    'Got it! I will be there in a few minutes.',
    'On my way, traffic is light.',
    'Sure, I''ll call when I''m outside.',
    'Thanks! See you soon.'];
begin
  update public.orders o
  set status = 'completed', updated_at = now()
  where o.status = 'ongoing' and now() >= o.eta_at;

  update public.orders o
  set step = s.step, updated_at = now()
  from (
    select id,
           case
             when p >= 0.8 then 'arriving'
             when p >= 0.4 then 'pickedUp'
             when p >= 0.1 then 'preparing'
             else 'received'
           end as step
    from (select id, extract(epoch from now() - placed_at)
                     / nullif(extract(epoch from eta_at - placed_at), 0) as p
          from public.orders where status = 'ongoing') t
  ) s
  where o.id = s.id and o.step is distinct from s.step;

  -- Courier reads and answers messages older than 2 seconds.
  with pending as (
    select distinct on (order_id) order_id, from_courier, sent_at
    from public.chat_messages
    order by order_id, sent_at desc
  ), answer as (
    select p.order_id from pending p
    join public.orders o on o.id = p.order_id and o.status = 'ongoing'
    where not p.from_courier and p.sent_at < now() - interval '2 seconds'
  ), mark as (
    update public.chat_messages m set read_at = now()
    where m.order_id in (select order_id from answer) and not m.from_courier and m.read_at is null
  )
  insert into public.chat_messages (order_id, from_courier, body)
  select order_id, true, replies[1 + floor(random() * array_length(replies, 1))::int]
  from answer;

  -- Restaurants thank reviewers after a minute.
  update public.reviews
  set reply = case when stars >= 4 then 'Thank you for the kind words! See you again soon.'
                   else 'Sorry it wasn''t perfect - we''ll do better next time.' end
  where reply is null and created_at < now() - interval '1 minute';
end;
$$;

revoke execute on function public.tick from public, anon, authenticated;

select cron.schedule('food-delivery-tick', '5 seconds', 'select public.tick()');

-- ---------------------------------------------------------------------
-- Realtime (RLS still applies to what each user receives)
-- ---------------------------------------------------------------------

alter publication supabase_realtime add table public.orders, public.chat_messages, public.notifications;
