# 06_resultados.R
# Gera as tabelas e os gráficos de resultados do paper.
# Entradas: data/processed/base_analitica.rds (script 04)
#           data/processed/credito_quebras.rds (script 05)
# Saídas:   outputs/ (tabelas em .csv e gráficos em .png)

# Carregar as bases

base_analitica <- readRDS("data/processed/base_analitica.rds")
credito_quebras <- readRDS("data/processed/credito_quebras.rds")

# Função: parcela do crédito em municípios-ano com desmatamento acima de um percentil
# medida: desmatamento de cada município-ano; valor: crédito de cada município-ano;
# p: percentil que define o limiar (calculado com todos os municípios-ano do período)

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
# prop_municipios: proporção de municípios expostos no ano, que varia entre anos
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
# parcela_rel e parcela_abs: parte do crédito da finalidade que foi para municípios-ano expostos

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
# parcela_rel e parcela_abs: parte do crédito do porte que foi para municípios-ano expostos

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
# parcela_rel e parcela_abs: parte do crédito do tipo de instituição que foi para municípios-ano expostos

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
# parcela_rel e parcela_abs: parte do crédito da atividade que foi para municípios-ano expostos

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

# Tabela 7: confronto com a CPI
# parcela exposta deste estudo em 2020–2023 (recorte mais próximo do período da CPI),
# usando a marcação com o limiar do período inteiro (régua fixa do estudo);
# os valores da CPI vêm de Souza et al. (2024), conforme o enunciado do case

base_2020_2023 <- dplyr::filter(base_analitica, ano >= 2020)

tabela_confronto_cpi <- tibble::tibble(
  estudo = c(
    "Este estudo: medida relativa (P75)",
    "Este estudo: medida absoluta (P75)",
    "CPI: desmatamento desde 2009, por imóvel",
    "CPI: desmatamento 2020–2023, por imóvel",
    "CPI: desmatamento 2020–2023, por gleba"
  ),
  universo = c(
    "Crédito com recursos públicos, Amazônia Legal",
    "Crédito com recursos públicos, Amazônia Legal",
    "Crédito subsidiado, Brasil",
    "Crédito subsidiado, Brasil",
    "Crédito subsidiado, Brasil"
  ),
  periodo_credito = c("2020–2023", "2020–2023", "2020–2024", "2020–2024", "2020–2024"),
  parcela_exposta = c(
    sum(base_2020_2023$valor_total[base_2020_2023$exposto_rel]) / sum(base_2020_2023$valor_total),
    sum(base_2020_2023$valor_total[base_2020_2023$exposto_abs]) / sum(base_2020_2023$valor_total),
    0.36,
    0.17,
    0.07
  )
)

tabela_confronto_cpi

write.csv(
  tabela_confronto_cpi,
  "outputs/tabela_confronto_cpi.csv",
  row.names = FALSE
)

# Gráfico 1: evolução anual da parcela exposta (limiar P75)
# a linha tracejada é a proporção de municípios expostos na medida relativa:
# a referência para avaliar se o crédito está concentrado nos municípios expostos

grafico_evolucao <- ggplot2::ggplot(tabela_evolucao, ggplot2::aes(x = ano)) +
  ggplot2::geom_line(ggplot2::aes(y = parcela_rel, colour = "Crédito exposto: medida relativa"), linewidth = 1) +
  ggplot2::geom_line(ggplot2::aes(y = parcela_abs, colour = "Crédito exposto: medida absoluta"), linewidth = 1) +
  ggplot2::geom_line(
    ggplot2::aes(y = prop_municipios_rel, colour = "Município-ano expostos: medida relativa"),
    linetype = "dashed"
  ) +
  ggplot2::scale_y_continuous(labels = scales::percent, limits = c(0, 0.6)) +
  ggplot2::scale_x_continuous(breaks = 2013:2023) +
  ggplot2::scale_colour_manual(
    values = c(
      "Crédito exposto: medida relativa" = "#1b7837",
      "Município-ano expostos: medida relativa" = "#1b7837",
      "Crédito exposto: medida absoluta" = "#984ea3"
    )
  ) +
  ggplot2::labs(
    x = NULL,
    y = "Parcela",
    colour = NULL,
    title = "Parcela do crédito rural com recursos públicos em municípios expostos",
    subtitle = "Amazônia Legal, 2013–2023. Exposto: desmatamento médio de 3 anos acima do P75"
  ) +
  ggplot2::theme_minimal() +
  ggplot2::theme(legend.position = "bottom")

grafico_evolucao

ggplot2::ggsave(
  "outputs/grafico_evolucao.png",
  grafico_evolucao,
  width = 8, height = 5, dpi = 300
)

# Gráfico 2: parcela exposta por tipo de instituição (medida relativa, limiar P75)
# a linha tracejada é a parcela exposta do crédito total, como referência
# "Outros" fica de fora por representar 0,2% do crédito

parcela_geral_rel <- tabela_parcela_exposta$relativa[tabela_parcela_exposta$limiar == "P75"]

grafico_instituicao <- tabela_instituicao |>
  dplyr::filter(tipo_instituicao != "Outros") |>
  ggplot2::ggplot(ggplot2::aes(
    x = reorder(tipo_instituicao, -parcela_rel),
    y = parcela_rel
  )) +
  ggplot2::geom_col(fill = "#1b7837") +
  ggplot2::geom_hline(yintercept = parcela_geral_rel, linetype = "dashed") +
  ggplot2::scale_y_continuous(labels = scales::percent, limits = c(0, 0.4)) +
  ggplot2::labs(
    x = NULL,
    y = "Parcela do crédito exposta",
    title = "Parcela exposta por tipo de instituição financeira",
    subtitle = "Medida relativa, limiar P75, 2013–2023. Linha tracejada: parcela exposta do crédito total",
    caption = "Exclui \"Outros\" (banco de desenvolvimento e sociedades de crédito; 0,2% do crédito)."
  ) +
  ggplot2::theme_minimal()

grafico_instituicao

ggplot2::ggsave(
  "outputs/grafico_instituicao.png",
  grafico_instituicao,
  width = 7, height = 5, dpi = 300
)

# Gráfico 3: parcela exposta por porte do produtor (medida relativa, limiar P75)
# a linha tracejada é a parcela exposta do crédito total, como referência
# "Não classificado" fica de fora por representar 0,2% do crédito

grafico_porte <- tabela_porte |>
  dplyr::filter(porte != "Não classificado") |>
  ggplot2::ggplot(ggplot2::aes(
    x = reorder(porte, -parcela_rel),
    y = parcela_rel
  )) +
  ggplot2::geom_col(fill = "#1b7837") +
  ggplot2::geom_hline(yintercept = parcela_geral_rel, linetype = "dashed") +
  ggplot2::scale_y_continuous(labels = scales::percent, limits = c(0, 0.4)) +
  ggplot2::labs(
    x = NULL,
    y = "Parcela do crédito exposta",
    title = "Parcela exposta por porte do produtor",
    subtitle = "Medida relativa, limiar P75, 2013–2023. Linha tracejada: parcela exposta do crédito total",
    caption = "Exclui \"Não classificado\" (repasses a cooperativas e categoria genérica; 0,2% do crédito)."
  ) +
  ggplot2::theme_minimal()

grafico_porte

ggplot2::ggsave(
  "outputs/grafico_porte.png",
  grafico_porte,
  width = 7, height = 5, dpi = 300
)
