# 05_credito_quebras.R
# Constrói a base de crédito por município-ano com as quebras por finalidade,
# atividade, porte do produtor e tipo de instituição financeira.
# Entradas: data/processed/municipios_amazonia.rds (gerado por 01_municipios_amazonia.R)
#           data/processed/credito_mun_ano.rds (gerado por 02_credito_municipio_ano.R)
# Saída:    data/processed/credito_quebras.rds

# Conexão com BigQuery
# project: projeto que contém os dados; billing: projeto que paga a consulta

con <- DBI::dbConnect(
  bigrquery::bigquery(),
  project = "basedosdados",
  billing = Sys.getenv("GCP_PROJECT")
)

# Carregar lista de municípios da Amazônia Legal

municipios_amazonia <- readRDS("data/processed/municipios_amazonia.rds")

# Consulta do crédito por município-ano com as quebras
# - mesma base do script 02 (operacao + complemento + filtro da Amazônia Legal)
# - LEFT JOIN com as tabelas de códigos: operações sem correspondência no catálogo
#   são mantidas com a categoria vazia, em vez de descartadas
# - o porte fica como código (id_categoria_emitente) e é traduzido no R

sql_credito_quebras <- "
SELECT
  o.ano_emissao AS ano,
  c.id_municipio,
  e.finalidade,
  e.atividade,
  o.id_categoria_emitente,
  i.segmento,
  SUM(o.valor_parcela_credito) AS valor_total,
  COUNT(DISTINCT o.id_referencia_bacen) AS n_contratos
FROM `basedosdados.br_bcb_sicor.operacao` AS o
INNER JOIN `basedosdados.br_bcb_sicor.recurso_publico_complemento_operacao` AS c
  ON o.id_referencia_bacen = c.id_referencia_bacen
  AND o.numero_ordem = c.numero_ordem
INNER JOIN `basedosdados.br_bd_diretorios_brasil.municipio` AS m
  ON c.id_municipio = m.id_municipio
LEFT JOIN `basedosdados.br_bcb_sicor.empreendimento` AS e
  ON o.id_empreendimento = e.id_empreendimento
LEFT JOIN `basedosdados.br_bcb_sicor.instituicao_financeira` AS i
  ON o.cnpj_basico_instituicao_financeira = i.cnpj_basico
WHERE o.ano_emissao BETWEEN 2013 AND 2023
  AND c.ano_emissao BETWEEN 2013 AND 2023
  AND m.amazonia_legal = 1
GROUP BY
  ano,
  c.id_municipio,
  e.finalidade,
  e.atividade,
  o.id_categoria_emitente,
  i.segmento
"

# Consulta e mantém apenas os municípios da lista do estudo

credito_quebras <- DBI::dbGetQuery(con, sql_credito_quebras) |>
  dplyr::filter(id_municipio %in% municipios_amazonia$id_municipio)

# Traduz o código do porte e agrupa os segmentos em tipos de instituição
# Porte: 2222, 3333 e 4444 são pequeno, médio e grande produtor; os demais códigos
# (repasse a cooperativas e categoria genérica) não têm porte
# Instituição: cooperativa de crédito e banco cooperativo formam um único grupo;
# banco de desenvolvimento e sociedade de crédito vão para "Outros" (poucas operações)

credito_quebras <- credito_quebras |>
  dplyr::mutate(
    porte = dplyr::case_when(
      id_categoria_emitente == "2222" ~ "Pequeno",
      id_categoria_emitente == "3333" ~ "Médio",
      id_categoria_emitente == "4444" ~ "Grande",
      TRUE ~ "Não classificado"
    ),
    tipo_instituicao = dplyr::case_when(
      segmento == "BANCO PÚBLICO" ~ "Banco público",
      segmento == "BANCO PRIVADO" ~ "Banco privado",
      segmento %in% c("BANCO COOPERATIVO", "COOPERATIVA DE CRÉDITO") ~ "Cooperativa",
      TRUE ~ "Outros"
    )
  )

# Conferência
# - o total de crédito com as quebras é igual ao da base do script 02
#   (as junções com as tabelas de códigos não perderam nem duplicaram crédito)
# - toda linha tem finalidade, porte e tipo de instituição

credito_mun_ano <- readRDS("data/processed/credito_mun_ano.rds")

stopifnot(
  abs(sum(credito_quebras$valor_total) - sum(credito_mun_ano$valor_total)) < 1,
  !anyNA(credito_quebras$finalidade),
  !anyNA(credito_quebras$porte),
  !anyNA(credito_quebras$tipo_instituicao)
)

# Salvamento dos dados

saveRDS(
  credito_quebras,
  "data/processed/credito_quebras.rds"
)

# Encerrar conexão

DBI::dbDisconnect(con)
