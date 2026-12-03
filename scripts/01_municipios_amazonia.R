# Conexão com BigQuery 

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

municipios_amazonia <- DBI::dbGetQuery(con, sql_municipios)

# Conferência dos dados 
stopifnot(
  nrow(municipios_amazonia) == 773,
  dplyr::n_distinct(municipios_amazonia$id_municipio) == 773
)

# Salvamento dos dados

saveRDS(
  municipios_amazonia,
  "data/processed/municipios_amazonia.rds"
)

DBI::dbDisconnect(con)






















