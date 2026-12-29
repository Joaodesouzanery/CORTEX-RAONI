-- 065: onboarding de três clientes novos — Eneva, Tecto Data Centers e Light.
--
-- Pedido com urgência (29/12/2026), sem as respostas às perguntas feitas ao
-- dono (aliases/dirigentes, assunto sensível a tratar com cuidado, marca do
-- entregável). Este arquivo assume defaults conservadores nesses pontos e
-- marca cada um com `-- TODO (dono):` — procure por essa marca antes de
-- aplicar, ou aplique assim mesmo e ajuste depois (idempotente: pode rodar
-- de novo). `contratante` segue o precedente da 034 (ANTAQ): 'CORTEX'
-- genérico, porque nenhum dos três está confirmado como VX/SAUZ/CRT.
--
-- Perfil de cada empresa (pesquisa web, 29/12/2026 — sem fonte interna do
-- dono, então trate como ponto de partida, não como verdade definitiva):
--   Eneva  (ENEV3) — geração termelétrica (gás, biomassa, carvão) e
--           exploração/produção de gás natural (Bacias do Parnaíba e
--           Amazonas), sede no Rio. Nome é marca cunhada em 2013 (veio de
--           MPX), sem colisão lexical em português.
--   Tecto  — marca da V.tal para a unidade de negócio de data centers;
--           sede em Santana de Parnaíba/SP; data centers em Fortaleza, Rio
--           e Barranquilla (Colômbia); plano de investimento de US$2bi
--           (2026-2028). Não é companhia aberta própria (é unidade da V.tal).
--   Light  (LIGT3) — holding da distribuição de energia no Rio de Janeiro
--           (via Light SESA), ~4 milhões de clientes em 31 municípios.
--           Pediu recuperação judicial em 2023 (dívida ~R$11bi) — tema
--           sensível e provavelmente o mais monitorado; ver nota na R1/B1
--           de cada bloco abaixo sobre tom.
--
-- RISCO LEXICAL DELIBERADAMENTE EVITADO (leia antes de "corrigir" isto):
--   "Light" SOZINHA nunca entra como termo: classifyKeyword (relevance.ts)
--   só trata como `acronym` string com <=4 letras maiúsculas; "Light" tem 5
--   letras e cai em `word`, casamento por TOKEN único, case-insensitive —
--   casaria qualquer "versão light", "cerveja light", "modo light" etc, um
--   substantivo comum em português. Por isso só entram FRASES com "Light"
--   ("Light S.A.", "Light SESA", "Light Serviços de Eletricidade", "grupo
--   Light") ou a sigla do ticker "LIGT3" (4 letras antes do dígito —
--   classifica como acronym, seguro e distintivo).
--   "Tecto" SOZINHA também fica de fora do termo direto de maior peso: em
--   português de Portugal "tecto" (com c) é a grafia comum de "teto/teto
--   orçamental" — baixo risco neste corpus (fontes são brasileiras), mas
--   real o suficiente pra preferir a frase "Tecto Data Centers"/"Tecto Data
--   Center" como termo direto, e tratar "Tecto" nu como RISCO ACEITO só nas
--   regras setoriais de menor peso (nunca na R1 de maior peso).
--   "Eneva" é segura como termo único: nome próprio sem colisão dicionário.
--
-- ===========================================================================
-- BLOCO A — fontes
-- ===========================================================================

