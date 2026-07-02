-- ==============================================================================
-- SCRIPT 03: SCRIPTS DE TRANSFORMAÇÃO E CARGA (ETL / ELT)
-- OBJETIVO: Higienizar, transformar e transferir os dados das tabelas de staging
--           para as tabelas relacionais definitivas na 3FN.
-- ==============================================================================

-- ==============================================================================
-- FASE 1: CARGA DAS TABELAS DE DICIONÁRIO / CADASTROS AUXILIARES
-- ==============================================================================

-- 1. Unidades Federativas (Estados)
INSERT INTO unidade_federativa (cod_uf, nome_uf)
SELECT DISTINCT cod_uf, nome_uf
FROM temp_municipio;[cite: 3]

-- 2. Regiões Geográficas Intermediárias
INSERT INTO regiao_geo_intermediaria (cod_regiao_geo_intermed, cod_uf, nome_regiao_geo_intermed)
SELECT DISTINCT cod_regiao_geo_intermed, cod_uf, nome_regiao_geo_intermed
FROM temp_municipio;[cite: 3]

-- 3. Regiões Geográficas Imediatas
INSERT INTO regiao_geo_imediata (cod_regiao_geo_imediata, cod_regiao_geo_intermed, nome_regiao_geo_imediata)
SELECT DISTINCT cod_regiao_geo_imediata, cod_regiao_geo_intermed, nome_regiao_geo_imediata
FROM temp_municipio;[cite: 3]

-- 4. Municípios (com geração nativa da chave de 6 dígitos do SINAN)
INSERT INTO municipio (cod_municipio_completo, cod_uf, cod_regiao_geo_imediata, cod_municipio, nome_municipio, id_municip)
SELECT DISTINCT
    cod_municipio_completo, 
    cod_uf, 
    cod_regiao_geo_imediata, 
    cod_municipio, 
    nome_municipio,
    LEFT(cod_municipio_completo, 6) AS id_municip -- Transforma o código IBGE de 7 para 6 dígitos de forma nativa
FROM temp_municipio;[cite: 1, 3, 4]

-- 5. População dos Municípios (Higienização de texto para numérico)
INSERT INTO municipio_populacao (cod_municipio_completo, data_referencia, populacao_estimada)
SELECT
    lpad(regexp_replace(cod_uf, '\D', '', 'g'), 2, '0')
    || lpad(regexp_replace(cod_municipio, '\D', '', 'g'), 5, '0')      AS cod_municipio_completo,
    DATE '2025-07-01'                                                  AS data_referencia,
    NULLIF(regexp_replace(populacao, '\D', '', 'g'), '')::INTEGER      AS populacao_estimada
FROM temp_municipio_populacao
WHERE NULLIF(regexp_replace(populacao, '\D', '', 'g'), '') IS NOT NULL;[cite: 3]

-- 6. Sexo (Carga estática de domínio)
INSERT INTO sexo (codigo, descricao) VALUES
('M', 'Masculino'),
('F', 'Feminino'),
('I', 'Ignorado');[cite: 1, 4]

-- 7. Sintomas (Carga estática de domínio)
INSERT INTO tipo_sintoma (codigo, descricao) VALUES
('febre', 'Febre'), ('mialgia', 'Mialgia'), ('cefaleia', 'Cefaleia'),
('exantema', 'Exantema'), ('vomito', 'Vômito'), ('nausea', 'Náusea'),
('dor_costas', 'Dor nas costas'), ('conjuntvit', 'Conjuntivite'),
('artrite', 'Artrite'), ('artralgia', 'Artralgia'), ('petequia_n', 'Petéquias'),
('leucopenia', 'Leucopenia'), ('laco', 'Prova do laço'), ('dor_retro', 'Dor retro-orbital');[cite: 1, 3]

-- 8. Comorbidades (Carga estática de domínio)
INSERT INTO tipo_comorbidade (codigo, descricao) VALUES
('diabetes', 'Diabetes'), ('hematolog', 'Doenças hematológicas'),
('hepatopat', 'Hepatopatias'), ('renal', 'Doença renal crônica'),
('hipertensa', 'Hipertensão arterial'), ('acido_pept', 'Doença ácido péptica'),
('auto_imune', 'Doenças autoimunes');[cite: 1, 3]

-- 9. Sinais de Alarme (Carga estática de domínio)
INSERT INTO tipo_sinal_alarme (codigo, descricao) VALUES
('alrm_hipot', 'Hipotensão'), ('alrm_plaq', 'Queda abrupta de plaquetas'),
('alrm_vom', 'Vômitos persistentes'), ('alrm_sang', 'Sangramento de mucosa/outras hemorragias'),
('alrm_hemat', 'Aumento de hematócrito'), ('alrm_abdom', 'Dor abdominal'),
('alrm_letar', 'Letargia ou irritabilidade'), ('alrm_hepat', 'Hepatomegalia'),
('alrm_liq', 'Acúmulo de líquidos');[cite: 1, 3]

