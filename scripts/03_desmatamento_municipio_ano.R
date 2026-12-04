# 03_desmatamento_municipio_ano.R
# Constrói a base de desmatamento anual por município (Amazônia Legal, 2013–2023).
# Entrada: data/processed/municipios_amazonia.rds (gerado por 01_municipios_amazonia.R)
# Saída:   data/processed/desmatamento_mun_ano.rds

# Conexão com BigQuery
# project: projeto que contém os dados; billing: projeto que paga a consulta

con <- DBI::dbConnect(
  bigrquery::bigquery(),
  project = "basedosdados",
  billing = Sys.getenv("GCP_PROJECT")
)

# Carregar lista de municípios da Amazônia Legal

municipios_amazonia <- readRDS("data/processed/municipios_amazonia.rds")

# Consulta do desmatamento acumulado por município-ano
# - desmatado é o estoque acumulado; o desmatamento do ano é calculado depois, no R
# - soma dos biomas: o desmatamento do município inclui todos os biomas presentes nele
# - começa em 2012 para permitir o cálculo do desmatamento de 2013
# - area_total somada entre biomas corresponde à área do município

sql_desmatamento <- "
SELECT
  p.ano,
  p.id_municipio,
  SUM(p.desmatado) AS desmatado_acumulado,
  SUM(p.area_total) AS area_total
FROM `basedosdados.br_inpe_prodes.municipio_bioma` AS p
INNER JOIN `basedosdados.br_bd_diretorios_brasil.municipio` AS m
  ON p.id_municipio = m.id_municipio
WHERE m.amazonia_legal = 1
  AND p.ano BETWEEN 2012 AND 2023
GROUP BY
  p.ano,
  p.id_municipio
"

# Consulta e mantém apenas os municípios da lista do estudo

desmatamento_mun_ano <- DBI::dbGetQuery(con, sql_desmatamento) |>
  dplyr::filter(id_municipio %in% municipios_amazonia$id_municipio)

# Calcula o desmatamento do ano como a diferença do acumulado entre anos consecutivos
# arrange garante a ordem dos anos; group_by impede que o lag use a linha de outro município

desmatamento_mun_ano <- desmatamento_mun_ano |>
  dplyr::arrange(id_municipio, ano) |>
  dplyr::group_by(id_municipio) |>
  dplyr::mutate(
    desmatamento_ano = desmatado_acumulado - dplyr::lag(desmatado_acumulado)
  ) |>
  dplyr::ungroup() |>
  # Remove 2012, usado apenas como referência para calcular o desmatamento de 2013
  dplyr::filter(ano >= 2013)

# Conferência: todo município em todos os anos, sem valores ausentes nem negativos

stopifnot(
  nrow(desmatamento_mun_ano) == nrow(municipios_amazonia) * 11,
  !anyNA(desmatamento_mun_ano$desmatamento_ano),
  all(desmatamento_mun_ano$desmatamento_ano >= 0)
)

# Salvamento dos dados

saveRDS(
  desmatamento_mun_ano,
  "data/processed/desmatamento_mun_ano.rds"
)

# Encerrar conexão

DBI::dbDisconnect(con)