INSERT INTO sources (name, url, type, active, is_general, priority, categoria, access_mode) VALUES
  (
    'Institucional — Eneva (menção direta)',
    'https://news.google.com/rss/search?q=%22Eneva%22%20OR%20%22ENEV3%22&hl=pt-BR&gl=BR&ceid=BR%3Apt-419',
    'rss', true, false, 100, 'institucional', 'publico'
  ),
  (
    'Google News — Eneva/Geração Termelétrica e Gás',
    'https://news.google.com/rss/search?q=%22geração%20termelétrica%22%20OR%20%22usina%20termelétrica%22%20OR%20%22Bacia%20do%20Parnaíba%22%20OR%20%22exploração%20de%20gás%20natural%22%20OR%20%22leilão%20de%20energia%22&hl=pt-BR&gl=BR&ceid=BR%3Apt-419',
    'rss', true, false, 90, 'imprensa', 'publico'
  ),
  (
    'Institucional — Tecto Data Centers (menção direta)',
    'https://news.google.com/rss/search?q=%22Tecto%20Data%20Centers%22%20OR%20%22Tecto%20Data%20Center%22&hl=pt-BR&gl=BR&ceid=BR%3Apt-419',
    'rss', true, false, 100, 'institucional', 'publico'
  ),
  (
    'Google News — Data Centers e Infraestrutura Digital',
    'https://news.google.com/rss/search?q=%22data%20center%22%20OR%20%22hyperscale%22%20OR%20%22infraestrutura%20digital%22%20OR%20%22V.tal%22&hl=pt-BR&gl=BR&ceid=BR%3Apt-419',
    'rss', true, false, 85, 'imprensa', 'publico'
  ),
  (
    'Institucional — Light (menção direta)',
    'https://news.google.com/rss/search?q=%22Light%20S.A.%22%20OR%20%22Light%20SESA%22%20OR%20%22Light%20Serviços%20de%20Eletricidade%22%20OR%20%22LIGT3%22&hl=pt-BR&gl=BR&ceid=BR%3Apt-419',
    'rss', true, false, 100, 'institucional', 'publico'
  ),
  (
    'Google News — Light/Distribuição e Recuperação Judicial',
    'https://news.google.com/rss/search?q=%22recuperação%20judicial%22%20%22Light%22%20OR%20%22distribuição%20de%20energia%22%20%22Rio%20de%20Janeiro%22%20OR%20%22concessão%20de%20energia%22%20%22Light%22&hl=pt-BR&gl=BR&ceid=BR%3Apt-419',
    'rss', true, false, 90, 'imprensa', 'publico'
  )
ON CONFLICT (url) DO UPDATE SET
  name = EXCLUDED.name, type = EXCLUDED.type, active = TRUE,
  is_general = EXCLUDED.is_general, priority = EXCLUDED.priority,
  categoria = EXCLUDED.categoria, access_mode = EXCLUDED.access_mode;

-- ===========================================================================
-- CLIENTE: ENEVA
-- ===========================================================================

INSERT INTO clients (name, sector, contratante, active)
SELECT 'Eneva', 'Geração termelétrica e exploração de gás natural', 'CORTEX', TRUE
WHERE NOT EXISTS (SELECT 1 FROM clients WHERE name = 'Eneva')
ON CONFLICT (name) DO NOTHING;

UPDATE clients SET
  active = TRUE,
  feed_names = ARRAY(SELECT DISTINCT x FROM unnest(
    COALESCE(feed_names, ARRAY[]::TEXT[]) ||
    ARRAY['Institucional — Eneva (menção direta)',
          'Google News — Eneva/Geração Termelétrica e Gás']) AS x)
WHERE name = 'Eneva';

INSERT INTO client_sources (client_id, source_id, priority, is_thematic)
SELECT c.id, s.id, COALESCE(s.priority, 50), TRUE
FROM clients c
CROSS JOIN LATERAL unnest(COALESCE(c.feed_names, ARRAY[]::TEXT[])) AS f(name)
JOIN sources s ON s.name = f.name
WHERE c.name = 'Eneva'
ON CONFLICT (client_id, source_id) DO UPDATE
  SET is_thematic = TRUE, priority = EXCLUDED.priority;

UPDATE clients SET
  sector = COALESCE(NULLIF(sector, ''), 'Geração termelétrica e exploração de gás natural'),
  context = $ctx$A Eneva é uma companhia brasileira de energia com atuação integrada: produz energia a partir de gás natural, biomassa e térmicas a carvão, com usinas que atendem o Sistema Interligado Nacional, e opera na exploração e produção de gás natural nas Bacias do Parnaíba e Amazonas (modelo "Reservoir to Wire"). Comercializa no Mercado Livre via Eneva Comercializadora. Negociada na B3 sob o ticker ENEV3. Sua reputação repousa sobre previsibilidade de despacho, segurança de suprimento de gás e disciplina de capital em expansão. -- TODO (dono): confirmar dirigentes atuais (CEO/porta-voz) e grafias alternativas usadas internamente.$ctx$,
  keywords = ARRAY[
    'Eneva',
    'ENEV3',
    'geração termelétrica',
    'usina termelétrica',
    'Bacia do Parnaíba',
    'exploração de gás natural',
    'leilão de energia',
    'mercado livre de energia',
    'Reservoir to Wire'
  ]::TEXT[],
  synonyms = $syn$termelétrica a gás, termelétrica a carvão, geração a biomassa, despacho térmico
exploração e produção de gás, E&P de gás natural, campo de gás, Bacia do Parnaíba, Bacia do Amazonas
mercado livre de energia, comercializadora de energia, contrato bilateral de energia
leilão de energia nova, leilão de reserva de capacidade, licitação de energia$syn$
WHERE name = 'Eneva';

-- TODO (dono): revisar e completar antes do primeiro relatório — texto
-- inicial, não o nível de detalhe da ANTAQ (034).
UPDATE clients SET report_prompt = $sector$## INTELIGÊNCIA DE SETOR — GERAÇÃO TERMELÉTRICA E GÁS NATURAL (ENEVA)

