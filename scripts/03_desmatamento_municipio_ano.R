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
# - começa em 2010 para permitir a média de 3 anos de 2013 (usa 2011, 2012 e 2013,
#   e o desmatamento de 2011 depende do acumulado de 2010)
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
  AND p.ano BETWEEN 2010 AND 2023
GROUP BY
  p.ano,
  p.id_municipio
"

# Consulta e mantém apenas os municípios da lista do estudo

desmatamento_mun_ano <- DBI::dbGetQuery(con, sql_desmatamento) |>
  dplyr::filter(id_municipio %in% municipios_amazonia$id_municipio)

# Calcula o desmatamento do ano (diferença do acumulado entre anos consecutivos)
# e a média dos últimos 3 anos (o ano e os dois anteriores)
# arrange garante a ordem dos anos; group_by impede que o lag use a linha de outro município

desmatamento_mun_ano <- desmatamento_mun_ano |>
  dplyr::arrange(id_municipio, ano) |>
  dplyr::group_by(id_municipio) |>
  dplyr::mutate(
    desmatamento_ano = desmatado_acumulado - dplyr::lag(desmatado_acumulado),
    desmatamento_media_3a = (
      desmatamento_ano +
        dplyr::lag(desmatamento_ano, 1) +
        dplyr::lag(desmatamento_ano, 2)
    ) / 3
  ) |>
  dplyr::ungroup() |>
  # Remove 2010 a 2012, usados apenas como referência para a média de 3 anos de 2013
  dplyr::filter(ano >= 2013)

# Conferência: todo município em todos os anos, sem valores ausentes nem negativos

stopifnot(
  nrow(desmatamento_mun_ano) == nrow(municipios_amazonia) * 11,
  !anyNA(desmatamento_mun_ano$desmatamento_ano),
  !anyNA(desmatamento_mun_ano$desmatamento_media_3a),
  all(desmatamento_mun_ano$desmatamento_ano >= 0)
)

# Salvamento dos dados

saveRDS(
  desmatamento_mun_ano,
  "data/processed/desmatamento_mun_ano.rds"
)

# Encerrar conexão

DBI::dbDisconnect(con)
