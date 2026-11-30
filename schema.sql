-- NovaTech Store: database schema + dummy data (book chapter scenario 1)
-- Run in Supabase SQL Editor

create table if not exists categories (
  id bigint generated always as identity primary key,
  name text not null,
  name_en text
);

create table if not exists products (
  id bigint generated always as identity primary key,
  name text not null,
  brand text,
  category_id bigint references categories(id),
  price numeric not null,
  old_price numeric,
  stock int not null default 0,
  image_url text,
  description text,
  featured boolean default false,
  rating numeric default 5,
  created_at timestamptz default now()
);

create table if not exists customers (
  id bigint generated always as identity primary key,
  email text not null,
  full_name text,
  phone text,
  created_at timestamptz default now()
);

create table if not exists orders (
  id bigint generated always as identity primary key,
  customer_email text not null,
  customer_name text,
  phone text,
  address text,
  governorate text,
  payment_method text default 'cash_on_delivery',
  status text not null default 'pending',
  total numeric not null default 0,
  notes text,
  created_at timestamptz default now()
);

create table if not exists order_items (
  id bigint generated always as identity primary key,
  order_id bigint references orders(id) on delete cascade,
  product_id bigint references products(id),
  product_name text,
  quantity int not null default 1,
  unit_price numeric not null
);

create table if not exists order_status_history (
  id bigint generated always as identity primary key,
  order_id bigint references orders(id) on delete cascade,
  status text not null,
  changed_at timestamptz default now()
);

-- dummy data
insert into categories (name, name_en) values
  ('موبايلات', 'Phones'),
  ('لابتوبات', 'Laptops'),
  ('سماعات', 'Audio'),
  ('قطع كمبيوتر', 'PC Parts');

insert into products (name, brand, category_id, price, old_price, stock, image_url, description, featured, rating) values
  ('موبايل نوفا X5', 'NovaTech', 1, 9500, 11000, 15, 'https://picsum.photos/seed/novax5/400/300', 'موبايل ذكي بشاشة 6.5 بوصة وبطارية تدوم يومين', true, 4.5),
  ('لابتوب برو 14', 'Dell', 2, 28500, 32000, 8, 'https://picsum.photos/seed/laptop14/400/300', 'لابتوب خفيف للشغل والدراسة بمعالج قوي ورام 16 جيجا', true, 4.8),
  ('سماعة بلوتوث ايربودز برو', 'SoundMax', 3, 1450, 1800, 30, 'https://picsum.photos/seed/earbuds/400/300', 'سماعات لاسلكية بعزل ضوضاء نشط', false, 4.2),
  ('شاشة جيمنج 27 بوصة', 'ViewTech', 4, 7200, 8500, 12, 'https://picsum.photos/seed/monitor27/400/300', 'شاشة 144Hz مناسبة للألعاب والتصميم', true, 4.6),
  ('كيبورد ميكانيكل RGB', 'KeyPro', 4, 1650, 2000, 25, 'https://picsum.photos/seed/keyboard/400/300', 'كيبورد ميكانيكل بإضاءة RGB وسويتشات زرقاء', false, 4.4),
  ('رامات 16 جيجا DDR5', 'Intel', 4, 200, 200, 10, 'https://picsum.photos/seed/ram16/400/300', 'ذاكرة عشوائية DDR5 بسرعة 5600MHz', false, 5.0);

-- demo orders (dummy)
insert into orders (customer_email, customer_name, phone, address, governorate, status, total, created_at) values
  ('ziad@example.com', 'زياد وعمر', '01000000001', '6 أكتوبر', 'الجيزة', 'confirmed', 9500, now() - interval '4 days'),
  ('omnia@example.com', 'أمنية سمير', '01000000002', 'مدينة نصر', 'القاهرة', 'shipped', 1450, now() - interval '1 day');

insert into order_items (order_id, product_id, product_name, quantity, unit_price) values
  (1, 1, 'موبايل نوفا X5', 1, 9500),
  (2, 3, 'سماعة بلوتوث ايربودز برو', 1, 1450);