Use este repertório como lente obrigatória de análise; não o transcreva. A Eneva é uma geradora/produtora integrada (gás -> energia), negociada na B3 (ENEV3), NÃO é órgão regulador nem concessionária de distribuição — é agente de mercado sujeito à regulação da ANEEL (geração/comercialização) e da ANP (exploração e produção de gás).

**Temas-âncora recorrentes.**
- Leilões de energia (nova, reserva de capacidade) e resultado de participação da empresa.
- Despacho termelétrico e segurança de suprimento no Sistema Interligado Nacional.
- Exploração e produção de gás natural nas Bacias do Parnaíba e Amazonas — novos campos, contratos de fornecimento.
- Mercado livre de energia e comercialização.
- Resultados financeiros, capex de expansão e alavancagem.

**Riscos reputacionais típicos.** Judicialização ou atraso de leilão; questionamento ambiental sobre térmica a carvão/gás; dependência de poucos campos de gás; risco de concentração de mercado em região única (Maranhão/Parnaíba).

**Stakeholders a nomear quando aparecerem.** ANEEL, ANP, ONS, CCEE, MME; concorrentes do setor termelétrico; comunidades do entorno dos campos de gás; imprensa especializada de energia (Canal Energia, Epbr, MegaWhat) e financeira (Valor, InfoMoney).$sector$
WHERE name = 'Eneva';

INSERT INTO client_relevance_rules
  (client_id, label, match_type, required_groups, excluded_terms, weight, version)
SELECT id, seed.label, seed.match_type, seed.required_groups::JSONB, seed.excluded_terms::TEXT[],
       seed.weight, 1
FROM clients
CROSS JOIN (VALUES
  (
    'menção direta à Eneva', 'direta',
    '[["Eneva","ENEV3"]]',
    '{}', 8
  ),
  (
    'geração termelétrica e despacho', 'setorial',
    '[["térmica","térmicas","termelétrica","termelétricas","despacho térmico","usina térmica","usinas térmicas","geração a gás","geração a biomassa","geração a carvão"],
      ["Sistema Interligado Nacional","ONS","CCEE","leilão de energia","leilão de reserva de capacidade","mercado livre de energia","segurança energética","suprimento de energia"]]',
    '{}', 4
  ),
  (
    'exploração e produção de gás natural', 'setorial',
    '[["exploração de gás","produção de gás natural","campo de gás","Bacia do Parnaíba","Bacia do Amazonas","E&P de gás","reservas de gás natural","gasoduto"]]',
    '{}', 4
  ),
  (
    'mercado de energia e resultados', 'setorial',
    '[["leilão de energia","mercado livre de energia","comercializadora de energia","contrato bilateral de energia","resultado trimestral","capex","alavancagem financeira"],
      ["Eneva","ENEV3","termelétrica","gás natural"]]',
    '{}', 2
  )
) AS seed(label, match_type, required_groups, excluded_terms, weight)
WHERE clients.name = 'Eneva'
ON CONFLICT (client_id, label) DO UPDATE SET
  match_type = EXCLUDED.match_type,
  required_groups = EXCLUDED.required_groups,
  excluded_terms = EXCLUDED.excluded_terms,
  weight = EXCLUDED.weight,
  version = EXCLUDED.version,
  active = TRUE,
  updated_at = NOW();

INSERT INTO client_editorial_profiles
  (client_id, permanent_axes, inclusion_guidelines, exclusion_guidelines, style_guidelines, default_posture)
SELECT id,
  '["geração termelétrica","exploração de gás natural","leilões de energia","mercado livre"]'::JSONB,
  COALESCE(context, ''),
  'Excluir cobertura genérica de combustíveis fósseis sem menção à empresa ou a ativos identificáveis dela (campo, usina, bacia); excluir notícia de terceiros do setor elétrico sem relação direta com Eneva.',
  COALESCE(report_prompt, ''),
  'consultivo_cauteloso'
FROM clients WHERE name = 'Eneva'
ON CONFLICT (client_id) DO UPDATE SET
  permanent_axes = EXCLUDED.permanent_axes,
  inclusion_guidelines = EXCLUDED.inclusion_guidelines,
  exclusion_guidelines = EXCLUDED.exclusion_guidelines,
  style_guidelines = EXCLUDED.style_guidelines,
  updated_at = NOW();

