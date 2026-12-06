-- ============================================================================
-- FUTEBOL DA CRIANÇADA — CONDOMÍNIO FLOR DO ANANIN
-- Script SQL para Supabase (PostgreSQL + Perfis/Níveis de Acesso + RLS + Realtime)
-- Cole tudo no SQL Editor do seu projeto Supabase e clique em RUN.
-- ============================================================================

-- 1. TABELA DE ALUNOS
CREATE TABLE IF NOT EXISTS public.alunos (
  id TEXT PRIMARY KEY,
  nome_completo TEXT NOT NULL,
  data_nascimento TEXT NOT NULL,
  turma TEXT NOT NULL,
  bloco_apto TEXT DEFAULT '',
  escola TEXT DEFAULT '',
  serie_turno TEXT DEFAULT '',
  tamanho_camisa TEXT DEFAULT 'M',
  jogou_outra_escolinha INTEGER DEFAULT 0,
  onde_jogou TEXT DEFAULT '',
  foto_base64 TEXT,
  estilo_foto TEXT DEFAULT 'normal',
  responsavel_nome TEXT DEFAULT '',
  responsavel_parentesco TEXT DEFAULT 'Mãe',
  responsavel_parentesco_outro TEXT DEFAULT '',
  whatsapp TEXT DEFAULT '',
  outro_telefone TEXT DEFAULT '',
  endereco TEXT DEFAULT '',
  bairro TEXT DEFAULT '',
  tem_doenca INTEGER DEFAULT 0,
  qual_doenca TEXT DEFAULT '',
  tem_alergia INTEGER DEFAULT 0,
  qual_alergia TEXT DEFAULT '',
  toma_remedio INTEGER DEFAULT 0,
  qual_remedio TEXT DEFAULT '',
  tem_asma_coracao_convulsao INTEGER DEFAULT 0,
  qual_asma_coracao_convulsao TEXT DEFAULT '',
  autista_tdah_deficiencia INTEGER DEFAULT 0,
  qual_autista_tdah_deficiencia TEXT DEFAULT '',
  cuidado_especial TEXT DEFAULT '',
  tipo_sanguineo TEXT DEFAULT '',
  acompanhante_nome TEXT DEFAULT '',
  acompanhante_parentesco TEXT DEFAULT '',
  autoriza_treinos_jogos INTEGER DEFAULT 1,
  autoriza_fotos_videos INTEGER DEFAULT 1,
  emergencia_nome TEXT DEFAULT '',
  emergencia_telefone TEXT DEFAULT '',
  estrelas_carteirinha_manual INTEGER DEFAULT -1,
  ativo INTEGER DEFAULT 1,
  criado_em TEXT NOT NULL,
  responsavel_user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  autorizacao_assinada_em TEXT DEFAULT '',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Migração segura para bancos já existentes (vínculo com conta do responsável)
ALTER TABLE public.alunos
  ADD COLUMN IF NOT EXISTS responsavel_user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE public.alunos
  ADD COLUMN IF NOT EXISTS autorizacao_assinada_em TEXT DEFAULT '';

-- 2. TABELA DE ENCONTROS (AULAS / TREINOS)
CREATE TABLE IF NOT EXISTS public.encontros (
  id TEXT PRIMARY KEY,
  data TEXT NOT NULL,
  turma TEXT NOT NULL,
  monitores TEXT DEFAULT '',
  tema_pedagogico TEXT DEFAULT '',
  observacoes_gerais TEXT DEFAULT '',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. TABELA DE FREQUÊNCIAS E CARTÕES VERDES
CREATE TABLE IF NOT EXISTS public.frequencias (
  id TEXT PRIMARY KEY,
  encontro_id TEXT NOT NULL,
  aluno_id TEXT NOT NULL,
  status TEXT NOT NULL,
  cartoes_verdes INTEGER DEFAULT 0,
  observacao TEXT DEFAULT '',
  hora_entrada TEXT,
  hora_saida TEXT,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Migração segura para bancos já existentes
ALTER TABLE public.frequencias ADD COLUMN IF NOT EXISTS hora_entrada TEXT;
ALTER TABLE public.frequencias ADD COLUMN IF NOT EXISTS hora_saida TEXT;

-- 4. TABELA DO CRONOGRAMA PEDAGÓGICO ANUAL
CREATE TABLE IF NOT EXISTS public.cronograma (
  mes INTEGER PRIMARY KEY,
  nome_mes TEXT NOT NULL,
  tema_gerador TEXT NOT NULL,
  foco_educativo TEXT NOT NULL,
  dinamica_titulo TEXT NOT NULL,
  dinamica_descricao TEXT NOT NULL,
  concluido INTEGER DEFAULT 0,
  anotacoes_monitor TEXT DEFAULT '',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. TABELA DE MATERIAIS DA ESCOLA (BOLAS, COLETES, REDES, CONES)
CREATE TABLE IF NOT EXISTS public.materiais (
  id TEXT PRIMARY KEY,
  nome TEXT NOT NULL,
  categoria TEXT NOT NULL,
  quantidade_total INTEGER DEFAULT 0,
  quantidade_em_uso INTEGER DEFAULT 0,
  estado TEXT DEFAULT 'bom',
  cor_tamanho TEXT DEFAULT '',
  local_guarda TEXT DEFAULT '',
  observacao TEXT DEFAULT '',
  atualizado_em TEXT NOT NULL,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. TABELA DE CONFIGURAÇÕES COMPARTILHADAS (EX.: PRÓXIMO TREINO)
CREATE TABLE IF NOT EXISTS public.configuracoes (
  chave TEXT PRIMARY KEY,
  valor TEXT NOT NULL,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. TABELA DE PERFIS E NÍVEIS DE ACESSO (monitor | responsavel)
CREATE TABLE IF NOT EXISTS public.perfis (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT DEFAULT '',
  nome TEXT DEFAULT '',
  papel TEXT NOT NULL DEFAULT 'responsavel' CHECK (papel IN ('monitor', 'responsavel')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Promove automaticamente TODOS os usuários que já existem hoje para 'monitor'
-- (assim nenhum monitor atual perde acesso!)
INSERT INTO public.perfis (user_id, email, nome, papel)
SELECT
  id,
  COALESCE(email, ''),
  COALESCE(raw_user_meta_data->>'nome', raw_user_meta_data->>'name', ''),
  'monitor'
FROM auth.users
ON CONFLICT (user_id) DO NOTHING;

-- Função + Trigger: todo novo cadastro pelo app nasce como 'responsavel' (Portal dos Pais)
CREATE OR REPLACE FUNCTION public.handle_new_user_perfil()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.perfis (user_id, email, nome, papel)
  VALUES (
    NEW.id,
    COALESCE(NEW.email, ''),
    COALESCE(NEW.raw_user_meta_data->>'nome', NEW.raw_user_meta_data->>'name', ''),
    'responsavel'
  )
  ON CONFLICT (user_id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created_perfil ON auth.users;
CREATE TRIGGER on_auth_user_created_perfil
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user_perfil();

-- Função auxiliar segura para checar se o usuário logado é Monitor/Equipe
CREATE OR REPLACE FUNCTION public.eh_monitor()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.perfis
    WHERE user_id = auth.uid() AND papel = 'monitor'
  );
$$;

-- ============================================================================
-- SEGURANÇA (Permissões GRANT + Row Level Security por nível de acesso — LGPD)
-- ============================================================================
GRANT USAGE ON SCHEMA public TO anon;
GRANT SELECT ON public.configuracoes TO anon;
GRANT SELECT ON public.cronograma TO anon;

GRANT USAGE ON SCHEMA public TO authenticated;
GRANT EXECUTE ON FUNCTION public.eh_monitor() TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.alunos TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.encontros TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.frequencias TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.cronograma TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.materiais TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.configuracoes TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.perfis TO authenticated;

ALTER TABLE public.alunos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.encontros ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.frequencias ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cronograma ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.materiais ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.configuracoes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.perfis ENABLE ROW LEVEL SECURITY;

-- PERFIS: usuário vê o próprio perfil; monitores veem e gerenciam todos os perfis
DROP POLICY IF EXISTS "perfis_select_proprio_ou_monitor" ON public.perfis;
CREATE POLICY "perfis_select_proprio_ou_monitor" ON public.perfis
  FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.eh_monitor());

DROP POLICY IF EXISTS "perfis_insert_proprio_responsavel" ON public.perfis;
CREATE POLICY "perfis_insert_proprio_responsavel" ON public.perfis
  FOR INSERT TO authenticated
  WITH CHECK (
    (user_id = auth.uid() AND papel = 'responsavel')
    OR public.eh_monitor()
  );

DROP POLICY IF EXISTS "perfis_update_somente_monitor" ON public.perfis;
CREATE POLICY "perfis_update_somente_monitor" ON public.perfis
  FOR UPDATE TO authenticated
  USING (public.eh_monitor())
  WITH CHECK (public.eh_monitor());

-- ALUNOS: monitores têm acesso total; pais só veem/cadastram/editam OS PRÓPRIOS FILHOS
DROP POLICY IF EXISTS "monitores_alunos_all" ON public.alunos;
CREATE POLICY "monitores_alunos_all" ON public.alunos
  FOR ALL TO authenticated
  USING (public.eh_monitor())
  WITH CHECK (public.eh_monitor());

DROP POLICY IF EXISTS "responsaveis_alunos_select" ON public.alunos;
CREATE POLICY "responsaveis_alunos_select" ON public.alunos
  FOR SELECT TO authenticated
  USING (responsavel_user_id = auth.uid());

DROP POLICY IF EXISTS "responsaveis_alunos_insert" ON public.alunos;
CREATE POLICY "responsaveis_alunos_insert" ON public.alunos
  FOR INSERT TO authenticated
  WITH CHECK (responsavel_user_id = auth.uid());

DROP POLICY IF EXISTS "responsaveis_alunos_update" ON public.alunos;
CREATE POLICY "responsaveis_alunos_update" ON public.alunos
  FOR UPDATE TO authenticated
  USING (responsavel_user_id = auth.uid())
  WITH CHECK (responsavel_user_id = auth.uid());

-- ENCONTROS E FREQUÊNCIAS: monitores têm acesso total;
-- responsáveis podem ler SOMENTE a frequência dos PRÓPRIOS FILHOS (LGPD)
DROP POLICY IF EXISTS "monitores_encontros_all" ON public.encontros;
CREATE POLICY "monitores_encontros_all" ON public.encontros
  FOR ALL TO authenticated
  USING (public.eh_monitor())
  WITH CHECK (public.eh_monitor());

DROP POLICY IF EXISTS "responsaveis_encontros_select" ON public.encontros;
CREATE POLICY "responsaveis_encontros_select" ON public.encontros
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.frequencias f
      JOIN public.alunos a ON a.id = f.aluno_id
      WHERE f.encontro_id = encontros.id
        AND a.responsavel_user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "monitores_frequencias_all" ON public.frequencias;
CREATE POLICY "monitores_frequencias_all" ON public.frequencias
  FOR ALL TO authenticated
  USING (public.eh_monitor())
  WITH CHECK (public.eh_monitor());

DROP POLICY IF EXISTS "responsaveis_frequencias_select" ON public.frequencias;
CREATE POLICY "responsaveis_frequencias_select" ON public.frequencias
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.alunos a
      WHERE a.id = frequencias.aluno_id
        AND a.responsavel_user_id = auth.uid()
    )
  );

-- MATERIAIS: acesso exclusivo de Monitores
DROP POLICY IF EXISTS "monitores_materiais_all" ON public.materiais;
CREATE POLICY "monitores_materiais_all" ON public.materiais
  FOR ALL TO authenticated
  USING (public.eh_monitor())
  WITH CHECK (public.eh_monitor());

-- CRONOGRAMA E CONFIGURAÇÕES (Próximo treino):
-- monitores editam tudo; pais e página pública inicial (anon) apenas leem
DROP POLICY IF EXISTS "monitores_cronograma_all" ON public.cronograma;
CREATE POLICY "monitores_cronograma_all" ON public.cronograma
  FOR ALL TO authenticated
  USING (public.eh_monitor())
  WITH CHECK (public.eh_monitor());

DROP POLICY IF EXISTS "responsaveis_cronograma_select" ON public.cronograma;
CREATE POLICY "responsaveis_cronograma_select" ON public.cronograma
  FOR SELECT TO authenticated
  USING (true);

DROP POLICY IF EXISTS "publico_cronograma_select" ON public.cronograma;
CREATE POLICY "publico_cronograma_select" ON public.cronograma
  FOR SELECT TO anon
  USING (true);

DROP POLICY IF EXISTS "monitores_configuracoes_all" ON public.configuracoes;
CREATE POLICY "monitores_configuracoes_all" ON public.configuracoes
  FOR ALL TO authenticated
  USING (public.eh_monitor())
  WITH CHECK (public.eh_monitor());

DROP POLICY IF EXISTS "responsaveis_configuracoes_select" ON public.configuracoes;
CREATE POLICY "responsaveis_configuracoes_select" ON public.configuracoes
  FOR SELECT TO authenticated
  USING (true);

DROP POLICY IF EXISTS "publico_configuracoes_select" ON public.configuracoes;
CREATE POLICY "publico_configuracoes_select" ON public.configuracoes
  FOR SELECT TO anon
  USING (true);

-- ============================================================================
-- REALTIME (Sincronização automática em tempo real entre celulares)
-- ============================================================================
ALTER TABLE public.alunos REPLICA IDENTITY FULL;
ALTER TABLE public.encontros REPLICA IDENTITY FULL;
ALTER TABLE public.frequencias REPLICA IDENTITY FULL;
ALTER TABLE public.cronograma REPLICA IDENTITY FULL;
ALTER TABLE public.materiais REPLICA IDENTITY FULL;
ALTER TABLE public.configuracoes REPLICA IDENTITY FULL;
ALTER TABLE public.perfis REPLICA IDENTITY FULL;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime' AND tablename = 'alunos'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.alunos;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime' AND tablename = 'encontros'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.encontros;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime' AND tablename = 'frequencias'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.frequencias;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime' AND tablename = 'cronograma'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.cronograma;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime' AND tablename = 'materiais'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.materiais;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime' AND tablename = 'configuracoes'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.configuracoes;
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime' AND tablename = 'perfis'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.perfis;
  END IF;
END $$;
