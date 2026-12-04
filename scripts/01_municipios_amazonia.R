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

# Consulta e remove município instalado após o período do estudo
municipios_amazonia <- DBI::dbGetQuery(con, sql_municipios) |> dplyr::filter(id_municipio != "5101837")

# Conferência dos dados 
stopifnot(
  nrow(municipios_amazonia) == 772,
  dplyr::n_distinct(municipios_amazonia$id_municipio) == 772
)

# Salvamento dos dados

saveRDS(
  municipios_amazonia,
  "data/processed/municipios_amazonia.rds"
)

DBI::dbDisconnect(con)






