INSERT INTO client_editorial_profile_versions (client_id, version, snapshot)
SELECT client_id, version,
  jsonb_build_object(
    'permanent_axes', permanent_axes, 'inclusion_guidelines', inclusion_guidelines,
    'exclusion_guidelines', exclusion_guidelines, 'style_guidelines', style_guidelines,
    'default_posture', default_posture, 'active', active
  )
FROM client_editorial_profiles WHERE client_id IN (SELECT id FROM clients WHERE name = 'Eneva')
ON CONFLICT (client_id, version) DO NOTHING;

INSERT INTO client_report_topic_templates
  (client_id, position, title, rationale, inclusion_terms, exclusion_terms, required)
SELECT id, seed.position, seed.title, seed.rationale,
       seed.inclusion_terms::JSONB, seed.exclusion_terms::JSONB, FALSE
FROM clients
CROSS JOIN (VALUES
  (1, 'Leilões e mercado de energia',
      'Participação em leilões, resultado de certames e posição no mercado livre.',
      '["leilão de energia","leilão de reserva de capacidade","mercado livre de energia","contrato bilateral de energia"]', '[]'),
  (2, 'Geração termelétrica e despacho',
      'Operação das usinas, despacho pelo ONS e segurança de suprimento.',
      '["despacho térmico","usina termelétrica","geração a gás","geração a biomassa","Sistema Interligado Nacional"]', '[]'),
  (3, 'Exploração e produção de gás natural',
      'Novos campos, contratos de fornecimento e operação nas bacias.',
      '["exploração de gás","produção de gás natural","Bacia do Parnaíba","Bacia do Amazonas","campo de gás"]', '[]'),
  (4, 'Resultados financeiros e expansão',
      'Desempenho trimestral, capex e estratégia de crescimento.',
      '["resultado trimestral","capex","alavancagem","investimento","expansão"]', '[]')
) AS seed(position, title, rationale, inclusion_terms, exclusion_terms)
WHERE clients.name = 'Eneva'
ON CONFLICT DO NOTHING;

-- ===========================================================================
-- CLIENTE: TECTO DATA CENTERS
-- ===========================================================================

INSERT INTO clients (name, sector, contratante, active)
SELECT 'Tecto Data Centers', 'Infraestrutura digital e data centers', 'CORTEX', TRUE
WHERE NOT EXISTS (SELECT 1 FROM clients WHERE name = 'Tecto Data Centers')
ON CONFLICT (name) DO NOTHING;

UPDATE clients SET
  active = TRUE,
  feed_names = ARRAY(SELECT DISTINCT x FROM unnest(
    COALESCE(feed_names, ARRAY[]::TEXT[]) ||
    ARRAY['Institucional — Tecto Data Centers (menção direta)',
          'Google News — Data Centers e Infraestrutura Digital']) AS x)
WHERE name = 'Tecto Data Centers';

INSERT INTO client_sources (client_id, source_id, priority, is_thematic)
SELECT c.id, s.id, COALESCE(s.priority, 50), TRUE
FROM clients c
CROSS JOIN LATERAL unnest(COALESCE(c.feed_names, ARRAY[]::TEXT[])) AS f(name)
JOIN sources s ON s.name = f.name
WHERE c.name = 'Tecto Data Centers'
ON CONFLICT (client_id, source_id) DO UPDATE
  SET is_thematic = TRUE, priority = EXCLUDED.priority;

UPDATE clients SET
  sector = COALESCE(NULLIF(sector, ''), 'Infraestrutura digital e data centers'),
  context = $ctx$A Tecto Data Centers é a marca da V.tal para sua unidade de negócio de centros de dados, com sede em Santana de Parnaíba (SP) e operação no Brasil (Fortaleza, Rio de Janeiro, com projetos anunciados em Recife e Belém) e na Colômbia (Barranquilla). Plano de investimento anunciado de US$2 bilhões (2026-2028), com foco em hyperscale e certificação de energia renovável (I-REC). Não é companhia aberta própria — é unidade de negócio da V.tal, o que deve aparecer no relatório quando a notícia tratar da V.tal como controladora. -- TODO (dono): confirmar dirigentes atuais (CEO/CRO/CTO) e se o relatório deve tratar menções à V.tal como diretamente relevantes ou só como contexto.$ctx$,
  keywords = ARRAY[
    'Tecto Data Centers',
    'Tecto Data Center',
    'data center',
    'hyperscale',
    'infraestrutura digital',
    'V.tal'
  ]::TEXT[],
  synonyms = $syn$centro de dados, data center hyperscale, AI Factory, AI Grid
V.tal, unidade de negócio de data centers, marca de data center
certificação I-REC, energia renovável, data center sustentável
expansão de data center, investimento em data center, data center comercial$syn$
WHERE name = 'Tecto Data Centers';

