create table if not exists goals (
  id text primary key,
  owner_key text not null,
  parent_id text references goals (id) on delete cascade,
  title text not null,
  notes text not null default '',
  kind text not null check (kind in ('phase', 'milestone', 'task', 'habit')),
  status text not null default 'active' check (status in ('active', 'done', 'archived')),
  sort_order int not null default 0,
  due_label text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists goals_owner_parent_idx on goals (owner_key, parent_id, sort_order);
create index if not exists goals_owner_kind_idx on goals (owner_key, kind, status);

create table if not exists checkins (
  id text primary key,
  owner_key text not null,
  goal_id text not null references goals (id) on delete cascade,
  check_date date not null,
  done boolean not null default true,
  note text not null default '',
  created_at timestamptz not null default now(),
  unique (owner_key, goal_id, check_date)
);

create index if not exists checkins_owner_date_idx on checkins (owner_key, check_date);

create table if not exists profiles (
  owner_key text primary key,
  seeded boolean not null default false,
  created_at timestamptz not null default now()
);
