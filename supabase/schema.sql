-- ============================================================
-- CONTROLE DE ROTAS E ABASTECIMENTO — Supabase (Postgres)
-- Cole no SQL Editor do seu projeto Supabase e clique em Run.
-- Rode uma vez só. Cria as tabelas, a segurança por usuário
-- (Row Level Security) e o bucket privado de fotos.
-- ============================================================

-- Extensão para gerar UUIDs
create extension if not exists "pgcrypto";

-- ---------- CONFIGURAÇÕES (1 linha por usuário) ----------
create table if not exists public.configuracoes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  motorista text default '',
  veiculo text default '',
  placa text default '',
  adiantamento numeric(12,2) not null default 0,
  whatsapp_destino text default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id)
);

-- ---------- ROTAS ----------
create table if not exists public.rotas (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  data date not null default current_date,
  origem text not null,
  destino text not null,
  odometro_inicial numeric(12,1),
  odometro_final numeric(12,1),
  km numeric(12,1) generated always as (
    case when odometro_final is not null and odometro_inicial is not null
         then odometro_final - odometro_inicial else null end
  ) stored,
  motivo text default '',
  observacao text default '',
  foto_odometro_url text default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------- ABASTECIMENTOS ----------
create table if not exists public.abastecimentos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  data date not null default current_date,
  litros numeric(12,3) not null,
  valor_litro numeric(12,3) not null,
  valor_total numeric(12,2) generated always as (round(litros * valor_litro, 2)) stored,
  posto text default '',
  odometro numeric(12,1),
  foto_cupom_url text default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Índices para o dashboard e o fechamento mensal
create index if not exists idx_rotas_user_data on public.rotas(user_id, data desc);
create index if not exists idx_abast_user_data on public.abastecimentos(user_id, data desc);

-- ---------- SEGURANÇA: Row Level Security ----------
-- Cada usuário só enxerga e só altera os próprios registros.
alter table public.configuracoes enable row level security;
alter table public.rotas enable row level security;
alter table public.abastecimentos enable row level security;

drop policy if exists "proprio usuario - configuracoes" on public.configuracoes;
create policy "proprio usuario - configuracoes" on public.configuracoes
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "proprio usuario - rotas" on public.rotas;
create policy "proprio usuario - rotas" on public.rotas
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "proprio usuario - abastecimentos" on public.abastecimentos;
create policy "proprio usuario - abastecimentos" on public.abastecimentos
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Permissão de acesso para o usuário logado. Sem isso, o app recebe
-- "permission denied" ao salvar, mesmo com login e RLS configurados.
grant usage on schema public to authenticated;
grant select, insert, update, delete on table public.rotas, public.abastecimentos, public.configuracoes to authenticated;

-- ---------- STORAGE: fotos do odômetro e do cupom ----------
-- Bucket privado; cada usuário só acessa a própria pasta.
insert into storage.buckets (id, name, public)
values ('fotos', 'fotos', false)
on conflict (id) do nothing;

drop policy if exists "fotos - ler proprias" on storage.objects;
create policy "fotos - ler proprias" on storage.objects
  for select using (bucket_id = 'fotos' and auth.uid()::text = (storage.foldername(name))[1]);

drop policy if exists "fotos - enviar proprias" on storage.objects;
create policy "fotos - enviar proprias" on storage.objects
  for insert with check (bucket_id = 'fotos' and auth.uid()::text = (storage.foldername(name))[1]);

drop policy if exists "fotos - apagar proprias" on storage.objects;
create policy "fotos - apagar proprias" on storage.objects
  for delete using (bucket_id = 'fotos' and auth.uid()::text = (storage.foldername(name))[1]);

-- Pronto! Agora copie a Project URL e a chave publicável
-- em Settings > API e preencha os placeholders no index.html.
-- Nunca use a chave secreta (service_role) no app.

-- ---------- OPCIONAL 2.0: histórico e tempo real ----------
-- O app funciona sem isto; rode para histórico preciso e atualização
-- instantânea entre aparelhos.
alter table public.rotas add column if not exists updated_at timestamptz not null default now();
alter table public.abastecimentos add column if not exists updated_at timestamptz not null default now();
alter table public.configuracoes add column if not exists updated_at timestamptz not null default now();
do $$ begin
  begin alter publication supabase_realtime add table public.rotas; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.abastecimentos; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.configuracoes; exception when duplicate_object then null; end;
end $$;