-- TODO (dono): revisar e completar antes do primeiro relatório.
UPDATE clients SET report_prompt = $sector$## INTELIGÊNCIA DE SETOR — DATA CENTERS E INFRAESTRUTURA DIGITAL (TECTO)

Use este repertório como lente obrigatória de análise; não o transcreva. A Tecto é a marca de data centers da V.tal — ao ler "V.tal" no corpus, avalie se a notícia é sobre a unidade de data centers (relevante) ou sobre outra frente de negócio da controladora (rede de fibra/atacado — tratar como contexto, não como evidência direta, salvo menção explícita a data center).

**Temas-âncora recorrentes.**
- Expansão física: novos data centers, aquisição de terreno, inauguração, capacidade em MW.
- Investimento e plano de expansão (os US$2bi anunciados, parcelas e prazos).
- Sustentabilidade: certificação I-REC, energia renovável, pegada de carbono.
- Concorrência no setor de data centers no Brasil (outros players, posicionamento de mercado).
- Governança/executivos: mudanças de liderança (CEO, CRO, CTO).

**Riscos reputacionais típicos.** Atraso de obra ou outorga; questionamento ambiental (consumo de água/energia de data center); disputa fundiária em terreno de expansão; comparação desfavorável com concorrentes internacionais.

**Stakeholders a nomear quando aparecerem.** V.tal (controladora); concorrentes de data center no Brasil; ANEEL/distribuidoras locais (fornecimento de energia); imprensa especializada (DataCenterDynamics, TeleTime, Convergência Digital) e de negócios (Valor, InfoMoney).$sector$
WHERE name = 'Tecto Data Centers';

INSERT INTO client_relevance_rules
  (client_id, label, match_type, required_groups, excluded_terms, weight, version)
SELECT id, seed.label, seed.match_type, seed.required_groups::JSONB, seed.excluded_terms::TEXT[],
       seed.weight, 1
