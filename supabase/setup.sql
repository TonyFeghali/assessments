-- Courage to Fall assessments | Supabase setup (run once, works for every assessment)
-- Supabase > SQL Editor > New query > paste all > Run.

create table if not exists public.responses (
  id            text primary key,
  created_at    timestamptz not null default now(),
  assessment    text not null,               -- settings file name, e.g. ai-edition
  version       text,                        -- settings version at the time of answering
  event         text not null,               -- e.g. pilot-dec26, fmq-2027-01-07
  mode          text not null check (mode in ('room','pilot')),
  code          text,                        -- self-chosen retest code (pilot only)
  attempt       smallint check (attempt in (1,2)),
  age_band      text,
  repeat        boolean not null default false,   -- same phone answered twice for this event
  duration_sec  integer,
  answers       jsonb not null,              -- raw answers, 1..5, before reversing
  scores        jsonb not null,              -- dial scores, e.g. {"drive":22,"fear":17}
  result        text not null
);
create index if not exists responses_room on public.responses (assessment, event);

create table if not exists public.fit_ratings (
  response_id text not null,
  created_at  timestamptz not null default now(),
  fit         smallint not null check (fit between 1 and 5)
);

-- The public page may only ADD rows. It can never read, change or delete them.
alter table public.responses enable row level security;
alter table public.fit_ratings enable row level security;
drop policy if exists anon_insert on public.responses;
create policy anon_insert on public.responses for insert to anon with check (true);
drop policy if exists anon_insert on public.fit_ratings;
create policy anon_insert on public.fit_ratings for insert to anon with check (true);
grant insert on public.responses, public.fit_ratings to anon;

-- Big-screen tally: anonymous dots only (no answers, codes, ages or times).
create or replace view public.room_dots as
  select assessment, event, scores, result from public.responses where repeat = false;
grant select on public.room_dots to anon;

-- Flat export for analysis (one column per item). Open in Table Editor or run:
--   select * from public.export_ai_edition;  then Download CSV.
create or replace view public.export_ai_edition as
  select r.created_at, r.event, r.mode, r.code, r.attempt, r.age_band, r.repeat, r.duration_sec, r.version,
         (r.answers->>'d1')::int d1, (r.answers->>'d2')::int d2, (r.answers->>'d3')::int d3,
         (r.answers->>'d4')::int d4, (r.answers->>'d5')::int d5, (r.answers->>'d6')::int d6,
         (r.answers->>'f1')::int f1, (r.answers->>'f2')::int f2, (r.answers->>'f3')::int f3,
         (r.answers->>'f4')::int f4, (r.answers->>'f5')::int f5, (r.answers->>'f6')::int f6,
         (r.answers->>'a1')::int a1, (r.answers->>'a2')::int a2, (r.answers->>'a3')::int a3,
         (r.answers->>'a4')::int a4, (r.answers->>'a5')::int a5,
         (r.scores->>'drive')::int drive, (r.scores->>'fear')::int fear, r.result,
         (select max(f.fit) from public.fit_ratings f where f.response_id = r.id) fit
  from public.responses r where r.assessment = 'ai-edition';
revoke all on public.export_ai_edition from anon, authenticated;
