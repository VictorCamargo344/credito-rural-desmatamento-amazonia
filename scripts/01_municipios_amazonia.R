# Conexão com BigQuery 

con <- DBI::dbConnect(
  bigrquery::bigquery(),
  project = "basedosdados",
  billing = Sys.getenv("GCP_PROJECT")
)

# Consulta de contagem de municípios
sql_contagem <- "
SELECT COUNT(*) AS total_municipios
FROM `basedosdados.br_bd_diretorios_brasil.municipio`
WHERE amazonia_legal = 1
"

# Executando a consulta
resultado_contagem <- DBI::dbGetQuery(con, sql_contagem)

# Exibindo o resultado
print(resultado_contagem)

DBI::dbDisconnect(con)