FROM clients
CROSS JOIN (VALUES
  (
    'menção direta à Tecto Data Centers', 'direta',
    '[["Tecto Data Centers","Tecto Data Center"]]',
    '{}', 8
  ),
  -- "Tecto" nu: risco aceito, só aqui (peso baixo, setorial, nunca na R1).
  -- Ver nota de cabeçalho sobre a grafia europeia "tecto" = teto/teto
  -- orçamental. Se gerar ruído no primeiro ciclo, é a PRIMEIRA regra a
  -- desativar (mesma lógica da R7 da 034/ANTAQ).
  (
    'expansão e investimento em data center', 'setorial',
    '[["data center","hyperscale","Tecto"],
      ["Fortaleza","Santana de Parnaíba","Barranquilla","Recife","Belém","investimento","expansão","MW","megawatt"]]',
    '{}', 3
  ),
  (
    'sustentabilidade e certificação', 'setorial',
    '[["I-REC","energia renovável","pacto global da ONU","certificação ambiental"],
      ["data center","Tecto","V.tal"]]',
    '{}', 2
  ),
  (
    'setor de data centers no Brasil', 'setorial',
    '[["data center","data centers","centro de dados","infraestrutura digital","AI Factory","AI Grid"]]',
    '{}', 2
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

INSERT INTO client_editorial_profiles
  (client_id, permanent_axes, inclusion_guidelines, exclusion_guidelines, style_guidelines, default_posture)
SELECT id,
  '["expansão de data centers","investimento","sustentabilidade","concorrência no setor"]'::JSONB,
  COALESCE(context, ''),
  'Excluir menção à V.tal que não trate de data center (outras unidades de negócio da controladora); excluir uso de "tecto" como substantivo comum (grafia europeia de teto/teto orçamental) quando não houver "Data Center(s)" na mesma matéria.',
  COALESCE(report_prompt, ''),
  'consultivo_cauteloso'
FROM clients WHERE name = 'Tecto Data Centers'
ON CONFLICT (client_id) DO UPDATE SET
  permanent_axes = EXCLUDED.permanent_axes,
  inclusion_guidelines = EXCLUDED.inclusion_guidelines,
  exclusion_guidelines = EXCLUDED.exclusion_guidelines,
  style_guidelines = EXCLUDED.style_guidelines,
  updated_at = NOW();

INSERT INTO client_editorial_profile_versions (client_id, version, snapshot)
SELECT client_id, version,
  jsonb_build_object(
    'permanent_axes', permanent_axes, 'inclusion_guidelines', inclusion_guidelines,
    'exclusion_guidelines', exclusion_guidelines, 'style_guidelines', style_guidelines,
    'default_posture', default_posture, 'active', active
  )
FROM client_editorial_profiles WHERE client_id IN (SELECT id FROM clients WHERE name = 'Tecto Data Centers')
ON CONFLICT (client_id, version) DO NOTHING;

INSERT INTO client_report_topic_templates
  (client_id, position, title, rationale, inclusion_terms, exclusion_terms, required)
SELECT id, seed.position, seed.title, seed.rationale,
       seed.inclusion_terms::JSONB, seed.exclusion_terms::JSONB, FALSE
FROM clients
CROSS JOIN (VALUES
  (1, 'Expansão física e novos data centers',
      'Novas unidades, aquisição de terreno, inauguração e capacidade.',
      '["novo data center","inauguração","Fortaleza","Santana de Parnaíba","Barranquilla","Recife","Belém","hyperscale"]', '[]'),
  (2, 'Investimento e plano de expansão',
      'Os US$2 bi anunciados, parcelas, prazos e destinação.',
      '["plano de investimento","US$ 2 bilhões","expansão comercial","aporte"]', '[]'),
  (3, 'Sustentabilidade e certificação ambiental',
      'I-REC, energia renovável e agenda ambiental.',
      '["I-REC","energia renovável","pacto global da ONU","certificação ambiental"]', '[]'),
  (4, 'Concorrência e posicionamento no setor',
      'Comparação com outros operadores de data center no Brasil.',
      '["concorrência","mercado de data centers","posicionamento competitivo"]', '[]'),
  (5, 'Governança e liderança',
      'Mudanças de executivos e estrutura de gestão.',
      '["novo CEO","novo CTO","novo CRO","Chief Revenue Officer","Chief Technology Officer"]', '[]')
) AS seed(position, title, rationale, inclusion_terms, exclusion_terms)
WHERE clients.name = 'Tecto Data Centers'
ON CONFLICT DO NOTHING;

-- ===========================================================================
-- CLIENTE: LIGHT
-- ===========================================================================

INSERT INTO clients (name, sector, contratante, active)
SELECT 'Light', 'Distribuição de energia elétrica no Rio de Janeiro', 'CORTEX', TRUE
WHERE NOT EXISTS (SELECT 1 FROM clients WHERE name = 'Light')
ON CONFLICT (name) DO NOTHING;

UPDATE clients SET
  active = TRUE,
  feed_names = ARRAY(SELECT DISTINCT x FROM unnest(
    COALESCE(feed_names, ARRAY[]::TEXT[]) ||
    ARRAY['Institucional — Light (menção direta)',
          'Google News — Light/Distribuição e Recuperação Judicial']) AS x)
WHERE name = 'Light';

INSERT INTO client_sources (client_id, source_id, priority, is_thematic)
SELECT c.id, s.id, COALESCE(s.priority, 50), TRUE
FROM clients c
CROSS JOIN LATERAL unnest(COALESCE(c.feed_names, ARRAY[]::TEXT[])) AS f(name)
JOIN sources s ON s.name = f.name
WHERE c.name = 'Light'
ON CONFLICT (client_id, source_id) DO UPDATE
  SET is_thematic = TRUE, priority = EXCLUDED.priority;

-- NOTA DE TOM (assunto sensível, 29/12/2026): a Light pediu recuperação
-- judicial em 2023 (dívida ~R$11bi) e é tema provavelmente recorrente e
-- central pro cliente, NÃO excluído. O report_prompt abaixo pede postura
-- factual/cautelosa — sem adjetivo alarmista, sem antecipar desfecho
-- jurídico — mas o dono deve confirmar se quer esse tema com destaque
-- maior ou tratamento mais discreto; ajustar `default_posture`/
-- `inclusion_guidelines` do perfil editorial depois.
UPDATE clients SET
  sector = COALESCE(NULLIF(sector, ''), 'Distribuição de energia elétrica no Rio de Janeiro'),
  context = $ctx$A Light é a holding da distribuição de energia elétrica no estado do Rio de Janeiro, com a distribuidora Light Serviços de Eletricidade (Light SESA) atendendo cerca de 4 milhões de clientes em 31 municípios (~26% do território do estado). O grupo inclui também geração (Light Energia) e comercialização (LightCom). Negociada na B3 sob o ticker LIGT3. A holding pediu recuperação judicial em 2023, com dívida estimada em torno de R$11 bilhões; a ANEEL esclareceu à época que o pedido partiu da holding (Light S.A.), não da distribuidora. Trate o tema financeiro/judicial com tom factual e cauteloso — sem adjetivo alarmista, sem antecipar desfecho de processo em curso. -- TODO (dono): confirmar dirigentes atuais (CEO/porta-voz) e o tratamento editorial desejado para a recuperação judicial (destaque normal ou discrição).$ctx$,
  keywords = ARRAY[
    'Light S.A.',
    'Light SESA',
    'Light Serviços de Eletricidade',
    'Light Energia',
    'LightCom',
    'LIGT3',
    'distribuição de energia',
    'recuperação judicial'
  ]::TEXT[],
  synonyms = $syn$distribuidora de energia, concessionária de energia, concessão de distribuição
recuperação judicial, reestruturação de dívida, renegociação de dívida
apagão, interrupção de fornecimento, qualidade do fornecimento de energia
furto de energia, perdas não técnicas, inadimplência de energia
tarifa de energia, reajuste tarifário, revisão tarifária$syn$
WHERE name = 'Light';

-- TODO (dono): revisar e completar antes do primeiro relatório; decidir
-- tratamento editorial da recuperação judicial (ver nota acima).
UPDATE clients SET report_prompt = $sector$## INTELIGÊNCIA DE SETOR — DISTRIBUIÇÃO DE ENERGIA NO RIO DE JANEIRO (LIGHT)

Use este repertório como lente obrigatória de análise; não o transcreva. A Light é concessionária de distribuição (Light SESA), regulada pela ANEEL, com holding (Light S.A.) em processo de recuperação judicial desde 2023. **Tom obrigatório ao tratar o tema financeiro/judicial: factual, sem adjetivo alarmista, sem antecipar desfecho de processo em curso — reportar o que foi decidido/noticiado, não especular.**

**Temas-âncora recorrentes.**
- Recuperação judicial e reestruturação de dívida da holding — andamento processual, credores, plano de recuperação.
- Qualidade do fornecimento: interrupções, apagões, tempo de resposta.
- Perdas não técnicas (furto de energia) e inadimplência — tema sensível de imagem junto à opinião pública.
- Tarifa: revisão tarifária, reajuste, bandeira tarifária.
- Investimento na concessão (renovação, plano de investimento anunciado).

**Riscos reputacionais típicos.** Associação entre dificuldade financeira da holding e qualidade de serviço da distribuidora (são entidades jurídicas diferentes — a ANEEL já fez essa distinção publicamente); crises de fornecimento em eventos climáticos extremos (calor, chuva forte) no Rio; judicialização de reajuste tarifário; questionamento sobre braço de geração/comercialização.

**Stakeholders a nomear quando aparecerem.** ANEEL; governo do estado do Rio de Janeiro e prefeituras da área de concessão; credores e administrador judicial do processo de recuperação; Defensoria Pública e Procon (reclamação de consumidor); imprensa do Rio (O Globo, Extra) e especializada em energia (Canal Energia, Epbr).$sector$
WHERE name = 'Light';

INSERT INTO client_relevance_rules
  (client_id, label, match_type, required_groups, excluded_terms, weight, version)
SELECT id, seed.label, seed.match_type, seed.required_groups::JSONB, seed.excluded_terms::TEXT[],
       seed.weight, 1
FROM clients
CROSS JOIN (VALUES
  -- Só FRASE ou ticker — nunca "Light" nua. Ver nota de cabeçalho.
  (
    'menção direta à Light', 'direta',
    '[["Light S.A.","Light SESA","Light Serviços de Eletricidade","Light Energia","LightCom","LIGT3","grupo Light"]]',
    '{}', 8
  ),
  (
    'recuperação judicial e situação financeira', 'setorial',
    '[["recuperação judicial","reestruturação de dívida","renegociação de dívida","credores","plano de recuperação judicial"],
      ["Light S.A.","Light SESA","Light Serviços de Eletricidade","grupo Light","LIGT3"]]',
    '{}', 5
  ),
  (
    'qualidade do fornecimento e distribuição', 'setorial',
    '[["apagão","interrupção de fornecimento","queda de energia","falta de luz","qualidade do fornecimento"],
      ["Light S.A.","Light SESA","Light Serviços de Eletricidade","grupo Light","Rio de Janeiro"]]',
    '{}', 4
  ),
  (
    'tarifa e concessão', 'setorial',
    '[["revisão tarifária","reajuste tarifário","bandeira tarifária","renovação de concessão","plano de investimento"],
      ["Light S.A.","Light SESA","Light Serviços de Eletricidade","grupo Light"]]',
    '{}', 3
  )
) AS seed(label, match_type, required_groups, excluded_terms, weight)
WHERE clients.name = 'Light'
ON CONFLICT (client_id, label) DO UPDATE SET
  match_type = EXCLUDED.match_type,
  required_groups = EXCLUDED.required_groups,
  excluded_terms = EXCLUDED.excluded_terms,
  weight = EXCLUDED.weight,
  version = EXCLUDED.version,
  active = TRUE,
  updated_at = NOW();

