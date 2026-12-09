# 04_base_analitica.R
# Junta crédito e desmatamento por município-ano e marca os municípios-ano expostos.
# Entradas: data/processed/credito_mun_ano.rds (script 02)
#           data/processed/desmatamento_mun_ano.rds (script 03)
# Saída:    data/processed/base_analitica.rds

# Carregar as bases

credito_mun_ano <- readRDS("data/processed/credito_mun_ano.rds")
desmatamento_mun_ano <- readRDS("data/processed/desmatamento_mun_ano.rds")

# Juntar crédito e desmatamento pela chave município-ano

base_analitica <- dplyr::left_join(
  credito_mun_ano,
  desmatamento_mun_ano,
  by = c("ano", "id_municipio")
)

# Conferência: a junção não pode criar nem perder linhas

stopifnot(
  nrow(base_analitica) == nrow(credito_mun_ano),
  !anyNA(base_analitica$desmatamento_media_3a)
)

# Desmatamento relativo: média de 3 anos dividida pela área do município (fração da área por ano)

base_analitica <- base_analitica |>
  dplyr::mutate(
    desmatamento_rel_3a = desmatamento_media_3a / area_total
  )

# Limiares de exposição: percentil 75 de cada medida, calculado uma única vez
# com todos os municípios-ano de 2013–2023 e aplicado como régua fixa ao período

limiar_rel <- unname(quantile(base_analitica$desmatamento_rel_3a, 0.75))
limiar_abs <- unname(quantile(base_analitica$desmatamento_media_3a, 0.75))

# Marca os municípios-ano expostos: acima do limiar em cada medida
# principal: relativa à área; alternativa: absoluta (km²)

base_analitica <- base_analitica |>
  dplyr::mutate(
    exposto_rel = desmatamento_rel_3a > limiar_rel,
    exposto_abs = desmatamento_media_3a > limiar_abs
  )

# Conferência: marcação sem valores ausentes; por construção, cerca de 25%
# dos municípios-ano ficam acima do percentil 75 de cada medida

stopifnot(
  !anyNA(base_analitica$exposto_rel),
  !anyNA(base_analitica$exposto_abs),
  abs(mean(base_analitica$exposto_rel) - 0.25) < 0.01,
  abs(mean(base_analitica$exposto_abs) - 0.25) < 0.01
)

# Salvamento dos dados

saveRDS(
  base_analitica,
  "data/processed/base_analitica.rds"
)
