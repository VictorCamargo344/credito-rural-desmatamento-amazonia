# run_all.R
# Executa todo o projeto, do zero, na ordem correta.
# Requisitos: renv::restore() já executado e o arquivo .Renviron com GCP_PROJECT
# (ver README). Na primeira execução, o navegador abre para autenticar no Google.

# Usa o token do Google já salvo, sem o menu interativo de escolha de conta

options(gargle_oauth_email = TRUE)

# Scripts na ordem de execução; cada um roda num ambiente isolado (local = new.env()),
# para que nenhum dependa de objetos deixados na memória pelo anterior:
# os scripts se comunicam apenas pelos arquivos salvos em data/processed/

scripts <- c(
  "scripts/01_municipios_amazonia.R",
  "scripts/02_credito_municipio_ano.R",
  "scripts/03_desmatamento_municipio_ano.R",
  "scripts/04_base_analitica.R",
  "scripts/05_credito_quebras.R",
  "scripts/06_resultados.R",
  "scripts/07_estimacao.R"
)

for (script in scripts) {
  message("Executando ", script)
  source(script, local = new.env())
}

message("Concluído: tabelas e gráficos em outputs/")