INSERT INTO client_editorial_profiles
  (client_id, permanent_axes, inclusion_guidelines, exclusion_guidelines, style_guidelines, default_posture)
SELECT id,
  '["recuperação judicial","qualidade do fornecimento","tarifa e concessão","perdas e inadimplência"]'::JSONB,
  COALESCE(context, ''),
  'Excluir uso de "light" como adjetivo comum (produto diet/leve, "modo light") sem uma das grafias oficiais da empresa na mesma matéria; ao tratar recuperação judicial, manter tom factual — nunca adjetivo alarmista nem antecipação de desfecho.',
  COALESCE(report_prompt, ''),
  'consultivo_cauteloso'
FROM clients WHERE name = 'Light'
ON CONFLICT (client_id) DO UPDATE SET
  permanent_axes = EXCLUDED.permanent_axes,
  inclusion_guidelines = EXCLUDED.inclusion_guidelines,
  exclusion_guidelines = EXCLUDED.exclusion_guidelines,
  style_guidelines = EXCLUDED.style_guidelines,
  updated_at = NOW();

INSERT INTO client_editorial_profile_versions (client_id, version, snapshot)
SELECT client_id, version,
  jsonb_build_object(
    'permanent_axes', permanent_axes, 'inclusion_guidelines', inclusion_guidelines,
    'exclusion_guidelines', exclusion_guidelines, 'style_guidelines', style_guidelines,
    'default_posture', default_posture, 'active', active
  )
