-- 066: corrige furo de cobertura da Tecto Data Centers (cliente onboarded na
-- 065, 29/12/2026).
--
-- Evidência concreta (pesquisa web + auditoria das 202 linhas do CSV que o
-- dono já exportou): a imprensa especializada brasileira (Teletime,
-- Convergência Digital, DataCenterDynamics BR, O Povo) escreve o nome da
-- empresa overwhelmingly como "Tecto" NU, não "Tecto Data Centers"/"Tecto
-- Data Center" por extenso — ex.: "Tecto da V.tal investe R$200 milhões em
-- novo data center em Porto Alegre" (Convergência Digital), "V.tal conclui
-- interconexão de data centers da Tecto em Fortaleza" (O Povo, 16/12/2026,
-- ausente do CSV — nem chegou a ser coletada). A regra "direta" da 065 só
-- casa a frase completa (decisão deliberada, por causa do risco de "tecto"
-- = teto/teto orçamental em PT-PT) — então nenhuma das 202 linhas do CSV
-- de Tecto tem `cita_cliente=true`: tudo cai no tema genérico "setor de
-- data centers no Brasil", indistinguível do ruído setorial.
--
-- Duas causas, duas camadas, mesmo sintoma:
--  1) Regra: nenhuma das regras setoriais da 065 testa "Tecto" nu + nome da
--     controladora V.tal — só nu + cidade/MW/investimento (grupo 2 da regra
--     2). Artigo que só diz "Tecto"+"V.tal" sem citar cidade cai fora.
--  2) Fonte: o feed temático "Google News — Data Centers e Infraestrutura
--     Digital" da 065 já busca "V.tal" OR "data center" — deveria ter
--     pegado o artigo do O Povo. Não pegou porque Google News RSS só expõe
--     uma janela rolante de itens recentes, e esse feed é muito largo
--     (pega todo data center do Brasil); com a coleta automática desligada
--     (decisão do dono, 08/12, por causa da pausa da Vercel) e só manual
--     agora, o item pode ter saído da janela antes da próxima coleta. Não
--     tem como uma regra de banco corrigir isso sozinha — por isso o novo
--     feed abaixo é mais ESTREITO (só "Tecto"+"V.tal"), não mais ruidoso:
--     uma janela rolante curta cheia de ruído genérico perde item específico
--     mais fácil que uma janela igualmente curta só com achados relevantes.
--
-- "Tecto" nu continua de fora da regra DIRETA (peso 8, confirmado
-- automático) — risco lexical inalterado, ver nota da 065. Esta regra é
-- setorial, peso 4 (candidato, nunca confirmado sozinha): exige "Tecto" E
-- um termo de contexto (V.tal, data center, cidade/código de unidade,
-- MW). Idempotente, mesmo padrão da 065/034.

INSERT INTO sources (name, url, type, active, is_general, priority, categoria, access_mode) VALUES
  (
    'Google News — Tecto (nome nu) + V.tal',
    'https://news.google.com/rss/search?q=%22Tecto%22%20%22V.tal%22&hl=pt-BR&gl=BR&ceid=BR%3Apt-419',
    'rss', true, false, 95, 'imprensa', 'publico'
  )
ON CONFLICT (url) DO UPDATE SET
  name = EXCLUDED.name, type = EXCLUDED.type, active = TRUE,
  is_general = EXCLUDED.is_general, priority = EXCLUDED.priority,
  categoria = EXCLUDED.categoria, access_mode = EXCLUDED.access_mode;

UPDATE clients SET
  feed_names = ARRAY(SELECT DISTINCT x FROM unnest(
    COALESCE(feed_names, ARRAY[]::TEXT[]) ||
    ARRAY['Google News — Tecto (nome nu) + V.tal']) AS x)
WHERE name = 'Tecto Data Centers';

INSERT INTO client_sources (client_id, source_id, priority, is_thematic)
SELECT c.id, s.id, COALESCE(s.priority, 50), TRUE
FROM clients c
CROSS JOIN LATERAL unnest(COALESCE(c.feed_names, ARRAY[]::TEXT[])) AS f(name)
JOIN sources s ON s.name = f.name
WHERE c.name = 'Tecto Data Centers'
ON CONFLICT (client_id, source_id) DO UPDATE
  SET is_thematic = TRUE, priority = EXCLUDED.priority;

INSERT INTO client_relevance_rules
  (client_id, label, match_type, required_groups, excluded_terms, weight, version)
SELECT id, seed.label, seed.match_type, seed.required_groups::JSONB, seed.excluded_terms::TEXT[],
       seed.weight, 1
FROM clients
CROSS JOIN (VALUES
  (
    '"Tecto" nu com contexto de data center/V.tal', 'setorial',
    '[["Tecto"],
      ["V.tal","data center","data centers","hyperscale","Fortaleza","Recife","Santana de Parnaíba","Porto Alegre","Barranquilla","Belém","Jaguariúna","TFOR","TPOA","TGRU","TREC","megawatt","interconexão","AI Grid","AI Factory"]]',
    '{}', 4
  )
) AS seed(label, match_type, required_groups, excluded_terms, weight)
WHERE clients.name = 'Tecto Data Centers'
ON CONFLICT (client_id, label) DO UPDATE SET
  match_type = EXCLUDED.match_type,
  required_groups = EXCLUDED.required_groups,
  excluded_terms = EXCLUDED.excluded_terms,
  weight = EXCLUDED.weight,
  version = EXCLUDED.version,
  active = TRUE,
  updated_at = NOW();

DO $$
DECLARE n_rules INT;
BEGIN
  SELECT count(*) INTO n_rules FROM client_relevance_rules r
    JOIN clients c ON c.id = r.client_id
    WHERE c.name = 'Tecto Data Centers' AND r.label = '"Tecto" nu com contexto de data center/V.tal';
  IF n_rules <> 1 THEN
    RAISE EXCEPTION '066: esperava 1 regra nova para Tecto Data Centers, encontrei %.', n_rules;
  END IF;
END $$;

NOTIFY pgrst, 'reload schema';
