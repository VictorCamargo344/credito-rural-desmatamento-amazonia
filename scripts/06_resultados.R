# 06_resultados.R
# Gera as tabelas e os gráficos de resultados do paper.
# Entradas: data/processed/base_analitica.rds (script 04)
#           data/processed/credito_quebras.rds (script 05)
# Saídas:   outputs/ (tabelas em .csv e gráficos em .png)

# Carregar as bases

base_analitica <- readRDS("data/processed/base_analitica.rds")
credito_quebras <- readRDS("data/processed/credito_quebras.rds")

# Função: parcela do crédito em município-ano com desmatamento acima de um percentil
# medida: desmatamento de cada município-ano; valor: crédito de cada município-ano;
# p: percentil que define o limiar (calculado com todos os município-ano do período)

parcela_exposta <- function(medida, valor, p) {
  limiar <- unname(quantile(medida, p))
  sum(valor[medida > limiar]) / sum(valor)
}

# Tabela 1: parcela exposta em 2013–2023, nas duas medidas e em três limiares
# P75 é a definição principal; P50 e P90 são a sensibilidade

tabela_parcela_exposta <- tibble::tibble(
  limiar = c("P50", "P75", "P90"),
  relativa = c(
    parcela_exposta(base_analitica$desmatamento_rel_3a, base_analitica$valor_total, 0.50),
    parcela_exposta(base_analitica$desmatamento_rel_3a, base_analitica$valor_total, 0.75),
    parcela_exposta(base_analitica$desmatamento_rel_3a, base_analitica$valor_total, 0.90)
  ),
  absoluta = c(
    parcela_exposta(base_analitica$desmatamento_media_3a, base_analitica$valor_total, 0.50),
    parcela_exposta(base_analitica$desmatamento_media_3a, base_analitica$valor_total, 0.75),
    parcela_exposta(base_analitica$desmatamento_media_3a, base_analitica$valor_total, 0.90)
  )
)

tabela_parcela_exposta

write.csv(
  tabela_parcela_exposta,
  "outputs/tabela_parcela_exposta.csv",
  row.names = FALSE
)

# Tabela 2: evolução anual da parcela exposta (limiar P75)
# prop_municipios: proporção de município-ano expostos no ano, que varia entre anos
# porque o limiar é fixo para todo o período

tabela_evolucao <- base_analitica |>
  dplyr::group_by(ano) |>
  dplyr::summarise(
    credito_total = sum(valor_total),
    parcela_rel = sum(valor_total[exposto_rel]) / sum(valor_total),
    parcela_abs = sum(valor_total[exposto_abs]) / sum(valor_total),
    prop_municipios_rel = mean(exposto_rel),
    prop_municipios_abs = mean(exposto_abs)
  )

tabela_evolucao

write.csv(
  tabela_evolucao,
  "outputs/tabela_evolucao.csv",
  row.names = FALSE
)

# Levar a marcação de exposição para a base de quebras
# a marcação é do município-ano, então todas as linhas de quebra de um mesmo
# município-ano recebem a mesma marcação

n_linhas_quebras <- nrow(credito_quebras)

credito_quebras <- dplyr::left_join(
  credito_quebras,
  dplyr::select(base_analitica, ano, id_municipio, exposto_rel, exposto_abs),
  by = c("id_municipio", "ano")
)

# Conferência: a junção não pode criar linhas nem deixar marcação vazia

stopifnot(
  nrow(credito_quebras) == n_linhas_quebras,
  !anyNA(credito_quebras$exposto_rel),
  !anyNA(credito_quebras$exposto_abs)
)

# Tabela 3: parcela exposta por finalidade (limiar P75)
# participacao: fatia do crédito total de 2013–2023 que vai para cada finalidade
# parcela_rel e parcela_abs: parte do crédito da finalidade que foi para município-ano expostos

tabela_finalidade <- credito_quebras |>
  dplyr::group_by(finalidade) |>
  dplyr::summarise(
    credito_total = sum(valor_total),
    parcela_rel = sum(valor_total[exposto_rel]) / sum(valor_total),
    parcela_abs = sum(valor_total[exposto_abs]) / sum(valor_total)
  ) |>
  dplyr::mutate(
    participacao = credito_total / sum(credito_total)
  )

tabela_finalidade

write.csv(
  tabela_finalidade,
  "outputs/tabela_finalidade.csv",
  row.names = FALSE
)

# Tabela 4: parcela exposta por porte do produtor (limiar P75)
# participacao: fatia do crédito total de 2013–2023 que vai para cada porte
# parcela_rel e parcela_abs: parte do crédito do porte que foi para município-ano expostos

tabela_porte <- credito_quebras |>
  dplyr::group_by(porte) |>
  dplyr::summarise(
    credito_total = sum(valor_total),
    parcela_rel = sum(valor_total[exposto_rel]) / sum(valor_total),
    parcela_abs = sum(valor_total[exposto_abs]) / sum(valor_total)
  ) |>
  dplyr::mutate(
    participacao = credito_total / sum(credito_total)
  )

tabela_porte

write.csv(
  tabela_porte,
  "outputs/tabela_porte.csv",
  row.names = FALSE
)

# Tabela 5: parcela exposta por tipo de instituição financeira (limiar P75)
# participacao: fatia do crédito total de 2013–2023 que vai para cada tipo de instituição
# parcela_rel e parcela_abs: parte do crédito do tipo de instituição que foi para município-ano expostos

tabela_instituicao <- credito_quebras |>
  dplyr::group_by(tipo_instituicao) |>
  dplyr::summarise(
    credito_total = sum(valor_total),
    parcela_rel = sum(valor_total[exposto_rel]) / sum(valor_total),
    parcela_abs = sum(valor_total[exposto_abs]) / sum(valor_total)
  ) |>
  dplyr::mutate(
    participacao = credito_total / sum(credito_total)
  )

tabela_instituicao

write.csv(
  tabela_instituicao,
  "outputs/tabela_instituicao.csv",
  row.names = FALSE
)

# Tabela 6: parcela exposta por atividade, agrícola ou pecuária (limiar P75)
# participacao: fatia do crédito total de 2013–2023 que vai para cada atividade
# parcela_rel e parcela_abs: parte do crédito da atividade que foi para município-ano expostos

tabela_atividade <- credito_quebras |>
  dplyr::group_by(atividade) |>
  dplyr::summarise(
    credito_total = sum(valor_total),
    parcela_rel = sum(valor_total[exposto_rel]) / sum(valor_total),
    parcela_abs = sum(valor_total[exposto_abs]) / sum(valor_total)
  ) |>
  dplyr::mutate(
    participacao = credito_total / sum(credito_total)
  )

tabela_atividade

write.csv(
  tabela_atividade,
  "outputs/tabela_atividade.csv",
  row.names = FALSE
)

