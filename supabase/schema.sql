-- Esquema inicial. Ejecuta en Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null check (char_length(username) between 1 and 24),
  created_at timestamptz not null default now()
);

create table if not exists public.calendars (
  id uuid primary key default gen_random_uuid(),
  title text not null default 'Nuestro diciembre',
  owner_id uuid not null references auth.users(id) on delete cascade,
  invite_code text unique not null default upper(substr(encode(gen_random_bytes(8),'hex'),1,10)),
  year integer not null default extract(year from now())::integer,
  created_at timestamptz not null default now()
);

create table if not exists public.calendar_members (
  calendar_id uuid references public.calendars(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('owner','member')),
  joined_at timestamptz not null default now(),
  primary key(calendar_id,user_id)
);

create table if not exists public.days (
  id uuid primary key default gen_random_uuid(),
  calendar_id uuid not null references public.calendars(id) on delete cascade,
  day_number integer not null check (day_number between 1 and 31),
  title text not null default 'Una sorpresa te espera',
  content text,
  unlock_at timestamptz,
  created_at timestamptz not null default now(),
  unique(calendar_id,day_number)
);

create table if not exists public.challenges (
  id uuid primary key default gen_random_uuid(),
  calendar_id uuid not null references public.calendars(id) on delete cascade,
  day_id uuid references public.days(id) on delete set null,
  creator_id uuid not null references auth.users(id),
  assigned_to uuid references auth.users(id),
  title text not null,
  instructions text not null,
  due_at timestamptz not null,
  status text not null default 'pending' check (status in ('pending','completed','expired','late')),
  completed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.penalties (
  id uuid primary key default gen_random_uuid(),
  challenge_id uuid not null unique references public.challenges(id) on delete cascade,
  chosen_by uuid not null references auth.users(id),
  assigned_to uuid not null references auth.users(id),
  title text not null,
  instructions text not null,
  due_at timestamptz,
  status text not null default 'pending' check (status in ('pending','completed')),
  created_at timestamptz not null default now()
);

create table if not exists public.memories (
  id uuid primary key default gen_random_uuid(),
  calendar_id uuid not null references public.calendars(id) on delete cascade,
  author_id uuid not null references auth.users(id),
  day_number integer check (day_number between 1 and 31),
  body text,
  media_path text,
  created_at timestamptz not null default now()
);

create table if not exists public.timeline_events (
  id uuid primary key default gen_random_uuid(),
  calendar_id uuid not null references public.calendars(id) on delete cascade,
  author_id uuid not null references auth.users(id),
  title text not null,
  description text,
  event_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

-- RLS: solo miembros de un calendario pueden acceder a sus datos.
alter table public.profiles enable row level security;
alter table public.calendars enable row level security;
alter table public.calendar_members enable row level security;
alter table public.days enable row level security;
alter table public.challenges enable row level security;
alter table public.penalties enable row level security;
alter table public.memories enable row level security;
alter table public.timeline_events enable row level security;

create policy "profile read own" on public.profiles for select using (id = auth.uid());
create policy "profile insert own" on public.profiles for insert with check (id = auth.uid());
create policy "profile update own" on public.profiles for update using (id = auth.uid()) with check (id = auth.uid());

create policy "calendar members read" on public.calendars for select
using (exists(select 1 from public.calendar_members m where m.calendar_id=id and m.user_id=auth.uid()));
create policy "calendar owner create" on public.calendars for insert with check (owner_id=auth.uid());
create policy "calendar owner update" on public.calendars for update using (owner_id=auth.uid());

create policy "members read memberships" on public.calendar_members for select
using (user_id=auth.uid() or exists(select 1 from public.calendar_members m where m.calendar_id=calendar_id and m.user_id=auth.uid()));
create policy "owner add members" on public.calendar_members for insert
with check (exists(select 1 from public.calendars c where c.id=calendar_id and c.owner_id=auth.uid()) or user_id=auth.uid());

create policy "days member read" on public.days for select
using (exists(select 1 from public.calendar_members m where m.calendar_id=days.calendar_id and m.user_id=auth.uid()));
create policy "days member write" on public.days for all
using (exists(select 1 from public.calendar_members m where m.calendar_id=days.calendar_id and m.user_id=auth.uid()))
with check (exists(select 1 from public.calendar_members m where m.calendar_id=days.calendar_id and m.user_id=auth.uid()));

create policy "challenges member read" on public.challenges for select
using (exists(select 1 from public.calendar_members m where m.calendar_id=challenges.calendar_id and m.user_id=auth.uid()));
create policy "challenge creator insert" on public.challenges for insert
with check (creator_id=auth.uid() and exists(select 1 from public.calendar_members m where m.calendar_id=challenges.calendar_id and m.user_id=auth.uid()));
create policy "challenge creator update" on public.challenges for update
using (creator_id=auth.uid()) with check (creator_id=auth.uid());

create policy "penalties member read" on public.penalties for select
using (exists(select 1 from public.challenges c join public.calendar_members m on m.calendar_id=c.calendar_id where c.id=penalties.challenge_id and m.user_id=auth.uid()));
create policy "penalty chooser insert" on public.penalties for insert with check (chosen_by=auth.uid());
create policy "penalty assigned update" on public.penalties for update using (assigned_to=auth.uid());

create policy "memories member read" on public.memories for select
using (exists(select 1 from public.calendar_members m where m.calendar_id=memories.calendar_id and m.user_id=auth.uid()));
create policy "memories author insert" on public.memories for insert
with check (author_id=auth.uid() and exists(select 1 from public.calendar_members m where m.calendar_id=memories.calendar_id and m.user_id=auth.uid()));
create policy "memories author update" on public.memories for update using (author_id=auth.uid());

create policy "timeline member read" on public.timeline_events for select
using (exists(select 1 from public.calendar_members m where m.calendar_id=timeline_events.calendar_id and m.user_id=auth.uid()));
create policy "timeline author insert" on public.timeline_events for insert
with check (author_id=auth.uid() and exists(select 1 from public.calendar_members m where m.calendar_id=timeline_events.calendar_id and m.user_id=auth.uid()));

-- NOTA: para producción, la unión por invite_code debe pasar por una función RPC
-- que valide el código de forma segura y agregue el usuario como miembro.
-- No expongas service_role keys en el navegador.
