-- Heaven Memorial — Initial Schema
-- Run this in your Supabase SQL editor

-- ═══════════════════════════════════════════════════
-- 1. EXTENSIONS
-- ═══════════════════════════════════════════════════
create extension if not exists "uuid-ossp";

-- ═══════════════════════════════════════════════════
-- 2. TABLES
-- ═══════════════════════════════════════════════════

-- profiles
create table if not exists public.profiles (
  id            uuid primary key references auth.users(id) on delete cascade,
  email         text not null,
  full_name     text,
  avatar_url    text,
  loss_type     text,
  days_since_loss integer default 0,
  is_premium    boolean not null default false,
  onboarding_completed boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

-- journals
create table if not exists public.journals (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid not null references public.profiles(id) on delete cascade,
  content     text not null,
  mood_score  smallint check (mood_score between 1 and 5),
  tags        text[] not null default '{}',
  image_urls  text[] not null default '{}',
  audio_url   text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz
);
create index if not exists journals_user_id_idx on public.journals(user_id);
create index if not exists journals_created_at_idx on public.journals(created_at desc);

-- moods
create table if not exists public.moods (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid not null references public.profiles(id) on delete cascade,
  mood_score  smallint not null check (mood_score between 1 and 5),
  note        text,
  recorded_at timestamptz not null default now()
);
create index if not exists moods_user_id_idx on public.moods(user_id);
create index if not exists moods_recorded_at_idx on public.moods(recorded_at desc);

-- tasks
create table if not exists public.tasks (
  id           uuid primary key default uuid_generate_v4(),
  user_id      uuid not null references public.profiles(id) on delete cascade,
  title        text not null,
  category     text,
  priority     text not null default 'medium' check (priority in ('low','medium','high')),
  is_completed boolean not null default false,
  due_date     timestamptz,
  created_at   timestamptz not null default now()
);
create index if not exists tasks_user_id_idx on public.tasks(user_id);

-- documents
create table if not exists public.documents (
  id           uuid primary key default uuid_generate_v4(),
  user_id      uuid not null references public.profiles(id) on delete cascade,
  file_name    text not null,
  file_path    text not null,
  category     text,
  file_size    bigint,
  mime_type    text,
  is_encrypted boolean not null default true,
  created_at   timestamptz not null default now()
);
create index if not exists documents_user_id_idx on public.documents(user_id);

-- audios (admin-managed content)
create table if not exists public.audios (
  id               uuid primary key default uuid_generate_v4(),
  title            text not null,
  description      text,
  duration_seconds integer,
  audio_url        text not null,
  cover_url        text,
  category         text,
  is_premium       boolean not null default false,
  order_index      integer default 0,
  created_at       timestamptz not null default now()
);

-- ═══════════════════════════════════════════════════
-- 3. AUTO-CREATE PROFILE ON SIGN UP
-- ═══════════════════════════════════════════════════
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer as $$
begin
  insert into public.profiles (id, email, full_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1))
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ═══════════════════════════════════════════════════
-- 4. UPDATED_AT TRIGGER
-- ═══════════════════════════════════════════════════
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_updated_at
  before update on public.profiles
  for each row execute procedure public.set_updated_at();

create trigger journals_updated_at
  before update on public.journals
  for each row execute procedure public.set_updated_at();

-- ═══════════════════════════════════════════════════
-- 5. ROW LEVEL SECURITY
-- ═══════════════════════════════════════════════════
alter table public.profiles enable row level security;
alter table public.journals enable row level security;
alter table public.moods enable row level security;
alter table public.tasks enable row level security;
alter table public.documents enable row level security;
alter table public.audios enable row level security;

-- profiles: users can read/update own row
create policy "profiles_select_own" on public.profiles
  for select using (auth.uid() = id);
create policy "profiles_update_own" on public.profiles
  for update using (auth.uid() = id);

-- journals
create policy "journals_select_own" on public.journals
  for select using (auth.uid() = user_id);
create policy "journals_insert_own" on public.journals
  for insert with check (auth.uid() = user_id);
create policy "journals_update_own" on public.journals
  for update using (auth.uid() = user_id);
create policy "journals_delete_own" on public.journals
  for delete using (auth.uid() = user_id);

-- moods
create policy "moods_select_own" on public.moods
  for select using (auth.uid() = user_id);
create policy "moods_insert_own" on public.moods
  for insert with check (auth.uid() = user_id);

-- tasks
create policy "tasks_select_own" on public.tasks
  for select using (auth.uid() = user_id);
create policy "tasks_insert_own" on public.tasks
  for insert with check (auth.uid() = user_id);
create policy "tasks_update_own" on public.tasks
  for update using (auth.uid() = user_id);
create policy "tasks_delete_own" on public.tasks
  for delete using (auth.uid() = user_id);

-- documents
create policy "documents_select_own" on public.documents
  for select using (auth.uid() = user_id);
create policy "documents_insert_own" on public.documents
  for insert with check (auth.uid() = user_id);
create policy "documents_delete_own" on public.documents
  for delete using (auth.uid() = user_id);

-- audios: anyone can read (premium filtering in app layer)
create policy "audios_select_all" on public.audios
  for select using (true);

-- ═══════════════════════════════════════════════════
-- 6. STORAGE BUCKETS
-- ═══════════════════════════════════════════════════
insert into storage.buckets (id, name, public)
values
  ('documents', 'documents', false),
  ('journal-images', 'journal-images', false),
  ('audio-files', 'audio-files', true),
  ('avatars', 'avatars', true)
on conflict (id) do nothing;

-- Storage RLS: users can manage their own files
create policy "documents_user_access" on storage.objects
  for all using (
    bucket_id = 'documents' and
    auth.uid()::text = (storage.foldername(name))[1]
  );

create policy "journal_images_user_access" on storage.objects
  for all using (
    bucket_id = 'journal-images' and
    auth.uid()::text = (storage.foldername(name))[1]
  );

create policy "avatars_user_access" on storage.objects
  for all using (
    bucket_id = 'avatars' and
    auth.uid()::text = (storage.foldername(name))[1]
  );

create policy "audio_public_read" on storage.objects
  for select using (bucket_id = 'audio-files');
