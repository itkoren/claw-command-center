create table if not exists teams (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  manager_agent_id uuid,
  slack_channel_id text,
  created_at timestamptz not null default now()
);

create table if not exists agents (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  role text not null,
  team_id uuid references teams(id) on delete set null,
  manager_agent_id uuid references agents(id) on delete set null,
  status text not null default 'idle',
  model_policy jsonb not null default '{}'::jsonb,
  slack_channel_id text,
  created_at timestamptz not null default now()
);

create table if not exists tasks (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  priority int not null default 3,
  status text not null default 'queued',
  requester text,
  owner_team_id uuid references teams(id) on delete set null,
  owner_agent_id uuid references agents(id) on delete set null,
  immediate boolean not null default false,
  due_at timestamptz,
  slack_channel_id text,
  slack_thread_ts text,
  created_at timestamptz not null default now()
);

create table if not exists task_runs (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references tasks(id) on delete cascade,
  agent_id uuid references agents(id) on delete set null,
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  status text not null default 'running',
  output_summary text,
  cost_usd numeric,
  tokens_in int,
  tokens_out int,
  error text
);

create table if not exists events (
  id uuid primary key default gen_random_uuid(),
  type text not null,
  task_id uuid references tasks(id) on delete cascade,
  agent_id uuid references agents(id) on delete set null,
  payload_json jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists schedules (
  id uuid primary key default gen_random_uuid(),
  task_template_json jsonb not null,
  cron text not null,
  timezone text not null default 'UTC',
  next_run_at timestamptz,
  enabled boolean not null default true,
  created_at timestamptz not null default now()
);
