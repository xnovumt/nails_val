-- ============================================================================
-- VAL STUDIO — Esquema Completo de Base de Datos en Supabase (PostgreSQL)
-- Opción 1: Lookbook Comprable & Configurador Visual ("Reserva por Diseño")
-- ============================================================================
-- Instrucciones:
-- 1. Abre tu proyecto en Supabase -> SQL Editor -> New Query.
-- 2. Pega y ejecuta este archivo completo.
-- 3. Crea dos buckets en Storage:
--    - "lookbook-photos" (público)
--    - "client-inspo" (privado)
-- ============================================================================

create extension if not exists "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. PERFILES (Clientas y Administradoras del Estudio)
-- ----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  whatsapp text,
  role text not null default 'client' check (role in ('client', 'admin')),
  preferred_length text default 'M' check (preferred_length in ('S', 'M', 'L')),
  preferred_shape text default 'Almendrada',
  allergies_notes text default '',
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 2. CATÁLOGO VISUAL DEL LOOKBOOK (Diseños)
-- ----------------------------------------------------------------------------
create table if not exists public.designs (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  title text not null,
  subtitle text not null,
  style_tag text not null check (style_tag in ('Minimalista', 'Coquette', 'Chrome', '3D', 'Novia', 'Cat-Eye')),
  technique text not null check (technique in ('Soft Gel', 'Rubber Base', 'Acrílico', 'Gel-X')),
  art_level int not null default 1 check (art_level between 1 and 3),
  base_duration_min int not null check (base_duration_min > 0),
  base_price_usd numeric(10, 2) not null check (base_price_usd >= 0),
  image_url text not null,
  is_featured boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 3. EXTRAS / ADD-ONS CONFIGURABLES (Motor de Reglas de Duración + Precio)
-- ----------------------------------------------------------------------------
create table if not exists public.design_addons (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,
  label text not null,
  category text not null check (category in ('length', 'prep', 'art', 'retail')),
  extra_duration_min int not null default 0,
  extra_price_usd numeric(10, 2) not null default 0,
  is_active boolean not null default true
);

-- ----------------------------------------------------------------------------
-- 4. ESPECIALISTAS (Técnicas de Uñas)
-- ----------------------------------------------------------------------------
create table if not exists public.technicians (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  specialty text not null,
  supported_styles text[] not null default '{}',
  work_start_hour int not null default 9 check (work_start_hour between 0 and 23),
  work_end_hour int not null default 19 check (work_end_hour between 1 and 24),
  rating numeric(2, 1) not null default 5.0,
  is_active boolean not null default true
);

-- ----------------------------------------------------------------------------
-- 5. CITAS / RESERVAS (Bloques de Duración Exacta)
-- ----------------------------------------------------------------------------
create table if not exists public.appointments (
  id uuid primary key default gen_random_uuid(),
  booking_code text unique not null,
  client_id uuid references public.profiles(id) on delete set null,
  client_name text not null,
  client_whatsapp text not null,
  client_notes text default '',
  design_id uuid references public.designs(id) on delete set null,
  design_title text not null,
  custom_inspo_url text,
  technician_id uuid not null references public.technicians(id) on delete restrict,
  selected_length text not null default 'M' check (selected_length in ('S', 'M', 'L')),
  has_removal boolean not null default false,
  selected_addons jsonb not null default '[]'::jsonb,
  total_duration_min int not null check (total_duration_min > 0),
  total_price_usd numeric(10, 2) not null check (total_price_usd >= 0),
  deposit_usd numeric(10, 2) not null check (deposit_usd >= 0),
  start_at timestamptz not null,
  end_at timestamptz not null,
  status text not null default 'confirmed' check (
    status in ('pending_deposit', 'confirmed', 'completed', 'cancelled')
  ),
  created_at timestamptz not null default now(),
  constraint appointments_valid_range check (end_at > start_at)
);

create index if not exists idx_appointments_tech_range
  on public.appointments (technician_id, start_at, end_at)
  where status in ('pending_deposit', 'confirmed');

-- ----------------------------------------------------------------------------
-- 6. PAGOS / SEÑAS
-- ----------------------------------------------------------------------------
create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  appointment_id uuid not null references public.appointments(id) on delete cascade,
  amount_usd numeric(10, 2) not null,
  provider text not null default 'manual_deposit',
  provider_reference text,
  status text not null default 'paid' check (status in ('pending', 'paid', 'refunded', 'failed')),
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 7. FUNCIÓN RPC ANTI-SOLAPAMIENTOS: get_available_slots
-- Calcula en PostgreSQL los horarios libres reales según la duración exacta
-- ----------------------------------------------------------------------------
create or replace function public.get_available_slots(
  p_date date,
  p_duration_min int,
  p_technician_id uuid default null,
  p_style_tag text default null
)
returns table (
  technician_id uuid,
  technician_name text,
  slot_start timestamptz,
  slot_end timestamptz
)
language plpgsql
security definer
as $$
declare
  v_tech record;
  v_cursor timestamptz;
  v_day_end timestamptz;
  v_slot_end timestamptz;
  v_conflict boolean;
begin
  for v_tech in
    select t.*
    from public.technicians t
    where t.is_active = true
      and (p_technician_id is null or t.id = p_technician_id)
      and (p_style_tag is null or p_style_tag = any(t.supported_styles))
  loop
    v_cursor := (p_date::timestamp + make_interval(hours => v_tech.work_start_hour)) at time zone 'UTC';
    v_day_end := (p_date::timestamp + make_interval(hours => v_tech.work_end_hour)) at time zone 'UTC';

    while (v_cursor + make_interval(mins => p_duration_min)) <= v_day_end loop
      v_slot_end := v_cursor + make_interval(mins => p_duration_min);

      select exists (
        select 1
        from public.appointments a
        where a.technician_id = v_tech.id
          and a.status in ('pending_deposit', 'confirmed')
          and a.start_at < v_slot_end
          and a.end_at > v_cursor
      ) into v_conflict;

      if not v_conflict then
        technician_id := v_tech.id;
        technician_name := v_tech.name;
        slot_start := v_cursor;
        slot_end := v_slot_end;
        return next;
      end if;

      v_cursor := v_cursor + interval '30 minutes';
    end loop;
  end loop;
end;
$$;

-- ----------------------------------------------------------------------------
-- 8. ROW LEVEL SECURITY (RLS)
-- ----------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.designs enable row level security;
alter table public.design_addons enable row level security;
alter table public.technicians enable row level security;
alter table public.appointments enable row level security;
alter table public.payments enable row level security;

-- Lectura pública del catálogo, extras y especialistas activos
create policy "Public read active designs"
  on public.designs for select using (is_active = true);

create policy "Public read active addons"
  on public.design_addons for select using (is_active = true);

create policy "Public read active technicians"
  on public.technicians for select using (is_active = true);

-- Perfiles: cada usuario gestiona el suyo
create policy "Users manage own profile"
  on public.profiles for all
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Citas: lectura y creación para clientas (o reserva rápida) y gestión total para admin
create policy "Clients can create appointments"
  on public.appointments for insert
  with check (true);

create policy "Clients read own appointments"
  on public.appointments for select
  using (
    auth.uid() = client_id
    or exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

create policy "Admins manage all appointments"
  on public.appointments for update
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

create policy "Admins manage designs"
  on public.designs for all
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

-- ----------------------------------------------------------------------------
-- 9. DATOS INICIALES (SEED) — VAL STUDIO (Precios reales mercado Colombia COP)
-- ----------------------------------------------------------------------------
insert into public.designs (slug, title, subtitle, style_tag, technique, art_level, base_duration_min, base_price_usd, image_url, is_featured)
values
  ('glazed-pearl', 'Glazed Donut Pearl', 'Acabado perla translúcido efecto espejo suave sobre base lechosa.', 'Minimalista', 'Soft Gel', 2, 75, 105000, 'assets/images/glazed_pearl.jpg', true),
  ('micro-french-coquette', 'Micro French Coquette', 'Francesa ultrafina con detalle de micro-perla en dedo anular.', 'Coquette', 'Rubber Base', 1, 65, 75000, 'assets/images/micro_french.jpg', false),
  ('blush-aura-chrome', 'Blush Aura Chrome', 'Difuminado aura rosa empolvado sellado con polvo chrome espejo.', 'Chrome', 'Soft Gel', 2, 85, 120000, 'assets/images/blush_aura.jpg', false),
  ('sculpted-3d-gold', 'Sculpted 3D & Gold Leaf', 'Relieve cristalino 3D esculpido a mano con hoja de oro 24k.', '3D', 'Gel-X', 3, 105, 155000, 'assets/images/sculpted_3d.jpg', false),
  ('bridal-milk-bath', 'Bridal Milk Bath', 'Efecto baño de leche con flores secas encapsuladas para eventos.', 'Novia', 'Soft Gel', 2, 90, 130000, 'assets/images/bridal_milk.jpg', false),
  ('velvet-cat-eye', 'Velvet Cat-Eye Rose', 'Efecto magnético aterciopelado champagne rose con brillo 360°.', 'Cat-Eye', 'Rubber Base', 2, 75, 88000, 'assets/images/velvet_cat_eye.jpg', false)
on conflict (slug) do nothing;

insert into public.design_addons (code, label, category, extra_duration_min, extra_price_usd)
values
  ('length_s', 'Largo S', 'length', 0, 0),
  ('length_m', 'Largo M', 'length', 10, 15000),
  ('length_l', 'Largo L', 'length', 25, 30000),
  ('removal', 'Retiro previo', 'prep', 20, 20000),
  ('chrome', 'Efecto Chrome', 'art', 15, 18000),
  ('accent_3d', 'Acento 3D', 'art', 20, 25000),
  ('encapsulated', 'Encapsulado', 'art', 15, 22000),
  ('cuticle_oil', 'Aceite de Cutícula (Llevar)', 'retail', 0, 24000)
on conflict (code) do nothing;

insert into public.technicians (name, specialty, supported_styles, work_start_hour, work_end_hour, rating)
values
  ('Valentina R.', 'Directora · Soft Gel & Editorial 3D', array['Minimalista','Coquette','Chrome','3D','Novia','Cat-Eye'], 9, 19, 5.0),
  ('Camila M.', 'Especialista · Chrome & Cat-Eye', array['Minimalista','Chrome','Cat-Eye','Coquette'], 10, 20, 4.9),
  ('Sofía L.', 'Especialista · Novias & Rubber Base', array['Minimalista','Coquette','Novia'], 9, 18, 4.9);
