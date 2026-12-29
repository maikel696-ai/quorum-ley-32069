-- ============================================================================
-- QUORUM (Ley N.° 32069) — Configuración de Base de Datos en Supabase (Plan Gratis)
-- Instrucciones: Copia todo este archivo, pégalo en Supabase -> SQL Editor -> Run
-- ============================================================================

-- 1. Tabla de Expedientes / Procesos Individuales
create table if not exists public.quorum_expedientes (
  id text primary key,
  user_id uuid references auth.users(id) on delete cascade default auth.uid(),
  name text not null,
  tipo text not null default 'Servicios',
  monto numeric not null default 0,
  organo text not null default 'Oficial de Compra (DEC)',
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- 2. Tabla de Biblioteca de Referencias
create table if not exists public.quorum_referencias (
  id text primary key,
  user_id uuid references auth.users(id) on delete cascade default auth.uid(),
  title text not null,
  cat text not null default 'Otro',
  filename text default '',
  content text default '',
  created_at timestamptz not null default now()
);

-- 3. Tabla de Novedades / Normas personalizadas (El Peruano / MEF / OECE)
create table if not exists public.quorum_normas (
  id text primary key,
  user_id uuid references auth.users(id) on delete cascade default auth.uid(),
  title text not null,
  date text not null,
  cat text not null default 'El Peruano / OECE',
  url text default '',
  summary text not null,
  created_at timestamptz not null default now()
);

-- 4. Activar Seguridad por Fila (RLS): solo usuarios con sesión iniciada acceden
alter table public.quorum_expedientes enable row level security;
alter table public.quorum_referencias enable row level security;
alter table public.quorum_normas enable row level security;

-- Políticas para que el equipo autenticado pueda ver y trabajar los expedientes compartidos
-- (Si prefieres que cada usuario vea SOLO lo suyo, cambia "true" por "auth.uid() = user_id")
drop policy if exists "Equipo autenticado expedientes" on public.quorum_expedientes;
create policy "Equipo autenticado expedientes"
  on public.quorum_expedientes for all
  to authenticated
  using (true)
  with check (true);

drop policy if exists "Equipo autenticado referencias" on public.quorum_referencias;
create policy "Equipo autenticado referencias"
  on public.quorum_referencias for all
  to authenticated
  using (true)
  with check (true);

drop policy if exists "Equipo autenticado normas" on public.quorum_normas;
create policy "Equipo autenticado normas"
  on public.quorum_normas for all
  to authenticated
  using (true)
  with check (true);
