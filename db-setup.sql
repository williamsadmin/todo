-- To Do tables.
--
-- These live in the same Supabase project as Keeper and Fuel (one login for
-- all of them), prefixed todo_ so they sit apart from the other apps' tables.
-- Every row belongs to the user who created it, and row level security means
-- nobody can see or change anyone else's rows. Safe to run more than once.

-- Categories you make yourself, e.g. Truck, Farm, House, Shopping.
create table if not exists todo_categories (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  colour text not null default '#A78BFA',
  created_at timestamptz not null default now()
);

-- One row per task. priority is what you set (0 = whenever, 5 = ASAP); the
-- app raises it as the deadline gets closer, using todo_settings. Deleting a
-- category leaves its tasks in place with no category.
create table if not exists todo_items (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  category_id uuid references todo_categories(id) on delete set null,
  title text not null,
  notes text,
  priority smallint not null default 0 check (priority between 0 and 5),
  deadline date,
  done boolean not null default false,
  done_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists todo_items_owner_done_idx on todo_items (owner_id, done);

-- How many days before a deadline a task moves up to each level.
-- Null switches that level off.
create table if not exists todo_settings (
  owner_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  days_to_5 smallint default 2,
  days_to_4 smallint default 4,
  days_to_3 smallint default 6,
  days_to_2 smallint default 8,
  days_to_1 smallint default 10,
  updated_at timestamptz not null default now()
);

alter table todo_categories enable row level security;
alter table todo_items enable row level security;
alter table todo_settings enable row level security;

drop policy if exists "todo_categories own rows" on todo_categories;
create policy "todo_categories own rows" on todo_categories for all
  using (owner_id = auth.uid())
  with check (owner_id = auth.uid());

drop policy if exists "todo_items own rows" on todo_items;
create policy "todo_items own rows" on todo_items for all
  using (owner_id = auth.uid())
  with check (
    owner_id = auth.uid()
    and (category_id is null or exists (select 1 from todo_categories c where c.id = category_id and c.owner_id = auth.uid()))
  );

drop policy if exists "todo_settings own rows" on todo_settings;
create policy "todo_settings own rows" on todo_settings for all
  using (owner_id = auth.uid())
  with check (owner_id = auth.uid());

-- An optional time on the deadline, and when the calendar feed starts
-- showing a task (from then until the deadline).
alter table todo_items add column if not exists deadline_time time;
alter table todo_items add column if not exists cal_from date;
alter table todo_items add column if not exists cal_from_time time;

notify pgrst, 'reload schema';

-- Repeating tasks: every repeat_every days/weeks/months/years from the
-- deadline. Ticking one off creates the next with the next deadline.
alter table todo_items add column if not exists repeat_unit text check (repeat_unit in ('day', 'week', 'month', 'year'));
alter table todo_items add column if not exists repeat_every smallint check (repeat_every between 1 and 365);

-- An optional time on the deadline, and when the calendar feed starts
-- showing a task (from then until the deadline).
alter table todo_items add column if not exists deadline_time time;
alter table todo_items add column if not exists cal_from date;
alter table todo_items add column if not exists cal_from_time time;

notify pgrst, 'reload schema';
