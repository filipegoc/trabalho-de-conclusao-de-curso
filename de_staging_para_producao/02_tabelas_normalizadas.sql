-- ==============================================================================
-- SCRIPT 02: CRIAÇÃO DO SCHEMA DEFINITIVO NORMALIZADO (3FN)
-- OBJETIVO: Criar a estrutura final de tabelas relacionais com restrições de
--           integridade (PK, FK, UNIQUE e CHECK) otimizadas para produção.
-- ==============================================================================

-- ==============================================================================
-- DOMÍNIO 1: MALHA TERRITORIAL E DADOS DEMOGRÁFICOS (IBGE)
-- ==============================================================================

CREATE TABLE unidade_federativa (
    cod_uf CHAR(2) PRIMARY KEY,
    nome_uf TEXT NOT NULL
);

CREATE TABLE regiao_geo_intermediaria (
    cod_regiao_geo_intermed CHAR(4) PRIMARY KEY,
    cod_uf CHAR(2) NOT NULL REFERENCES unidade_federativa (cod_uf),
    nome_regiao_geo_intermed TEXT NOT NULL
);

CREATE TABLE regiao_geo_imediata (
    cod_regiao_geo_imediata CHAR(6) PRIMARY KEY,
    cod_regiao_geo_intermed CHAR(4) NOT NULL REFERENCES regiao_geo_intermediaria (cod_regiao_geo_intermed),
    nome_regiao_geo_imediata TEXT NOT NULL
);

CREATE TABLE municipio (
    cod_municipio_completo CHAR(7) PRIMARY KEY,
    cod_uf CHAR(2) NOT NULL REFERENCES unidade_federativa (cod_uf),
    cod_regiao_geo_imediata CHAR(6) NOT NULL REFERENCES regiao_geo_imediata (cod_regiao_geo_imediata),
    cod_municipio CHAR(5) NOT NULL,
    nome_municipio TEXT NOT NULL,
    id_municip CHAR(6) UNIQUE -- Código de 6 dígitos utilizado pelo SINAN
);

CREATE TABLE municipio_populacao (
    cod_municipio_completo CHAR(7) NOT NULL REFERENCES municipio (cod_municipio_completo),
    data_referencia DATE NOT NULL,
    populacao_estimada INTEGER NOT NULL CHECK (populacao_estimada >= 0),
    PRIMARY KEY (cod_municipio_completo, data_referencia)
);

-- ==============================================================================
-- DOMÍNIO 2: ATRIBUTOS E TABELAS DE DICIONÁRIO (DOMÍNIOS)
-- ==============================================================================

CREATE TABLE ocupacao (
    cod_ocupacao INTEGER PRIMARY KEY, -- Tipo nativo definitivo como INTEGER
    titulo_ocupacao TEXT NOT NULL
);

CREATE TABLE sexo (
    codigo CHAR(1) PRIMARY KEY,
    descricao TEXT NOT NULL
);

CREATE TABLE tipo_sintoma (
    id_tipo_sintoma SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    descricao VARCHAR(100) NOT NULL
);

CREATE TABLE tipo_comorbidade (
    id_tipo_comorbidade SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    descricao VARCHAR(100) NOT NULL
);

CREATE TABLE tipo_sinal_alarme (
    id_tipo_sinal_alarme SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    descricao VARCHAR(120) NOT NULL
);

CREATE TABLE tipo_criterio_gravidade (
    id_tipo_criterio_gravidade SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    descricao VARCHAR(150) NOT NULL
);

CREATE TABLE tipo_manifestacao_hemorragica (
    id_tipo_manifestacao SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    descricao VARCHAR(100) NOT NULL
);

CREATE TABLE tipo_exame (
    id_tipo_exame SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    descricao VARCHAR(120) NOT NULL
);

-- ==============================================================================
-- DOMÍNIO 3: NÚCLEO DA NOTIFICAÇÃO EPIDEMIOLÓGICA
-- ==============================================================================

CREATE TABLE notificacao_dengue (
    id_notificacao BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_temp BIGINT NOT NULL UNIQUE REFERENCES temp_notificacoes_dengue (id_temp),
    tp_not VARCHAR(1) NOT NULL,
    id_agravo VARCHAR(5) NOT NULL,
    dt_notific DATE NOT NULL,
    dt_sin_pri DATE NOT NULL,
    sem_not VARCHAR(6),
    nu_ano VARCHAR(4),
    sem_pri VARCHAR(6),
    dt_invest DATE,
    classi_fin VARCHAR(2),
    criterio VARCHAR(1),
    evolucao VARCHAR(1),
    dt_obito DATE,
    dt_encerra DATE,
    hospitaliz VARCHAR(1),
    doenca_tra VARCHAR(1),
    clinic_chik VARCHAR(1),
    tp_sistema VARCHAR(1),
    nduplic_n VARCHAR(1),
    dt_digita DATE,
    cs_flxret VARCHAR(1),
    flxrecebi VARCHAR(7),
    migrado_w VARCHAR(1),
    CONSTRAINT ck_notificacao_datas CHECK (dt_sin_pri <= dt_notific)
);

