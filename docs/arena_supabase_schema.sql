-- ============================================================================
-- ARENA — Prof. Fábio Peixoto (Jiu-Jitsu & Funcional)
-- Tabelas do módulo Arena no MESMO projeto Supabase da escolinha.
-- Cole no SQL Editor do Supabase e clique em RUN (pode rodar mais de uma vez).
-- Não altera nenhuma tabela da escolinha de futebol.
-- ============================================================================

-- 1. EQUIPE DA ARENA (quem pode entrar no painel do professor)
CREATE TABLE IF NOT EXISTS public.arena_equipe (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  nome TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. REGISTROS (alunos, turmas, aulas, graduações, mensalidades, interessados, config)
--    Um formato só para tudo: { id, tipo, dados(jsonb), excluido, atualizado_em }
CREATE TABLE IF NOT EXISTS public.arena_registros (
  id TEXT PRIMARY KEY,
  tipo TEXT NOT NULL CHECK (tipo IN
    ('aluno', 'turma', 'aula', 'graduacao', 'mensalidade', 'lead', 'config', 'depoimento')),
  dados JSONB NOT NULL DEFAULT '{}'::jsonb,
  excluido BOOLEAN NOT NULL DEFAULT FALSE,
  atualizado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Atualização (v2): permite o tipo 'depoimento' em bancos criados antes
ALTER TABLE public.arena_registros DROP CONSTRAINT IF EXISTS arena_registros_tipo_check;
ALTER TABLE public.arena_registros ADD CONSTRAINT arena_registros_tipo_check CHECK (tipo IN
  ('aluno', 'turma', 'aula', 'graduacao', 'mensalidade', 'lead', 'config', 'depoimento'));

CREATE INDEX IF NOT EXISTS arena_registros_tipo_idx ON public.arena_registros (tipo);

-- 3. FUNÇÃO: o usuário logado é da equipe?
CREATE OR REPLACE FUNCTION public.arena_eh_equipe()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (SELECT 1 FROM public.arena_equipe WHERE user_id = auth.uid());
$$;

-- 4. SEGURANÇA (RLS)
ALTER TABLE public.arena_equipe ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.arena_registros ENABLE ROW LEVEL SECURITY;

-- Cada pessoa só consegue ver a própria linha na equipe (para o app checar acesso)
DROP POLICY IF EXISTS arena_equipe_ve_a_si ON public.arena_equipe;
CREATE POLICY arena_equipe_ve_a_si ON public.arena_equipe
  FOR SELECT TO authenticated
  USING (user_id = auth.uid());

-- Equipe: acesso total aos registros
DROP POLICY IF EXISTS arena_equipe_tudo ON public.arena_registros;
CREATE POLICY arena_equipe_tudo ON public.arena_registros
  FOR ALL TO authenticated
  USING (public.arena_eh_equipe())
  WITH CHECK (public.arena_eh_equipe());

-- Público (site): lê só a grade de turmas, as configurações (preços, contato)
-- e os depoimentos que o professor marcou como publicados
DROP POLICY IF EXISTS arena_publico_le ON public.arena_registros;
CREATE POLICY arena_publico_le ON public.arena_registros
  FOR SELECT TO anon, authenticated
  USING (
    excluido = FALSE AND (
      tipo IN ('turma', 'config')
      OR (tipo = 'depoimento' AND COALESCE((dados->>'publicado')::boolean, FALSE))
    )
  );

-- Público (site): pode APENAS criar pedido de aula experimental
DROP POLICY IF EXISTS arena_publico_cria_lead ON public.arena_registros;
CREATE POLICY arena_publico_cria_lead ON public.arena_registros
  FOR INSERT TO anon, authenticated
  WITH CHECK (tipo = 'lead' AND excluido = FALSE);

-- 4b. PERMISSÕES DE TABELA (GRANT)
-- Sem isto, o site recebe 401 (Unauthorized) ao ler turmas e ao enviar o
-- pedido de aula experimental. O RLS acima continua limitando o que cada
-- papel vê/faz: o público só lê turma/config/depoimento publicado e só cria lead.
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT, INSERT ON public.arena_registros TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.arena_registros TO authenticated;
GRANT SELECT ON public.arena_equipe TO authenticated;
GRANT EXECUTE ON FUNCTION public.arena_eh_equipe() TO anon, authenticated;

-- 5. LIBERAR O PROFESSOR
-- a) Crie o usuário em Authentication → Users → Add user (marque Auto Confirm).
-- b) Troque o e-mail abaixo e rode:
-- INSERT INTO public.arena_equipe (user_id, nome)
-- SELECT id, 'Prof. Fábio Peixoto' FROM auth.users WHERE email = 'email-do-fabio@exemplo.com'
-- ON CONFLICT (user_id) DO NOTHING;
