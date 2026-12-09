# 02_credito_municipio_ano.R
# Constrói a base de crédito rural por município e ano (Amazônia Legal, 2013–2023).
# Entrada: data/processed/municipios_amazonia.rds (gerado por 01_municipios_amazonia.R)
# Saída:   data/processed/credito_mun_ano.rds

# Conexão com BigQuery
# project: projeto que contém os dados; billing: projeto que paga a consulta

con <- DBI::dbConnect(
  bigrquery::bigquery(),
  project = "basedosdados",
  billing = Sys.getenv("GCP_PROJECT")
)

# Carregar lista de municípios da Amazônia Legal

municipios_amazonia <- readRDS("data/processed/municipios_amazonia.rds")

# Consulta do crédito por município-ano
# - operacao traz valor e identificador; o complemento traz o município
# - junção pelo par id_referencia_bacen + numero_ordem (chave única de cada ordem)
# - junção com o diretório de municípios filtra a Amazônia Legal
# - filtro de ano_emissao nas duas tabelas aproveita a partição
# - contratos contados como identificadores distintos (um contrato pode ter várias ordens)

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

# Conferência da consulta
# Período correto, uma linha por município-ano, municípios dentro da lista
# do estudo e nenhum valor ausente

stopifnot(
  min(credito_mun_ano$ano) == 2013,
  max(credito_mun_ano$ano) == 2023,
  nrow(credito_mun_ano) == nrow(
    dplyr::distinct(credito_mun_ano, ano, id_municipio)
  ),
  all(credito_mun_ano$id_municipio %in% municipios_amazonia$id_municipio),
  !anyNA(credito_mun_ano$valor_total)
)

# Completar município-ano sem crédito com zero
# A consulta só retorna combinações com ao menos uma operação. A grade gera todas
# as combinações de ano e município; o left_join mantém todas as linhas da grade,
# e as combinações sem operação recebem NA, depois substituído por zero.

grade_completa <- tidyr::expand_grid(
  ano = 2013:2023,
  id_municipio = municipios_amazonia$id_municipio
)

credito_mun_ano <- dplyr::left_join(
  grade_completa,
  credito_mun_ano,
  by = c("ano", "id_municipio")
)

credito_mun_ano <- credito_mun_ano |>
  tidyr::replace_na(list(
    valor_total = 0,
    n_contratos = 0
  ))

# Conferência da base completa
# Todo município presente em todos os 11 anos, sem valores ausentes

stopifnot(
  nrow(credito_mun_ano) == nrow(municipios_amazonia) * 11,
  !any(is.na(credito_mun_ano$valor_total)),
  !any(is.na(credito_mun_ano$n_contratos))
)

# Salvamento dos dados

saveRDS(
  credito_mun_ano,
  "data/processed/credito_mun_ano.rds"
)

# Encerrar conexão

DBI::dbDisconnect(con)
