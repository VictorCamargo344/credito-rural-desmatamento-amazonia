# 07_estimacao.R
# Estima a associação entre desmatamento recente e crédito rural no painel município-ano,
# com efeitos fixos de município e de ano (associação descritiva, não efeito causal).
# Entrada: data/processed/base_analitica.rds (script 04)
# Saída:   outputs/tabela_estimacao.csv

# Carregar a base

base_analitica <- readRDS("data/processed/base_analitica.rds")

# Preparar as variáveis da regressão
# - log_credito: log(1 + crédito); o 1 permite incluir os municípios-ano com crédito zero
# - desmat_rel_pp: desmatamento relativo de 3 anos em pontos percentuais da área do município
#   (fração × 100), para que o coeficiente se refira a +1 p.p. de área desmatada por ano
# - desmat_rel_pp_defasado: a mesma medida na janela anterior (t−3 a t−1), para que o
#   desmatamento seja anterior ao crédito; em 2013 fica vazio, porque a janela anterior
#   exigiria dados de 2012
# arrange garante a ordem dos anos; group_by impede que o lag use a linha de outro município

base_regressao <- base_analitica |>
  dplyr::arrange(id_municipio, ano) |>
  dplyr::group_by(id_municipio) |>
  dplyr::mutate(
    log_credito = log(1 + valor_total),
    desmat_rel_pp = desmatamento_rel_3a * 100,
    desmat_rel_pp_defasado = dplyr::lag(desmat_rel_pp)
  ) |>
  dplyr::ungroup()

# Conferência: variáveis principais sem valores ausentes; no defasado, um vazio por
# município (o ano de 2013)

stopifnot(
  !anyNA(base_regressao$log_credito),
  !anyNA(base_regressao$desmat_rel_pp),
  sum(is.na(base_regressao$desmat_rel_pp_defasado)) == dplyr::n_distinct(base_regressao$id_municipio)
)

# Modelo principal: log(1 + crédito) explicado pelo desmatamento relativo de 3 anos,
# com efeitos fixos de município e de ano; erros-padrão agrupados por município

modelo_principal <- fixest::feols(
  log_credito ~ desmat_rel_pp | id_municipio + ano,
  data = base_regressao,
  cluster = ~id_municipio
)

# Robustez 1: PPML com o crédito em nível, que incorpora os zeros sem o log(1 + x)

modelo_ppml <- fixest::fepois(
  valor_total ~ desmat_rel_pp | id_municipio + ano,
  data = base_regressao,
  cluster = ~id_municipio
)

# Robustez 2: desmatamento da janela anterior (t−3 a t−1), anterior ao crédito do ano t;
# os municípios-ano de 2013 saem da estimação, por não terem a janela anterior

modelo_defasado <- fixest::feols(
  log_credito ~ desmat_rel_pp_defasado | id_municipio + ano,
  data = base_regressao,
  cluster = ~id_municipio
)

# Tabela 8: resultados da estimação (três especificações lado a lado)

tabela_estimacao <- fixest::etable(modelo_principal, modelo_ppml, modelo_defasado)

tabela_estimacao

write.csv(
  tabela_estimacao,
  "outputs/tabela_estimacao.csv",
  row.names = FALSE
)
