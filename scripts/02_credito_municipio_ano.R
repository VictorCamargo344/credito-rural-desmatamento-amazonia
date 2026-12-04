# Conexão com BigQuery

con <- DBI::dbConnect(
  bigrquery::bigquery(),
  project = "basedosdados",
  billing = Sys.getenv("GCP_PROJECT")
)

# Carregar lista de municípios da Amazônia Legal

municipios_amazonia <- readRDS("data/processed/municipios_amazonia.rds")

# Consulta do crédito por município-ano

sql_credito <- "
SELECT
  o.ano_emissao AS ano,
  c.id_municipio,
  SUM(o.valor_parcela_credito) AS valor_total,
  COUNT(DISTINCT o.id_referencia_bacen) AS n_contratos
FROM `basedosdados.br_bcb_sicor.operacao` AS o
INNER JOIN `basedosdados.br_bcb_sicor.recurso_publico_complemento_operacao` AS c
  ON o.id_referencia_bacen = c.id_referencia_bacen
  AND o.numero_ordem = c.numero_ordem
INNER JOIN `basedosdados.br_bd_diretorios_brasil.municipio` AS m
  ON c.id_municipio = m.id_municipio
WHERE o.ano_emissao BETWEEN 2013 AND 2023
  AND c.ano_emissao BETWEEN 2013 AND 2023
  AND m.amazonia_legal = 1
GROUP BY
  ano,
  c.id_municipio
ORDER BY
  ano,
  c.id_municipio
"

credito_mun_ano <- DBI::dbGetQuery(con, sql_credito)

# Conferência dos dados

stopifnot(
  min(credito_mun_ano$ano) == 2013,
  max(credito_mun_ano$ano) == 2023,
  nrow(credito_mun_ano) == nrow(
    dplyr::distinct(credito_mun_ano, ano, id_municipio)
  ),
  all(credito_mun_ano$id_municipio %in% municipios_amazonia$id_municipio),
  !anyNA(credito_mun_ano$valor_total)
)

# Salvamento dos dados

saveRDS(
  credito_mun_ano,
  "data/processed/credito_mun_ano.rds"
)

# Encerrar conexão

DBI::dbDisconnect(con)