-- 10. Critérios de Gravidade (Carga estática de domínio)
INSERT INTO tipo_criterio_gravidade (codigo, descricao) VALUES
('grav_pulso', 'Pulso débil ou indetectável'), ('grav_conv', 'PA convergente'),
('grav_ench', 'Tempo de enchimento capilar'), ('grav_insuf', 'Acúmulo de líquidos com insuficiência respiratória'),
('grav_taqui', 'Taquicardia'), ('grav_extre', 'Extremidades frias'),
('grav_hipot', 'Hipotensão arterial em fase tardia'), ('grav_hemat', 'Hematêmese'),
('grav_melen', 'Melena'), ('grav_metro', 'Metrorragia volumosa'),
('grav_sang', 'Sangramento do SNC'), ('grav_ast', 'AST/ALT > 1000'),
('grav_mioc', 'Miocardite'), ('grav_consc', 'Alteração da consciência'),
('grav_orgao', 'Outros órgãos');[cite: 1, 3]

-- 11. Manifestações Hemorrágicas (Carga estática de domínio)
INSERT INTO tipo_manifestacao_hemorragica (codigo, descricao) VALUES
('epistaxe', 'Epistaxe'), ('gengivo', 'Gengivorragia'), ('metro', 'Metrorragia'),
('petequias', 'Petéquias'), ('hematura', 'Hematúria'), ('sangram', 'Sangramento gastrointestinal'),
('laco_n', 'Prova do laço positiva'), ('plasmatico', 'Extravasamento plasmático'),
('evidencia', 'Evidenciado por');[cite: 1, 3]

-- 12. Tipos de Exame (Carga estática de domínio)
INSERT INTO tipo_exame (codigo, descricao) VALUES
('dt_chik_s1', 'Sorologia Chikungunya - Soro 1'), ('dt_chik_s2', 'Sorologia Chikungunya - Soro 2'),
('dt_prnt',    'PRNT'),                          ('dt_soro',    'Sorologia Dengue'),
('dt_ns1',     'NS1'),                           ('dt_viral',   'Isolamento viral'),
('dt_pcr',     'RT-PCR'),                        ('histopa_n',  'Histopatologia'),
('imunoh_n',   'Imunohistoquímica');[cite: 1, 3]


-- ==============================================================================
-- FASE 2: CARGA DO NÚCLEO TRANSAÇÃO DA NOTIFICAÇÃO (SINAN)
-- ==============================================================================

-- 1. Notificação Mãe
INSERT INTO notificacao_dengue (
    id_temp, tp_not, id_agravo, dt_notific, dt_sin_pri, sem_not, nu_ano, sem_pri,
    dt_invest, classi_fin, criterio, evolucao, dt_obito, dt_encerra, hospitaliz,
    doenca_tra, clinic_chik, tp_sistema, nduplic_n, dt_digita, cs_flxret, flxrecebi, migrado_w
)
SELECT
    t.id_temp, t.tp_not, t.id_agravo, t.dt_notific, t.dt_sin_pri, t.sem_not, t.nu_ano, t.sem_pri,
    t.dt_invest, t.classi_fin, t.criterio, t.evolucao, t.dt_obito, t.dt_encerra, t.hospitaliz,
    t.doenca_tra, t.clinic_chik, t.tp_sistema, t.nduplic_n, t.dt_digita, t.cs_flxret, t.flxrecebi, t.migrado_w
FROM temp_notificacoes_dengue t;[cite: 1, 3]

-- 2. Pessoa Notificada (Tratando higienização do código CBO inexistente ou inválido)
INSERT INTO notificacao_pessoa (id_notificacao, ano_nasc, nu_idade_n, cs_sexo, cs_gestant, cs_raca, cs_escol_n, id_ocupa_n)
SELECT
    n.id_notificacao,
    t.ano_nasc,
    t.nu_idade_n,
    t.cs_sexo,
    t.cs_gestant,
    t.cs_raca,
    t.cs_escol_n,
    -- Converte apenas strings puramente numéricas que possuam correspondência real na tabela ocupacao
    CASE 
        WHEN t.id_ocupa_n ~ '^[0-9]+$' AND t.id_ocupa_n::INTEGER IN (SELECT cod_ocupacao FROM ocupacao) 
        THEN t.id_ocupa_n::INTEGER 
        ELSE NULL 
    END AS id_ocupa_n
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp;[cite: 1, 3, 4]

