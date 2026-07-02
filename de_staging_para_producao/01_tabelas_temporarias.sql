-- ==============================================================================
-- SCRIPT 01: CRIAÇÃO DAS TABELAS TEMPORÁRIAS (STAGING AREA)
-- OBJETIVO: Receber a importação dos dados brutos em formato de texto para posterior 
--           tratamento, higienização e normalização na 3FN.
-- ==============================================================================

-- 1. Tabela temporária para importação da Malha Territorial (IBGE)
-- Origem: RELATORIO_DTB_BRASIL_2024_MUNICIPIOS.csv
CREATE TABLE temp_municipio (
    cod_uf                     TEXT NOT NULL,   -- ex: '11'
    nome_uf                    TEXT NOT NULL,   -- ex: 'Rondônia'
    cod_regiao_geo_intermed    TEXT NOT NULL,   -- ex: '1102'
    nome_regiao_geo_intermed   TEXT NOT NULL,   -- ex: 'Ji-Paraná'
    cod_regiao_geo_imediata    TEXT NOT NULL,   -- ex: '110005'
    nome_regiao_geo_imediata   TEXT NOT NULL,   -- ex: 'Cacoal'
    cod_municipio              TEXT NOT NULL,   -- ex: '00015' ou '15'
    cod_municipio_completo     TEXT NOT NULL,   -- ex: '1100015'
    nome_municipio             TEXT NOT NULL    -- ex: "Alta Floresta D'Oeste"
);

-- 2. Tabela temporária para importação dos Dados Demográficos (IBGE)
-- Origem: POP2025_20260113.csv
CREATE TABLE temp_municipio_populacao (
    uf_sigla          TEXT,
    cod_uf            TEXT,
    cod_municipio     TEXT,
    nome_municipio    TEXT,
    populacao         TEXT
);

