# Modelagem Transacional e Camada Analítica para Vigilância Epidemiológica da Dengue (SINAN/IBGE)

Este repositório contém a documentação estrutural, scripts de engenharia de dados (ETL/ELT) e consultas analíticas desenvolvidas para o meu Trabalho de Conclusão de Curso (TCC). O objetivo do projeto é coletar dados brutos de notificações de Dengue, dados demográficos, ocupacionais e geográficos do Brasil, tratá-los e normalizá-los na Terceira Forma Normal (3FN), construindo uma camada otimizada para Ciência de Dados.

---

## Contexto do Projeto

O Sistema de Informação de Agravos de Notificação (SINAN) gerencia as notificações de doenças compulsórias no Brasil. Contudo, os dados brutos são fornecidos de forma desnormalizada e em tabelas massivas. Este projeto aplica conceitos de modelagem dimensional e relacional para estruturar essas informações no ecossistema PostgreSQL, permitindo a transposição de matrizes clínicas e o cálculo ágil de indicadores fundamentais, como taxas de incidência por 100 mil habitantes, perfis ocupacionais e séries temporais.

---

## Fontes de Dados Utilizadas

O ecossistema do banco de dados foi alimentado e integrado a partir de quatro fontes de dados oficiais e abertas:

1. **Notificações Epidemiológicas (SINAN/MS):** Microdados individuais de Dengue do ano de 2025 (`DENGBR25.csv`) e seu respectivo dicionário estrutural. Obtidos via [Portal de Dados Abertos da Saúde](https://dadosabertos.saude.gov.br/dataset/arboviroses-dengue).
2. **Estrutura Territorial (IBGE):** Dados de malha municipal e hierarquia regional brasileira baseados no ano de 2024 (`RELATORIO_DTB_BRASIL_2024_MUNICIPIOS.xls`). Extraídos do [Portal do IBGE](https://www.ibge.gov.br/explica/codigos-dos-municipios.php).
3. **Estimativas Populacionais (IBGE):** Projeções e volumes populacionais dos municípios para o ano de 2025 (`POP2025_20260113.xls`), fundamentais para o cálculo de taxas de incidência. Extraídos do [Portal do IBGE](https://www.ibge.gov.br/estatisticas/sociais/populacao/9103-estimativas-de-populacao.html?=&t=downloads).
4. **Classificação Brasileira de Ocupações (CBO/MTE):** Base contendo dicionários de perfis e códigos profissionais (`cbo2002-ocupacao.csv`). Coletados via [Portal de Dados Abertos do Governo Federal](https://www.gov.br/trabalho-e-emprego/pt-br/assuntos/cbo/servicos/downloads/downloads).

---

## 📐 Modelo Relacional do Banco de Dados (3FN)

Em virtude da elevada quantidade de tabelas e da presença da tabela temporária de *staging* com mais de 100 colunas desnormalizadas, o Diagrama de Entidade-Relacionamento (ERD) completo foi exportado nativamente via **ERD Tool do pgAdmin**.

> 💡 **Dica:** Para visualizar todas as 29 tabelas, chaves primárias e relacionamentos com capacidade de zoom e navegação em alta definição, abra a imagem disponível no repositório.

![Modelo Relacional ERD](./docs/modelo_relacional_erd.jpg)

---

## Estrutura do Repositório

O projeto está organizado de maneira sequencial e lógica para reprodução do ambiente:

```text
.
├── docs/
│   └── modelo_relacional_erd.jpg        # Diagrama de Entidade-Relacionamento (ERD) exportado do pgAdmin
├── de_staging_para_producao/
│   ├── 01_tabelas_temporarias.sql        # Criação da Staging Area (Dados brutos)
│   ├── 02_tabelas_normalizadas.sql       # Schema definitivo na 3FN com chaves e restrições
│   └── 03_scripts_transformacao_carga.sql # Processo de ETL/ELT e higienização dos dados
├── camada_analitica_e_indices/
│   └── 04_indices_performance_e_view.sql # Índices transacionais e Materialized View (Fato)
└── consultas_ciencia_dados/
    └── 05_analises_epidemiologicas.sql   # Queries analíticas (Incidência, Séries temporais, CBO e Correlação)