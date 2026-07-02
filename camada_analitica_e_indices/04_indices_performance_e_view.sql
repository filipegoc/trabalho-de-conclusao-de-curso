-- ==============================================================================
-- SCRIPT 04: ÍNDICES DE PERFORMANCE E CAMADA ANALÍTICA
-- OBJETIVO: Otimizar o tempo de resposta das consultas analíticas e estruturar
--           a Visão Materializada (Fato) que alimentará a Ciência de Dados.
-- ==============================================================================

-- ==============================================================================
-- FASE 1: CRIAÇÃO DOS ÍNDICES DE PERFORMANCE (T TRANSACIONAIS)
-- ==============================================================================

-- 1. Otimização de filtros e agrupamentos baseados em datas de notificação
CREATE INDEX idx_notificacao_data
ON notificacao_dengue (dt_notific);[cite: 1, 4]

-- 2. Otimização de junções e buscas espaciais/geográficas por município
CREATE INDEX idx_local_municipio
ON notificacao_local (id_municip);[cite: 1, 4]

-- 3. Otimização de análises demográficas baseadas na idade dos pacientes
CREATE INDEX idx_pessoa_idade
ON notificacao_pessoa (nu_idade_n);[cite: 1, 4]

-- 4. Índice Composto (Muito útil para acelerar cruzamentos de local com o ID da notificação)
CREATE INDEX idx_local_municipio_notif
ON notificacao_local (id_municip, id_notificacao);[cite: 1, 4]


-- ==============================================================================
-- FASE 2: CRIAÇÃO DA CAMADA ANALÍTICA (MATERIALIZED VIEW)
-- ==============================================================================

-- 1. Criação da tabela Fato Consolidada para os scripts de Ciência de Dados
CREATE MATERIALIZED VIEW fato_dengue AS
SELECT
    n.id_notificacao,
    n.dt_notific,
    DATE_TRUNC('month', n.dt_notific) AS mes, -- Agrupador temporal de granularidade mensal

    l.id_municip,

    p.nu_idade_n,
    p.cs_sexo,

    mp.populacao_estimada

FROM notificacao_dengue n
JOIN notificacao_pessoa p 
    ON p.id_notificacao = n.id_notificacao
JOIN notificacao_local l 
    ON l.id_notificacao = n.id_notificacao
LEFT JOIN municipio_populacao mp
    ON mp.cod_municipio_completo = (
        -- Subquery para correlacionar o código de 6 dígitos (SINAN) com o de 7 dígitos (IBGE)
        SELECT m.cod_municipio_completo
        FROM municipio m
        WHERE m.id_municip = l.id_municip
        LIMIT 1
    );[cite: 3]

-- 2. Índice Único na Visão Materializada (Boa Prática de Produção)
-- NOTA: Este índice permite atualizar a visão em background sem travar as leituras
-- utilizando o comando: REFRESH MATERIALIZED VIEW CONCURRENTLY fato_dengue;
CREATE UNIQUE INDEX idx_fato_dengue_pk 
ON fato_dengue (id_notificacao);