insert into order_status_history (order_id, status, changed_at) values
  (1, 'pending', now() - interval '4 days'),
  (1, 'confirmed', now() - interval '3 days'),
  (2, 'pending', now() - interval '1 day'),
  (2, 'confirmed', now() - interval '20 hours'),
  (2, 'shipped', now() - interval '5 hours');

-- Row Level Security
alter table categories enable row level security;
alter table products enable row level security;
alter table customers enable row level security;
alter table orders enable row level security;
alter table order_items enable row level security;
alter table order_status_history enable row level security;

-- everyone can read products and categories (the storefront is public)
create policy "public read categories" on categories for select using (true);
create policy "public read products" on products for select using (true);

-- only the admin account can change products
create policy "admin insert products" on products for insert
  with check ((auth.jwt() ->> 'email') = 'admin@novatech.store');
create policy "admin update products" on products for update
  using ((auth.jwt() ->> 'email') = 'admin@novatech.store');
create policy "admin delete products" on products for delete
  using ((auth.jwt() ->> 'email') = 'admin@novatech.store');

-- admin reads everything
create policy "admin read orders" on orders for select
  using ((auth.jwt() ->> 'email') = 'admin@novatech.store' or customer_email = (auth.jwt() ->> 'email'));
create policy "admin read items" on order_items for select
  using ((auth.jwt() ->> 'email') = 'admin@novatech.store'
         or exists (select 1 from orders o where o.id = order_id and o.customer_email = (auth.jwt() ->> 'email')));
create policy "admin read customers" on customers for select
  using ((auth.jwt() ->> 'email') = 'admin@novatech.store' or email = (auth.jwt() ->> 'email'));
create policy "admin read history" on order_status_history for select
  using ((auth.jwt() ->> 'email') = 'admin@novatech.store'
         or exists (select 1 from orders o where o.id = order_id and o.customer_email = (auth.jwt() ->> 'email')));

-- admin updates order status
create policy "admin update orders" on orders for update
  using ((auth.jwt() ->> 'email') = 'admin@novatech.store');
create policy "admin insert history" on order_status_history for insert
  with check ((auth.jwt() ->> 'email') = 'admin@novatech.store');

-- placing an order goes through one SQL function (security definer):
-- creates the customer, the order, the items and decreases the stock atomically
create or replace function place_order(
  p_email text, p_name text, p_phone text, p_address text, p_gov text,
  p_items jsonb
) returns bigint
language plpgsql security definer set search_path = public
as $$
declare
  v_order_id bigint;
  v_item jsonb;
  v_total numeric := 0;
  v_price numeric;
  v_name text;
  v_stock int;
begin
  insert into customers (email, full_name, phone)
  values (p_email, p_name, p_phone);

  insert into orders (customer_email, customer_name, phone, address, governorate, status, total)
  values (p_email, p_name, p_phone, p_address, p_gov, 'pending', 0)
  returning id into v_order_id;

  for v_item in select * from jsonb_array_elements(p_items) loop
    select price, stock, name into v_price, v_stock, v_name
      from products where id = (v_item->>'product_id')::bigint for update;
    if v_price is null then
      raise exception 'product % not found', v_item->>'product_id';
    end if;
    if v_stock < (v_item->>'quantity')::int then
      raise exception 'not enough stock for %', v_name;
    end if;
    update products set stock = stock - (v_item->>'quantity')::int
      where id = (v_item->>'product_id')::bigint;
    insert into order_items (order_id, product_id, product_name, quantity, unit_price)
    values (v_order_id, (v_item->>'product_id')::bigint, v_name,
            (v_item->>'quantity')::int, v_price);
    v_total := v_total + v_price * (v_item->>'quantity')::int;
  end loop;

  update orders set total = v_total where id = v_order_id;
  insert into order_status_history (order_id, status) values (v_order_id, 'pending');
  return v_order_id;
end;
$$;

-- allow calling the function without an account (guest checkout like the lecture demo)
grant execute on function place_order(text, text, text, text, text, jsonb) to anon, authenticated;

-- allow the storefront (anon key) to read catalog + order data
grant select on products, categories, orders, order_items, order_status_history, customers to anon, authenticated;