CREATE TABLE notificacao_pessoa (
    id_notificacao BIGINT PRIMARY KEY REFERENCES notificacao_dengue (id_notificacao),
    ano_nasc VARCHAR(4),
    nu_idade_n NUMERIC(4),
    cs_sexo VARCHAR(1) REFERENCES sexo (codigo),
    cs_gestant VARCHAR(1),
    cs_raca VARCHAR(1),
    cs_escol_n VARCHAR(2),
    id_ocupa_n INTEGER REFERENCES ocupacao (cod_ocupacao) -- Corrigido para INTEGER de forma nativa
);

CREATE TABLE notificacao_local (
    id_notificacao BIGINT PRIMARY KEY REFERENCES notificacao_dengue (id_notificacao),
    sg_uf_not VARCHAR(2),
    id_municip CHAR(6) REFERENCES municipio (id_municip), -- Vinculado à chave de 6 dígitos do SINAN
    id_regiona VARCHAR(8),
    id_unidade VARCHAR(7)
);

CREATE TABLE notificacao_residencia (
    id_notificacao BIGINT PRIMARY KEY REFERENCES notificacao_dengue (id_notificacao),
    sg_uf VARCHAR(2),
    id_mn_resi CHAR(6) REFERENCES municipio (id_municip), -- Vinculado à chave de 6 dígitos do SINAN
    id_rg_resi VARCHAR(8),
    id_pais VARCHAR(4)
);

CREATE TABLE notificacao_internacao (
    id_notificacao BIGINT PRIMARY KEY REFERENCES notificacao_dengue (id_notificacao),
    dt_interna DATE,
    uf_internacao VARCHAR(2),
    municipio_internacao VARCHAR(6)
);

CREATE TABLE notificacao_fonte_infeccao (
    id_notificacao BIGINT PRIMARY KEY REFERENCES notificacao_dengue (id_notificacao),
    tpautocto VARCHAR(1),
    coufinf VARCHAR(2),
    copaisinf VARCHAR(4),
    comuninf VARCHAR(6)
);

-- ==============================================================================
-- DOMÍNIO 4: MATRIZES CLÍNICAS PIVOTEADAS (RELAÇÕES N:M)
-- ==============================================================================

CREATE TABLE notificacao_sintoma (
    id_notificacao BIGINT NOT NULL REFERENCES notificacao_dengue (id_notificacao),
    id_tipo_sintoma SMALLINT NOT NULL REFERENCES tipo_sintoma (id_tipo_sintoma),
    valor VARCHAR(1) NOT NULL,
    PRIMARY KEY (id_notificacao, id_tipo_sintoma)
);

CREATE TABLE notificacao_comorbidade (
    id_notificacao BIGINT NOT NULL REFERENCES notificacao_dengue (id_notificacao),
    id_tipo_comorbidade SMALLINT NOT NULL REFERENCES tipo_comorbidade (id_tipo_comorbidade),
    valor VARCHAR(1) NOT NULL,
    PRIMARY KEY (id_notificacao, id_tipo_comorbidade)
);

CREATE TABLE notificacao_sinal_alarme (
    id_notificacao BIGINT NOT NULL REFERENCES notificacao_dengue (id_notificacao),
    id_tipo_sinal_alarme SMALLINT NOT NULL REFERENCES tipo_sinal_alarme (id_tipo_sinal_alarme),
    valor VARCHAR(1) NOT NULL,
    PRIMARY KEY (id_notificacao, id_tipo_sinal_alarme)
);

CREATE TABLE notificacao_evento_alarme (
    id_notificacao BIGINT PRIMARY KEY REFERENCES notificacao_dengue (id_notificacao),
    dt_alarm DATE
);

CREATE TABLE notificacao_criterio_gravidade (
    id_notificacao BIGINT NOT NULL REFERENCES notificacao_dengue (id_notificacao),
    id_tipo_criterio_gravidade SMALLINT NOT NULL REFERENCES tipo_criterio_gravidade (id_tipo_criterio_gravidade),
    valor VARCHAR(1) NOT NULL,
    PRIMARY KEY (id_notificacao, id_tipo_criterio_gravidade)
);

CREATE TABLE notificacao_evento_gravidade (
    id_notificacao BIGINT PRIMARY KEY REFERENCES notificacao_dengue (id_notificacao),
    dt_grav DATE
);

CREATE TABLE notificacao_manifestacao_hemorragica (
    id_notificacao BIGINT NOT NULL REFERENCES notificacao_dengue (id_notificacao),
    id_tipo_manifestacao SMALLINT NOT NULL REFERENCES tipo_manifestacao_hemorragica (id_tipo_manifestacao),
    valor VARCHAR(1) NOT NULL,
    PRIMARY KEY (id_notificacao, id_tipo_manifestacao)
);

CREATE TABLE notificacao_hemorragica_resumo (
    id_notificacao BIGINT PRIMARY KEY REFERENCES notificacao_dengue (id_notificacao),
    mani_hemor VARCHAR(1),
    plaq_menor VARCHAR(7),
    con_fhd VARCHAR(1),
    complica VARCHAR(1)
);

CREATE TABLE notificacao_exame (
    id_exame BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_notificacao BIGINT NOT NULL REFERENCES notificacao_dengue (id_notificacao),
    id_tipo_exame SMALLINT NOT NULL REFERENCES tipo_exame (id_tipo_exame),
    data_coleta DATE,
    resultado VARCHAR(1),
    sorotipo VARCHAR(1)
);