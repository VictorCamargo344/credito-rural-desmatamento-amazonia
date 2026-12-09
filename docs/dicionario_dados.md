# Dicionário de dados

Este documento descreve as bases geradas pelo projeto. A base analítica principal é `base_analitica.rds`; a base de quebras (`credito_quebras.rds`) é usada nas tabelas por finalidade, porte, tipo de instituição e atividade.

As bases ficam em `data/processed/` e não estão no repositório: são geradas pelos scripts (ver README). As decisões por trás de cada variável estão em `docs/decisoes.md`.

## Fontes

| Fonte | Tabela (Base dos Dados, via BigQuery) | Uso no projeto |
|---|---|---|
| Sicor (Banco Central) | `br_bcb_sicor.operacao` | Valor, contrato, finalidade, porte e instituição de cada operação |
| Sicor (Banco Central) | `br_bcb_sicor.recurso_publico_complemento_operacao` | Município de cada operação com recursos públicos ou controlados |
| Sicor (Banco Central) | `br_bcb_sicor.empreendimento` | Tradução do código do empreendimento em finalidade e atividade |
| Sicor (Banco Central) | `br_bcb_sicor.instituicao_financeira` | Segmento da instituição financeira |
| Sicor (Banco Central) | `br_bcb_sicor.dicionario` | Tradução do código da categoria do emitente (porte) |
| Prodes (INPE) | `br_inpe_prodes.municipio_bioma` | Área desmatada acumulada por município, bioma e ano |
| IBGE | `br_bd_diretorios_brasil.municipio` | Lista de municípios da Amazônia Legal |

## Unidade de observação e cobertura

- **Unidade:** município-ano.
- **Municípios:** 772 da Amazônia Legal (lista IBGE de 2024, sem Boa Esperança do Norte, instalado em 2025).
- **Período:** 2013 a 2023 (11 anos). A base analítica tem 772 × 11 = 8.492 linhas.
- **Universo de crédito:** crédito rural com recursos públicos ou controlados (entre as tabelas do Sicor na Base dos Dados, o único conjunto com o município da operação).

## `base_analitica.rds`

Gerada por `scripts/04_base_analitica.R`, a partir das bases dos scripts 02 e 03. Uma linha por município-ano.

| Variável | Tipo | Unidade | Definição | Origem |
|---|---|---|---|---|
| `ano` | inteiro | ano | Ano civil de emissão do crédito (2013–2023) | Sicor (`operacao.ano_emissao`) |
| `id_municipio` | texto | código | Código IBGE do município, 7 dígitos | Sicor (complemento) e IBGE |
| `valor_total` | numérico | R$ nominais | Soma de `valor_parcela_credito` de todas as ordens contratadas no município e no ano. Zero quando não houve operação | Sicor (`operacao`) |
| `n_contratos` | inteiro | contratos | Número de contratos distintos (`id_referencia_bacen`) no município e no ano. Zero quando não houve operação | Sicor (`operacao`) |
| `desmatado_acumulado` | numérico | km² | Área desmatada acumulada até o ano, somada entre os biomas do município | Prodes (`desmatado`) |
| `area_total` | numérico | km² | Área do município, somada entre biomas | Prodes (`area_total`) |
| `desmatamento_ano` | numérico | km² | Desmatamento do ano Prodes: `desmatado_acumulado` do ano menos o do ano anterior | Calculado (script 03) |
| `desmatamento_media_3a` | numérico | km² por ano | Média de `desmatamento_ano` nos anos Prodes t−2, t−1 e t (medida absoluta de desmatamento recente) | Calculado (script 03) |
| `desmatamento_rel_3a` | numérico | fração da área por ano | `desmatamento_media_3a` ÷ `area_total` (medida relativa de desmatamento recente; 0,0048 = 0,48% da área por ano) | Calculado (script 04) |
| `exposto_rel` | lógico | TRUE/FALSE | TRUE se `desmatamento_rel_3a` está acima do seu percentil 75 (limiar fixo para todo o período = 0,48% da área por ano). Definição principal de exposição | Calculado (script 04) |
| `exposto_abs` | lógico | TRUE/FALSE | TRUE se `desmatamento_media_3a` está acima do seu percentil 75 (limiar fixo para todo o período = 17,0 km² por ano). Definição alternativa de exposição | Calculado (script 04) |

**Observações:**
- O ano Prodes t vai de agosto de t−1 a julho de t; a janela de 3 anos do crédito do ano t cobre de agosto de t−3 a julho de t.
- Os limiares de exposição são calculados uma única vez com todos os municípios-ano de 2013–2023 e aplicados a todo o período.
- Valores em reais são nominais (sem correção pela inflação).

## `credito_quebras.rds`

Gerada por `scripts/05_credito_quebras.R`. Uma linha por combinação de município, ano, finalidade, atividade, porte e segmento da instituição (76.153 linhas). A soma de `valor_total` é igual à da base analítica.

| Variável | Tipo | Unidade | Definição | Origem |
|---|---|---|---|---|
| `ano` | inteiro | ano | Ano civil de emissão do crédito | Sicor (`operacao.ano_emissao`) |
| `id_municipio` | texto | código | Código IBGE do município, 7 dígitos | Sicor (complemento) |
| `finalidade` | texto | categoria | Custeio, Investimento, Comercialização ou Industrialização | Sicor (`empreendimento.finalidade`) |
| `atividade` | texto | categoria | Agrícola ou Pecuário(a) | Sicor (`empreendimento.atividade`) |
| `id_categoria_emitente` | texto | código | Código da categoria do tomador do crédito | Sicor (`operacao`) |
| `segmento` | texto | categoria | Segmento da instituição financeira (ex.: BANCO PÚBLICO) | Sicor (`instituicao_financeira.segmento`) |
| `valor_total` | numérico | R$ nominais | Soma de `valor_parcela_credito` na combinação | Sicor (`operacao`) |
| `n_contratos` | inteiro | contratos | Contratos distintos na combinação. Um contrato com ordens de finalidades diferentes conta em cada uma | Sicor (`operacao`) |
| `porte` | texto | categoria | Pequeno (2222), Médio (3333), Grande (4444); demais códigos (repasses a cooperativas e categoria genérica) = "Não classificado" | Calculado (script 05) |
| `tipo_instituicao` | texto | categoria | Banco público; Banco privado; Cooperativa (cooperativa de crédito e banco cooperativo); Outros (banco de desenvolvimento e sociedade de crédito) | Calculado (script 05) |

**Observação:** as categorias não classificadas somam menos de 0,2% do crédito (porte "Não classificado": 0,16%; instituição "Outros": 0,19%; sem finalidade: 0%).
