# 01_municipios_amazonia.R
# Constrói a lista de municípios do estudo (Amazônia Legal, IBGE 2024).
# Entrada: tabela br_bd_diretorios_brasil.municipio (Base dos Dados, via BigQuery)
# Saída:   data/processed/municipios_amazonia.rds

# Conexão com BigQuery
# project: projeto que contém os dados; billing: projeto que paga a consulta

con <- DBI::dbConnect(
  bigrquery::bigquery(),
  project = "basedosdados",
  billing = Sys.getenv("GCP_PROJECT")
)

# Consulta dos municípios da Amazônia Legal

sql_municipios <- "
SELECT
  id_municipio,
  nome,
  sigla_uf
FROM `basedosdados.br_bd_diretorios_brasil.municipio`
WHERE amazonia_legal = 1
"

# Consulta e remove Boa Esperança do Norte (5101837), instalado em 2025,
# depois do período do estudo; seu território está nos municípios de origem

municipios_amazonia <- DBI::dbGetQuery(con, sql_municipios) |>
  dplyr::filter(id_municipio != "5101837")

# Conferência: 772 municípios, sem código repetido

stopifnot(
  nrow(municipios_amazonia) == 772,
  dplyr::n_distinct(municipios_amazonia$id_municipio) == 772
)

# Salvamento dos dados

saveRDS(
  municipios_amazonia,
  "data/processed/municipios_amazonia.rds"
)

# Encerrar conexão

DBI::dbDisconnect(con)