FROM client_editorial_profiles WHERE client_id IN (SELECT id FROM clients WHERE name = 'Light')
ON CONFLICT (client_id, version) DO NOTHING;

INSERT INTO client_report_topic_templates
  (client_id, position, title, rationale, inclusion_terms, exclusion_terms, required)
SELECT id, seed.position, seed.title, seed.rationale,
       seed.inclusion_terms::JSONB, seed.exclusion_terms::JSONB, FALSE
FROM clients
CROSS JOIN (VALUES
  (1, 'Recuperação judicial e situação financeira',
      'Andamento do processo, credores e plano de recuperação — tom factual e cauteloso.',
      '["recuperação judicial","reestruturação de dívida","credores","plano de recuperação judicial"]', '[]'),
  (2, 'Qualidade do fornecimento',
      'Interrupções, apagões e resposta a eventos climáticos extremos no Rio.',
      '["apagão","interrupção de fornecimento","falta de luz","qualidade do fornecimento"]', '[]'),
  (3, 'Perdas não técnicas e inadimplência',
      'Furto de energia e inadimplência — tema sensível de imagem pública.',
      '["furto de energia","perdas não técnicas","inadimplência","ligação clandestina"]', '[]'),
  (4, 'Tarifa e concessão',
      'Revisão tarifária, bandeira tarifária e renovação/investimento na concessão.',
      '["revisão tarifária","reajuste tarifário","bandeira tarifária","renovação de concessão"]', '[]')
) AS seed(position, title, rationale, inclusion_terms, exclusion_terms)
WHERE clients.name = 'Light'
ON CONFLICT DO NOTHING;

-- ===========================================================================
-- PÓS-CONDIÇÃO
-- Mesmo espírito da 034: nunca pode ser no-op silencioso, já que
-- client_relevance_rules não tem UI.
-- ===========================================================================
DO $$
DECLARE n_cli INT; n_rules INT; n_topics INT;
BEGIN
  SELECT count(*) INTO n_cli FROM clients WHERE name IN ('Eneva', 'Tecto Data Centers', 'Light');
  SELECT count(*) INTO n_rules FROM client_relevance_rules r
    JOIN clients c ON c.id = r.client_id WHERE c.name IN ('Eneva', 'Tecto Data Centers', 'Light');
  SELECT count(*) INTO n_topics FROM client_report_topic_templates t
    JOIN clients c ON c.id = t.client_id WHERE c.name IN ('Eneva', 'Tecto Data Centers', 'Light');

  IF n_cli <> 3 THEN
    RAISE EXCEPTION '065: esperava exatamente 3 clientes (Eneva, Tecto Data Centers, Light), encontrei %. Verifique nome duplicado ou grafia diferente.', n_cli;
  END IF;
  IF n_rules < 12 THEN
    RAISE EXCEPTION '065: esperava pelo menos 12 regras de relevancia (4+4+4), encontrei %.', n_rules;
  END IF;
  IF n_topics < 13 THEN
    RAISE EXCEPTION '065: esperava pelo menos 13 temas de relatorio (4+5+4), encontrei %.', n_topics;
  END IF;
END $$;

NOTIFY pgrst, 'reload schema';
