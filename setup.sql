-- =====================================================
-- Mosaic Team Concerns Mind Map — Supabase setup
-- Run this in Supabase → SQL Editor once.
-- =====================================================

-- 1. Create the table
create table if not exists public.concerns (
  id          uuid         primary key default gen_random_uuid(),
  text        text         not null,
  tags        text[]       not null default '{}',
  priority    text         not null default 'normal' check (priority in ('high','normal')),
  cluster     text,
  author      text         not null,
  created_at  timestamptz  not null default now(),
  updated_at  timestamptz  not null default now()
);

create index if not exists concerns_created_at_idx on public.concerns (created_at);

-- 2. Enable Row Level Security and allow public read/write
--    (This is a team tool, so we open it up. Move to auth later if needed.)
alter table public.concerns enable row level security;

drop policy if exists "concerns_select_all" on public.concerns;
drop policy if exists "concerns_insert_all" on public.concerns;
drop policy if exists "concerns_update_all" on public.concerns;
drop policy if exists "concerns_delete_all" on public.concerns;

create policy "concerns_select_all" on public.concerns for select using (true);
create policy "concerns_insert_all" on public.concerns for insert with check (true);
create policy "concerns_update_all" on public.concerns for update using (true) with check (true);
create policy "concerns_delete_all" on public.concerns for delete using (true);

-- 3. Seed the 25 offsite concerns (only if table is empty)
insert into public.concerns (text, tags, priority, cluster, author)
select * from (values
  ('Pre-op "Mosaic" map is not good enough — we don''t have enough high-quality data.', array['TECH','PRODUCT'], 'high', 'map-quality', 'Offsite'),
  ('What if impedance is not enough to navigate with? What if it doesn''t work?', array['TECH'], 'high', 'impedance-viability', 'Offsite'),
  ('Real-time computational constraints if parallel / temporal windowing is required.', array['TECH'], 'high', 'realtime-latency', 'Offsite'),
  ('Can''t visualize and localize the tool tip with low enough latency in real time.', array['TECH','PRODUCT'], 'high', 'realtime-latency', 'Offsite'),
  ('CT-to-body divergence (updating the map): how much info do we need?', array['TECH'], 'high', 'map-quality', 'Offsite'),
  ('How do we process the pre-op CTA to create the pre-flight plan?', array['TECH'], 'high', 'map-quality', 'Offsite'),
  ('Can we reliably and accurately solve CT-to-body divergence with our sensor stack? Only thing we haven''t proved feasible.', array['TECH'], 'high', 'map-quality', 'Offsite'),
  ('Impedance not working as well as we hope it will.', array['TECH'], 'high', 'impedance-viability', 'Offsite'),
  ('Initialization and ease of access (UI/UX and reliability) / gauge freedoms.', array['TECH','PRODUCT'], 'high', 'ux-pcu', 'Offsite'),
  ('"Passive" PCU: degrading force feedback to the user too much.', array['TECH','PRODUCT'], 'high', 'ux-pcu', 'Offsite'),
  ('Disconnect between engineering/product dev and clinical users.', array['PRODUCT','TEAM'], 'high', 'user-understanding', 'Offsite'),
  ('Fluoroless signal processing not providing clear benefit over fluoro for navigation.', array['PRODUCT','ADOPT'], 'high', 'value-prop', 'Offsite'),
  ('Misunderstanding what interventionalists really need: data not captured, data poorly communicated, how we present vs. how the interventionalist thinks.', array['PRODUCT'], 'high', 'user-understanding', 'Offsite'),
  ('Integration of our system into the existing cath lab workflow.', array['PRODUCT','ADOPT'], 'high', 'workflow-integration', 'Offsite'),
  ('How do we integrate with IVUS? (Josh''s ultrasound problem.)', array['PRODUCT','TECH'], 'high', 'workflow-integration', 'Offsite'),
  ('Product used as a premium disposable for "hard cases" but does not achieve ubiquity.', array['ADOPT','BIZ'], 'high', 'readiness-ubiquity', 'Offsite'),
  ('Try to release product before it is ready — incomplete product solution.', array['ADOPT','BIZ'], 'high', 'readiness-ubiquity', 'Offsite'),
  ('At what point do we say we have a product worth buying? How do we know?', array['BIZ','ADOPT'], 'high', 'readiness-ubiquity', 'Offsite'),
  ('Scope creep on Perception, Phase 1.', array['BIZ','TEAM'], 'high', 'focus', 'Offsite'),
  ('Trying to do too much.', array['BIZ','TEAM'], 'high', 'focus', 'Offsite'),
  ('Siloed development across subteams creating incompatible product components.', array['TEAM','PRODUCT'], 'high', 'silos', 'Offsite'),
  ('Standards compliance/adherence: our system is complex and will need to meet several competing standards.', array['REG','TECH'], 'high', 'regulatory-path', 'Offsite'),
  ('510(k) vs. de novo eliminates product features too severely — eng-dev/cost vs. value equation doesn''t work.', array['REG','PRODUCT','BIZ'], 'high', 'regulatory-path', 'Offsite'),
  ('Tradeoffs of manufacturability and performance.', array['MFG','TECH'], 'high', 'mfg-tradeoffs', 'Offsite'),
  ('Sensor manufacture: performance metrics not captured by test fixtures or calibration; MFG process not good enough; MFG yield too low.', array['MFG','TECH'], 'high', 'mfg-tradeoffs', 'Offsite')
) as v(text, tags, priority, cluster, author)
where not exists (select 1 from public.concerns);