-- 3. Local da Notificação
INSERT INTO notificacao_local (id_notificacao, sg_uf_not, id_municip, id_regiona, id_unidade)
SELECT n.id_notificacao, t.sg_uf_not, t.id_municip, t.id_regiona, t.id_unidade
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp;[cite: 1, 3]

-- 4. Residência do Paciente (Valida integridade do local contra dicionário geográfico)
INSERT INTO notificacao_residencia (id_notificacao, sg_uf, id_mn_resi, id_rg_resi, id_pais)
SELECT n.id_notificacao, t.sg_uf, t.id_mn_resi, t.id_rg_resi, t.id_pais
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
WHERE t.id_mn_resi IN (SELECT id_municip FROM municipio);[cite: 1]

-- 5. Internações Hospitalares
INSERT INTO notificacao_internacao (id_notificacao, dt_interna, uf_internacao, municipio_internacao)
SELECT n.id_notificacao, t.dt_interna, t.uf, t.municipio
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
WHERE t.hospitaliz = '1'
   OR t.dt_interna IS NOT NULL
   OR t.uf IS NOT NULL
   OR t.municipio IS NOT NULL;[cite: 1, 3]

-- 6. Fonte Provável de Infecção
INSERT INTO notificacao_fonte_infeccao (id_notificacao, tpautocto, coufinf, copaisinf, comuninf)
SELECT n.id_notificacao, t.tpautocto, t.coufinf, t.copaisinf, t.comuninf
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
WHERE t.tpautocto IS NOT NULL
   OR t.coufinf IS NOT NULL
   OR t.copaisinf IS NOT NULL
   OR t.comuninf IS NOT NULL;[cite: 1, 3]


-- ==============================================================================
-- FASE 3: DESNORMALIZAÇÃO DE MATRIZES CLÍNICAS (PIVOT PARSING VIA LATERAL VALUES)
-- ==============================================================================

-- 1. Pivoteamento de Sintomas
INSERT INTO notificacao_sintoma (id_notificacao, id_tipo_sintoma, valor)
SELECT n.id_notificacao, ts.id_tipo_sintoma, v.valor
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
CROSS JOIN LATERAL (
    VALUES
        ('febre', t.febre), ('mialgia', t.mialgia), ('cefaleia', t.cefaleia),
        ('exantema', t.exantema), ('vomito', t.vomito), ('nausea', t.nausea),
        ('dor_costas', t.dor_costas), ('conjuntvit', t.conjuntvit), ('artrite', t.artrite),
        ('artralgia', t.artralgia), ('petequia_n', t.petequia_n), ('leucopenia', t.leucopenia),
        ('laco', t.laco), ('dor_retro', t.dor_retro)
) AS v(codigo, valor)
JOIN tipo_sintoma ts ON ts.codigo = v.codigo
WHERE v.valor IS NOT NULL;[cite: 1, 3]

-- 2. Pivoteamento de Comorbidades
INSERT INTO notificacao_comorbidade (id_notificacao, id_tipo_comorbidade, valor)
SELECT n.id_notificacao, tc.id_tipo_comorbidade, v.valor
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
CROSS JOIN LATERAL (
    VALUES
        ('diabetes', t.diabetes), ('hematolog', t.hematolog), ('hepatopat', t.hepatopat),
        ('renal', t.renal), ('hipertensa', t.hipertensa), ('acido_pept', t.acido_pept),
        ('auto_imune', t.auto_imune)
) AS v(codigo, valor)
JOIN tipo_comorbidade tc ON tc.codigo = v.codigo
WHERE v.valor IS NOT NULL;[cite: 1, 3]

-- 3. Pivoteamento de Sinais de Alarme
INSERT INTO notificacao_sinal_alarme (id_notificacao, id_tipo_sinal_alarme, valor)
SELECT n.id_notificacao, tsa.id_tipo_sinal_alarme, v.valor
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
CROSS JOIN LATERAL (
    VALUES
        ('alrm_hipot', t.alrm_hipot), ('alrm_plaq', t.alrm_plaq), ('alrm_vom', t.alrm_vom),
        ('alrm_sang', t.alrm_sang), ('alrm_hemat', t.alrm_hemat), ('alrm_abdom', t.alrm_abdom),
        ('alrm_letar', t.alrm_letar), ('alrm_hepat', t.alrm_hepat), ('alrm_liq', t.alrm_liq)
) AS v(codigo, valor)
JOIN tipo_sinal_alarme tsa ON tsa.codigo = v.codigo
WHERE v.valor IS NOT NULL;[cite: 1, 3]

-- 4. Eventos de Alarme (Temporal)
INSERT INTO notificacao_evento_alarme (id_notificacao, dt_alarm)
SELECT n.id_notificacao, t.dt_alarm
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
WHERE t.dt_alarm IS NOT NULL;[cite: 1, 3]

