-- Schema iniziale per "Il Ricettario di Amaii"
-- Eseguire nel SQL Editor del proprio progetto Supabase.
-- Le policy isolano i dati per utente autenticato.

create table if not exists public.recipes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  description text default '',
  category text not null check (category in ('Dolci','Salati','Bevande','Snack Pokémon','Preparazioni per Pokémon')),
  difficulty text not null default 'Facile' check (difficulty in ('Facile','Media','Difficile')),
  prep_minutes integer not null default 0 check (prep_minutes >= 0),
  cook_minutes integer not null default 0 check (cook_minutes >= 0),
  servings integer not null default 1 check (servings > 0),
  instructions text default '',
  notes text default '',
  image_path text,
  is_favorite boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.ingredients (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  description text default '',
  created_at timestamptz not null default now()
);

create table if not exists public.berries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  description text default '',
  created_at timestamptz not null default now()
);

-- Ogni riga collega una ricetta a un ingrediente oppure a una bacca.
create table if not exists public.recipe_components (
  id uuid primary key default gen_random_uuid(),
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  ingredient_id uuid references public.ingredients(id) on delete restrict,
  berry_id uuid references public.berries(id) on delete restrict,
  quantity numeric(10,2),
  unit text default '',
  notes text default '',
  constraint exactly_one_component check (
    (ingredient_id is not null and berry_id is null) or
    (ingredient_id is null and berry_id is not null)
  )
);

create index if not exists recipes_user_created_idx on public.recipes(user_id, created_at desc);
create index if not exists ingredients_user_name_idx on public.ingredients(user_id, name);
create index if not exists berries_user_name_idx on public.berries(user_id, name);
create index if not exists recipe_components_recipe_idx on public.recipe_components(recipe_id);

alter table public.recipes enable row level security;
alter table public.ingredients enable row level security;
alter table public.berries enable row level security;
alter table public.recipe_components enable row level security;

drop policy if exists "Own recipes only" on public.recipes;
create policy "Own recipes only" on public.recipes
for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Own ingredients only" on public.ingredients;
create policy "Own ingredients only" on public.ingredients
for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Own berries only" on public.berries;
create policy "Own berries only" on public.berries
for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Own recipe components only" on public.recipe_components;
create policy "Own recipe components only" on public.recipe_components
for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Crea il bucket privato per le immagini. Le immagini vanno salvate
-- in una cartella il cui nome è l'UUID dell'utente autenticato.
insert into storage.buckets (id, name, public)
values ('amaii-images', 'amaii-images', false)
on conflict (id) do update set public = false;

drop policy if exists "Read own Amaii images" on storage.objects;
create policy "Read own Amaii images" on storage.objects
for select to authenticated
using (bucket_id = 'amaii-images' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Upload own Amaii images" on storage.objects;
create policy "Upload own Amaii images" on storage.objects
for insert to authenticated
with check (bucket_id = 'amaii-images' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Update own Amaii images" on storage.objects;
create policy "Update own Amaii images" on storage.objects
for update to authenticated
using (bucket_id = 'amaii-images' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'amaii-images' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Delete own Amaii images" on storage.objects;
create policy "Delete own Amaii images" on storage.objects
for delete to authenticated
using (bucket_id = 'amaii-images' and (storage.foldername(name))[1] = auth.uid()::text);
