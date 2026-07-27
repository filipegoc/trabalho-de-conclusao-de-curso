-- ==============================================================================
-- SCRIPT 05: CONSULTAS E ANÁLISES EPIDEMIOLÓGICAS (CIÊNCIA DE DADOS)
-- OBJETIVO: Extrair indicadores de saúde pública, perfis demográficos, séries
--           temporais, categorias ocupacionais e correlações estatísticas a 
--           partir da tabela Fato e tabelas de dimensão.
-- ==============================================================================

-- ==============================================================================
-- ANÁLISE 1: TAXA DE INCIDÊNCIA POR MUNICÍPIO (POR 100 MIL HABITANTES)
-- OBJETIVO: Identificar as regiões com maior criticidade de transmissão,
--           relativizando o número absoluto de casos pela população estimada.
-- ==============================================================================
SELECT
    id_municip,
    COUNT(*) AS total_casos,
    MAX(populacao_estimada) AS populacao,
    ROUND(
        COUNT(*) * 100000.0 / NULLIF(MAX(populacao_estimada), 0),
        2
    ) AS incidencia_por_100k
FROM fato_dengue
GROUP BY id_municip
ORDER BY incidencia_por_100k DESC
LIMIT 20;


-- ==============================================================================
-- ANÁLISE 2: EVOLUÇÃO TEMPORAL E CURVA ACUMULADA (SÉRIE HISTÓRICA)
-- OBJETIVO: Analisar o comportamento da curva epidêmica ao longo dos meses de 2025
--           e acompanhar a aceleração do volume acumulado de notificações.
-- ==============================================================================
SELECT
    mes,
    COUNT(*) AS casos,
    SUM(COUNT(*)) OVER (ORDER BY mes) AS acumulado
FROM fato_dengue
WHERE mes >= '2025-01-01' AND mes < '2026-01-01'
GROUP BY mes
ORDER BY mes;


-- ==============================================================================
-- ANÁLISE 3: PERFIL DE DISTRIBUIÇÃO POR SEXO BIOLÓGICO
-- OBJETIVO: Identificar a prevalência das notificações entre gêneros e mensurar
--           o impacto de dados omissos/ignorados na qualidade da base.
-- ==============================================================================
SELECT
    s.descricao,
    COUNT(*) AS total,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS percentual
FROM fato_dengue fd
JOIN sexo s ON s.codigo = fd.cs_sexo
GROUP BY s.descricao;


-- ==============================================================================
-- ANÁLISE 4: DISTRIBUIÇÃO POR FAIXA ETÁRIA (FEATURE ENGINEERING)
-- OBJETIVO: Agrupar os indivíduos por faixas de idade de interesse clínico, 
--           interpretando a codificação do primeiro dígito padrão SINAN (IBGE).
-- NOTA TÉCNICA: Idades iniciadas com 1, 2 ou 3 indicam intervalos de Horas, 
--               Dias e Meses, consolidando o grupo de menores de 1 ano.
-- ==============================================================================
SELECT
    CASE
        -- Filtra apenas quem tem idade em anos (código começa com 4)
        WHEN nu_idade_n >= 4000 THEN
            CASE 
                WHEN (nu_idade_n - 4000) < 10 THEN '0-9'
                WHEN (nu_idade_n - 4000) < 20 THEN '10-19'
                WHEN (nu_idade_n - 4000) < 40 THEN '20-39'
                WHEN (nu_idade_n - 4000) < 60 THEN '40-59'
                ELSE '60+'
            END
        -- Se começar com 1, 2 ou 3 (Hora, Dia, Mês), possui menos de 1 ano (entra em 0-9)
        ELSE '0-9'
    END AS faixa_etaria,
    COUNT(*) AS total
FROM fato_dengue
GROUP BY faixa_etaria
ORDER BY faixa_etaria;


-- ==============================================================================
-- ANÁLISE 5: DISTRIBUIÇÃO POR GRANDES GRUPOS DA CBO (FEATURE ENGINEERING)
-- OBJETIVO: Mapear a prevalência das notificações entre as frentes de trabalho,
--           extraindo o primeiro dígito estrutural do código CBO2002 para identificar
--           o impacto socioeconômico sobre os diferentes setores produtivos.
-- ==============================================================================
SELECT 
    CASE LEFT(LPAD(np.id_ocupa_n::text, 6, '0'), 1)
        WHEN '0' THEN '0 - Forças armadas, policiais e bombeiros militares'
        WHEN '1' THEN '1 - Membros superiores do poder público, dirigentes e gerentes'
        WHEN '2' THEN '2 - Profissionais das ciências e das artes'
        WHEN '3' THEN '3 - Técnicos de nivel médio'
        WHEN '4' THEN '4 - Trabalhadores de serviços administrativos'
        WHEN '5' THEN '5 - Trabalhadores dos serviços, vendedores do comércio'
        WHEN '6' THEN '6 - Trabalhadores agropecuários, florestais e da pesca'
        WHEN '7' THEN '7 - Trabalhadores da produção de bens e serviços industriais (I)'
        WHEN '8' THEN '8 - Trabalhadores da produção de bens e serviços industriais (II)'
        WHEN '9' THEN '9 - Trabalhadores em serviços de manutenção e reparação'
        ELSE 'Não informado / Não aplicável'
    END AS grande_grupo_cbo,
    COUNT(*) AS total_casos,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS percentual
FROM fato_dengue fd
JOIN notificacao_pessoa np ON np.id_notificacao = fd.id_notificacao
WHERE np.id_ocupa_n IS NOT NULL
GROUP BY grande_grupo_cbo
ORDER BY total_casos DESC;


-- ==============================================================================
-- ANÁLISE 6: CORRELAÇÃO DE PEARSON (POPULAÇÃO VS. VOLUME DE CASOS)
-- OBJETIVO: Avaliar o coeficiente de correlação estatística entre o tamanho 
--           populacional dos municípios e o volume total de surtos registrados.
-- RESULTADO ESPERADO: Valores próximos a 1 indicam forte dependência linear.
-- ==============================================================================
SELECT
    CORR(populacao_estimada, casos) AS correlacao
FROM (
    SELECT
        id_municip,
        COUNT(*) AS casos,
        MAX(populacao_estimada) AS populacao_estimada
    FROM fato_dengue
    GROUP BY id_municip
) sub;