-- 5. Pivoteamento de Critérios de Gravidade
INSERT INTO notificacao_criterio_gravidade (id_notificacao, id_tipo_criterio_gravidade, valor)
SELECT n.id_notificacao, tg.id_tipo_criterio_gravidade, v.valor
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
CROSS JOIN LATERAL (
    VALUES
        ('grav_pulso', t.grav_pulso), ('grav_conv', t.grav_conv), ('grav_ench', t.grav_ench),
        ('grav_insuf', t.grav_insuf), ('grav_taqui', t.grav_taqui), ('grav_extre', t.grav_extre),
        ('grav_hipot', t.grav_hipot), ('grav_hemat', t.grav_hemat), ('grav_melen', t.grav_melen),
        ('grav_metro', t.grav_metro), ('grav_sang', t.grav_sang), ('grav_ast', t.grav_ast),
        ('grav_mioc', t.grav_mioc), ('grav_consc', t.grav_consc), ('grav_orgao', t.grav_orgao)
) AS v(codigo, valor)
JOIN tipo_criterio_gravidade tg ON tg.codigo = v.codigo
WHERE v.valor IS NOT NULL;[cite: 1, 3]

-- 6. Eventos de Gravidade (Temporal)
INSERT INTO notificacao_evento_gravidade (id_notificacao, dt_grav)
SELECT n.id_notificacao, t.dt_grav
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
WHERE t.dt_grav IS NOT NULL;[cite: 1, 3]

-- 7. Pivoteamento de Manifestações Hemorrágicas
INSERT INTO notificacao_manifestacao_hemorragica (id_notificacao, id_tipo_manifestacao, valor)
SELECT n.id_notificacao, tmh.id_tipo_manifestacao, v.valor
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
CROSS JOIN LATERAL (
    VALUES
        ('epistaxe', t.epistaxe), ('gengivo', t.gengivo), ('metro', t.metro),
        ('petequias', t.petequias), ('hematura', t.hematura), ('sangram', t.sangram),
        ('laco_n', t.laco_n), ('plasmatico', t.plasmatico), ('evidencia', t.evidencia)
) AS v(codigo, valor)
JOIN tipo_manifestacao_hemorragica tmh ON tmh.codigo = v.codigo
WHERE v.valor IS NOT NULL;[cite: 1, 3]

-- 8. Resumos de Manifestações Hemorrágicas
INSERT INTO notificacao_hemorragica_resumo (id_notificacao, mani_hemor, plaq_menor, con_fhd, complica)
SELECT n.id_notificacao, t.mani_hemor, t.plaq_menor, t.con_fhd, t.complica
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
WHERE t.mani_hemor IS NOT NULL
   OR t.plaq_menor IS NOT NULL
   OR t.con_fhd IS NOT NULL
   OR t.complica IS NOT NULL;[cite: 1, 3]

-- 9. Matriz Unificada de Exames Laboratoriais
INSERT INTO notificacao_exame (id_notificacao, id_tipo_exame, data_coleta, resultado, sorotipo)
SELECT n.id_notificacao, te.id_tipo_exame, v.data_coleta, v.resultado, v.sorotipo
FROM temp_notificacoes_dengue t
JOIN notificacao_dengue n ON n.id_temp = t.id_temp
CROSS JOIN LATERAL (
    VALUES
        ('dt_chik_s1', t.dt_chik_s1, t.res_chiks1, NULL::VARCHAR(1)),
        ('dt_chik_s2', t.dt_chik_s2, t.res_chiks2, NULL::VARCHAR(1)),
        ('dt_prnt',    t.dt_prnt,    t.resul_prnt, NULL::VARCHAR(1)),
        ('dt_soro',    t.dt_soro,    t.resul_soro, NULL::VARCHAR(1)),
        ('dt_ns1',     t.dt_ns1,     t.resul_ns1,  NULL::VARCHAR(1)),
        ('dt_viral',   t.dt_viral,   t.resul_vi_n, t.sorotipo),
        ('dt_pcr',     t.dt_pcr,     t.resul_pcr_, t.sorotipo),
        ('histopa_n',  NULL::DATE,   t.histopa_n,  NULL::VARCHAR(1)),
        ('imunoh_n',   NULL::DATE,   t.imunoh_n,   NULL::VARCHAR(1))
) AS v(codigo, data_coleta, resultado, sorotipo)
JOIN tipo_exame te ON te.codigo = v.codigo
WHERE v.data_coleta IS NOT NULL
   OR v.resultado IS NOT NULL
   OR v.sorotipo IS NOT NULL;[cite: 1, 3]