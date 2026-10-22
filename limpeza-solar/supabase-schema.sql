-- =====================================================================
-- CAMEL Limpeza Solar · tabelas e permissões no Supabase
-- JÁ APLICADO no projeto huzarmypqrjfmhstjwgr em 21/10/2026 (migrations limpeza_solar_campanha e limpeza_gestor_invoker).
-- Guardado aqui como referência; só rode de novo em outro projeto.
-- =====================================================================

-- Orçamentos feitos pelos consultores
create table if not exists public.limpeza_orcamentos (
  id            uuid primary key default gen_random_uuid(),
  codigo        text unique not null,
  cliente       text not null,
  cidade        text,
  consultor     text,
  tipo          text not null check (tipo in ('residencial','comercial','solo')),
  placas        integer not null check (placas > 0),
  total         numeric(12,2) not null,
  status        text not null default 'rascunho'
                check (status in ('rascunho','enviado','negociacao','fechado','perdido')),
  entrada       jsonb not null,
  resultado     jsonb not null,
  historico     jsonb not null default '[]'::jsonb,
  criado_por    uuid default auth.uid() references auth.users(id),
  criado_em     timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);
create index if not exists limpeza_orc_status_idx on public.limpeza_orcamentos (status);
create index if not exists limpeza_orc_criado_idx on public.limpeza_orcamentos (criado_em desc);

-- Tabela de preços (uma linha só)
create table if not exists public.limpeza_config (
  id            integer primary key default 1 check (id = 1),
  dados         jsonb not null,
  atualizado_em timestamptz not null default now(),
  atualizado_por uuid default auth.uid()
);

-- Quem pode alterar preços e excluir orçamentos
create table if not exists public.limpeza_gestores (
  user_id uuid primary key references auth.users(id) on delete cascade
);

create or replace function public.limpeza_eh_gestor() returns boolean
language sql stable security invoker set search_path = public as $$
  select exists (select 1 from public.limpeza_gestores where user_id = auth.uid());
$$;

-- ---------------- Segurança (RLS) ----------------
alter table public.limpeza_orcamentos enable row level security;
alter table public.limpeza_config     enable row level security;
alter table public.limpeza_gestores   enable row level security;

drop policy if exists "orc_ler"      on public.limpeza_orcamentos;
drop policy if exists "orc_inserir"  on public.limpeza_orcamentos;
drop policy if exists "orc_alterar"  on public.limpeza_orcamentos;
drop policy if exists "orc_excluir"  on public.limpeza_orcamentos;
create policy "orc_ler"     on public.limpeza_orcamentos for select to authenticated using (true);
create policy "orc_inserir" on public.limpeza_orcamentos for insert to authenticated with check (criado_por = auth.uid());
create policy "orc_alterar" on public.limpeza_orcamentos for update to authenticated using (true) with check (true);
create policy "orc_excluir" on public.limpeza_orcamentos for delete to authenticated using (public.limpeza_eh_gestor());

drop policy if exists "cfg_ler"     on public.limpeza_config;
drop policy if exists "cfg_gravar"  on public.limpeza_config;
drop policy if exists "cfg_alterar" on public.limpeza_config;
create policy "cfg_ler"     on public.limpeza_config for select to authenticated using (true);
create policy "cfg_gravar"  on public.limpeza_config for insert to authenticated with check (public.limpeza_eh_gestor());
create policy "cfg_alterar" on public.limpeza_config for update to authenticated using (public.limpeza_eh_gestor()) with check (public.limpeza_eh_gestor());

drop policy if exists "gest_ler" on public.limpeza_gestores;
create policy "gest_ler" on public.limpeza_gestores for select to authenticated using (user_id = auth.uid());

-- Atualizações ao vivo na lista de orçamentos
do $$ begin
  alter publication supabase_realtime add table public.limpeza_orcamentos;
exception when duplicate_object then null; end $$;

-- ---------------- Gestor inicial ----------------
-- Troque o e-mail se o gestor for outra pessoa. Para mais gestores, repita a linha.
insert into public.limpeza_gestores (user_id)
select id from auth.users where email = 'ewerton.izidoro@camelsolucoesemenergia.com'
on conflict do nothing;
