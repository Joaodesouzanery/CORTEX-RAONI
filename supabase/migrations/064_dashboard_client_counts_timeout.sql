-- dashboard_client_counts (047) não tinha SET statement_timeout e passou a
-- dar "canceling statement due to statement timeout" (57014) em produção
-- (01/12), derrubando /api/dashboard (e o Painel inteiro) com HTTP 500.
-- O JOIN varre article_client_tags × articles desde p_previous_start (60
-- dias, para o filtro "previous" do Painel) sobre TODOS os clientes — o
-- catch-up de 17/11 (1627 matérias de uma vez) e a coleta contínua desde
-- então aumentaram esse volume o bastante pra estourar o timeout padrão
-- (~8s, o tempo observado no erro).
--
-- Mesmo CREATE OR REPLACE da 050 (reaplicar função já conhecida pelo
-- PostgREST): mudar corpo/SET de uma função existente é seguro aqui — o
-- problema recorrente desta sessão foi o cache não registrar uma função
-- NOVA (062/relevant_article_ids), não recarregar uma já cadastrada; a
-- 050 já comprovou que isso funciona neste projeto.
--
-- Dois ajustes, mesmo padrão de news_hero_counts (052): teto de tempo
-- próprio (headroom real, não só "esperar mais") e um índice que apoia o
-- "não excluído" sem depender de client_id.
CREATE OR REPLACE FUNCTION dashboard_client_counts(p_start TIMESTAMPTZ, p_previous_start TIMESTAMPTZ)
RETURNS TABLE (
  client_id UUID, total BIGINT, direct BIGINT, review BIGINT, previous BIGINT,
  triaged BIGINT, qualified BIGINT, annex BIGINT, pending BIGINT
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
SET statement_timeout = '25s'
AS $$
  SELECT
    t.client_id,
    COUNT(*) FILTER (WHERE a.published_at >= p_start),
    COUNT(*) FILTER (WHERE a.published_at >= p_start AND t.cita_cliente),
    COUNT(*) FILTER (WHERE a.published_at >= p_start AND t.monitoring_status = 'revisao'),
    COUNT(*) FILTER (WHERE a.published_at >= p_previous_start AND a.published_at < p_start),
    COUNT(*) FILTER (WHERE a.published_at >= p_start AND (t.triaged_at IS NOT NULL OR t.report_role_source = 'humano')),
    COUNT(*) FILTER (WHERE a.published_at >= p_start AND t.report_role = 'evidencia' AND (
      t.report_role_source = 'humano' OR t.editorial_review_state = 'revisado'
      OR (t.verification_status = 'verificada' AND t.qa_checked_at IS NOT NULL AND t.editorial_confidence >= 0.85))),
    COUNT(*) FILTER (WHERE a.published_at >= p_start AND t.report_role IN ('contexto', 'ruido')),
    COUNT(*) FILTER (WHERE a.published_at >= p_start AND (t.report_role IS NULL OR t.editorial_review_state = 'pendente'))
  FROM article_client_tags t
  JOIN articles a ON a.id = t.article_id
  WHERE t.monitoring_status <> 'excluido' AND a.published_at >= p_previous_start
  GROUP BY t.client_id;
$$;

REVOKE ALL ON FUNCTION dashboard_client_counts(TIMESTAMPTZ, TIMESTAMPTZ) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION dashboard_client_counts(TIMESTAMPTZ, TIMESTAMPTZ) TO service_role;

-- Apoia o "não excluído" sem saber o cliente, pro JOIN preferir sondar por
-- article_id (que já tem índice-líder, 025) em vez de varrer
-- article_client_tags inteira filtrando monitoring_status.
CREATE INDEX IF NOT EXISTS article_client_tags_not_excluido_article_idx
  ON article_client_tags (article_id)
  WHERE monitoring_status <> 'excluido';

ANALYZE article_client_tags;
ANALYZE articles;

NOTIFY pgrst, 'reload schema';