-- 3. Tabela temporária para importação das Notificações de Dengue (Ministério da Saúde / SINAN)
-- Origem: DENGBR25.csv
CREATE TABLE temp_notificacoes_dengue (
    id_temp BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tp_not CHAR(1),                   -- Tipo de Notificação
    id_agravo CHAR(5),                -- Agravo
    dt_notific DATE,                  -- Data da Notificação
    sem_not CHAR(6),                  -- Semana Epidemiológica da Notificação
    nu_ano CHAR(4),                   -- Ano da Notificação
    sg_uf_not CHAR(2),                -- UF de Notificação
    id_municip CHAR(6),               -- Município de Notificação
    id_regiona CHAR(8),               -- Regional
    id_unidade CHAR(7),               -- Unidade de Saúde ou outra fonte notificadora
    dt_sin_pri DATE,                  -- Data dos Primeiros Sintomas / Diagnóstico
    sem_pri CHAR(6),                  -- Semana Epidemiológica dos primeiros sintomas
    ano_nasc CHAR(4),                 -- Ano de Nascimento
    nu_idade_n NUMERIC(4),            -- Idade
    cs_sexo CHAR(1),                  -- Sexo
    cs_gestant CHAR(1),               -- Gestante
    cs_raca CHAR(1),                  -- Raça/Cor
    cs_escol_n CHAR(2),               -- Escolaridade
    sg_uf CHAR(2),                    -- UF
    id_mn_resi CHAR(6),               -- Município de Residência
    id_rg_resi CHAR(8),               -- Regional de Saúde de Residência
    id_pais CHAR(4),                  -- País de Residência
    dt_invest DATE,                   -- Data da Investigação
    id_ocupa_n CHAR(6),               -- Ocupação/Ramo de Atividade Econômica
    febre CHAR(1),                    -- Febre
    mialgia CHAR(1),                  -- Mialgia
    cefaleia CHAR(1),                 -- Cefaleia
    exantema CHAR(1),                 -- Exantema
    vomito CHAR(1),                   -- Vômito
    nausea CHAR(1),                   -- Náusea
    dor_costas CHAR(1),               -- Dor nas Costas
    conjuntvit CHAR(1),               -- Conjuntivite
    artrite CHAR(1),                  -- Artrite
    artralgia CHAR(1),                -- Artralgia
    petequia_n CHAR(1),               -- Petéquias
    leucopenia CHAR(1),               -- Leucopenia
    laco CHAR(1),                     -- Prova do Laço
    dor_retro CHAR(1),                -- Dor Retro Orbital
    diabetes CHAR(1),                 -- Diabetes
    hematolog CHAR(1),                -- Doenças Hematológicas
    hepatopat CHAR(1),                -- Hepatopatias
    renal CHAR(1),                    -- Doença Renal Crônica
    hipertensa CHAR(1),               -- Hipertensão Arterial
    acido_pept CHAR(1),               -- Doença Ácido Péptica
    auto_imune CHAR(1),               -- Doenças Auto-imunes
    dt_chik_s1 DATE,                  -- Exame Sorológico Chikungunya - Soro 1
    dt_chik_s2 DATE,                  -- Exame Sorológico Chikungunya - Soro 2
    dt_prnt DATE,                     -- Exame PRNT
    res_chiks1 CHAR(1),               -- Resultado Exame Chikungunya Soro 1
    res_chiks2 CHAR(1),               -- Resultado Exame Chikungunya Soro 2
    resul_prnt CHAR(1),               -- Resultado Exame PRNT
    dt_soro DATE,                     -- Exame Sorológico Dengue
    resul_soro CHAR(1),               -- Resultado Exame Sorológico Dengue
    dt_ns1 DATE,                      -- Exame NS1
    resul_ns1 CHAR(1),                -- Resultado Exame NS1
    dt_viral DATE,                    -- Exame Isolamento Viral
    resul_vi_n CHAR(1),               -- Resultado Exame Isolamento Viral
    dt_pcr DATE,                      -- Exame RT-PCR
    resul_pcr_ CHAR(1),               -- Resultado Exame RT-PCR
    sorotipo CHAR(1),                 -- Sorotipo
    histopa_n CHAR(1),                -- Resultado Exame Histopatologia
    imunoh_n CHAR(1),                 -- Resultado Exame Imunohistoquímica
    hospitaliz CHAR(1),               -- Ocorreu Hospitalização?
    dt_interna DATE,                  -- Data da Internação
    uf CHAR(2),                       -- UF da Internação
    municipio CHAR(6),                -- Município da Fonte de Infecção
    tpautocto CHAR(1),                -- Caso Autóctone
    coufinf CHAR(2),                  -- UF da Fonte de Infecção
    copaisinf CHAR(4),                -- País da Fonte de Infecção
    comuninf CHAR(6),                 -- Município da Fonte de Infecção
    classi_fin CHAR(2),               -- Classificação Final
    criterio CHAR(1),                 -- Critério de Confirmação
    doenca_tra CHAR(1),               -- Doença Relacionada ao Trabalho
    clinic_chik CHAR(1),              -- Apresentação Clínica Chikungunya
    evolucao CHAR(1),                 -- Evolução do Caso
    dt_obito DATE,                    -- Data do Óbito
    dt_encerra DATE,                  -- Data do Encerramento
    alrm_hipot CHAR(1),               -- Dengue com Sinais de Alarme (Hipotensão)
    alrm_plaq CHAR(1),                -- Dengue com Sinais de Alarme (Queda de Plaquetas)
    alrm_vom CHAR(1),                 -- Dengue com Sinais de Alarme (Vômitos Persistentes)
    alrm_sang CHAR(1),                -- Dengue com Sinais de Alarme (Sangramento de Mucosa)
    alrm_hemat CHAR(1),               -- Dengue com Sinais de Alarme (Aumento de Hematócrito)
    alrm_abdom CHAR(1),               -- Dengue com Sinais de Alarme (Dor Abdominal)
    alrm_letar CHAR(1),               -- Dengue com Sinais de Alarme (Letargia ou Irritabilidade)
    alrm_hepat CHAR(1),               -- Dengue com Sinais de Alarme (Hepatomegalia)
    alrm_liq CHAR(1),                 -- Dengue com Sinais de Alarme (Acúmulo de Líquidos)
    dt_alarm DATE,                    -- Dengue com Sinais de Alarme (Data de Início dos Sintomas)
    grav_pulso CHAR(1),               -- Dengue Grave (Pulso Débil ou Indetectável)
    grav_conv CHAR(1),                -- Dengue Grave (PA Convergente)
    grav_ench CHAR(1),                -- Dengue Grave (Tempo de Enchimento Capilar)
    grav_insuf CHAR(1),               -- Dengue Grave (Acúmulo de Líquidos com Insuficiência Respiratória)
    grav_taqui CHAR(1),               -- Dengue Grave (Taquicardia)
    grav_extre CHAR(1),               -- Dengue Grave (Extremidades Frias)
    grav_hipot CHAR(1),               -- Dengue Grave (Hipotensão Arterial em Fase Tardia)
    grav_hemat CHAR(1),               -- Dengue Grave (Hematêmese)
    grav_melen CHAR(1),               -- Dengue Grave (Melena)
    grav_metro CHAR(1),               -- Dengue Grave (Metrorragia Volumosa)
    grav_sang CHAR(1),                -- Dengue Grave (Sangramento do SNC)
    grav_ast CHAR(1),                 -- Dengue Grave (AST/ALT > 1000)
    grav_mioc CHAR(1),                -- Dengue Grave (Miocardite)
    grav_consc CHAR(1),               -- Dengue Grave (Alteração da Consciência)
    grav_orgao CHAR(1),               -- Dengue Grave (Outros Órgãos)
    dt_grav DATE,                     -- Dengue Grave (Data de Início dos Sintomas)
    mani_hemor CHAR(1),               -- Manifestações Hemorrágicas
    epistaxe CHAR(1),                 -- Epistaxe
    gengivo CHAR(1),                  -- Gengivorragia
    metro CHAR(1),                    -- Metrorragia
    petequias CHAR(1),                -- Petéquias
    hematura CHAR(1),                 -- Hematúria
    sangram CHAR(1),                  -- Sangramento Gastrointestinal
    laco_n CHAR(1),                   -- Prova do Laço Positiva
    plasmatico CHAR(1),               -- Extravasamento Plasmático
    evidencia CHAR(1),                -- Evidenciado Por
    plaq_menor CHAR(7),               -- Plaquetas Menor
    con_fhd CHAR(1),                  -- Caso de FHD
    complica CHAR(1),                 -- Caso de Dengue com Complicações
    tp_sistema CHAR(1),               -- Tipo de Sistema
    nduplic_n CHAR(1),                -- Não Listar/Não Contar
    dt_digita DATE,                   -- Data da Digitação
    cs_flxret CHAR(1),                -- Fluxo de Retorno
    flxrecebi CHAR(7),                -- Recebido por Fluxo de Retorno
    migrado_w CHAR(1)                 -- Identifica Migração
);

-- NOTA DE DOCUMENTAÇÃO:
-- A tabela temporária para a Classificação Brasileira de Ocupações (ocupacao) 
-- foi omitida desta fase pois seus dados brutos de origem já se encontram 
-- estruturalmente normalizados e prontos para inserção direta na tabela final.