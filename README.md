# Crédito rural e desmatamento na Amazônia Legal

Análise descritiva da exposição do crédito rural na Amazônia Legal (2013–2023) ao desmatamento recente, por finalidade, porte do produtor e tipo de instituição financeira. Projeto reproduzível em R, com dados públicos consultados via Base dos Dados (BigQuery).

**Pergunta central:** qual parcela do crédito rural contratado na Amazônia Legal entre 2013 e 2023 foi para municípios com desmatamento recente, e como essa exposição varia por finalidade do crédito, porte do produtor e tipo de instituição financeira?

A análise é **descritiva**: mede onde o crédito esteve em relação ao desmatamento, não o efeito causal de um sobre o outro.

**Entregáveis:** [policy paper](paper/policy_paper.pdf) · [apresentação](apresentacao.pdf)

## Principais resultados

- **28,8%** do crédito com recursos públicos ou controlados de 2013–2023 foi para municípios-ano com desmatamento recente intenso (definição principal: desmatamento médio de 3 anos, relativo à área do município, acima do percentil 75). Pela definição alternativa (desmatamento absoluto em km²), **47,6%**. Em ambas, acima da parcela de municípios-ano expostos (cerca de 25% por construção).
- A parcela exposta pela definição principal **cresceu** de 24% (2013) para 34% (2022–2023), mais rápido que a proporção de municípios expostos.
- **Bancos públicos** concentram 76% do crédito e são o tipo de instituição mais exposto (32,0%, contra 20,2% dos bancos privados e 16,6% das cooperativas). Por porte, a exposição relativa é maior entre pequenos produtores (32,4%) do que entre grandes (26,1%).
- Em 2020–2023, a parcela exposta é de 31,7% (relativa) e 48,4% (absoluta), contra 36% da referência da CPI, que mede outra coisa (crédito subsidiado, no nível do imóvel). As diferenças estão em `docs/decisoes.md`.
- Em painel com efeitos fixos de município e de ano, anos de desmatamento mais intenso estão associados a mais crédito no mesmo município (associação, não efeito causal).

## Requisitos

- **R 4.5** (desenvolvido com R 4.5.2) e, de preferência, RStudio.
- **Pacotes:** declarados em `renv.lock` e instalados com `renv::restore()`.
- **Conta Google e projeto no Google Cloud** com BigQuery habilitado. O modo sandbox (gratuito, sem cartão) basta: todas as consultas juntas processam poucas dezenas de MB, muito abaixo da cota gratuita.

## Como reproduzir do zero

1. **Clonar o repositório** e abrir o arquivo `credito-rural-desmatamento-amazonia.Rproj` no RStudio. O renv é ativado automaticamente pelo `.Rprofile`.
2. **Instalar os pacotes** nas versões registradas:
   ```r
   renv::restore()
   ```
3. **Configurar o projeto do Google Cloud:** copiar o arquivo `.Renviron.example` para `.Renviron`, na raiz do projeto, e substituir o valor pelo ID do seu projeto:
   ```
   GCP_PROJECT=seu-projeto-aqui
   ```
   Reiniciar o R depois de salvar (*Session → Restart R*). O `.Renviron` está no `.gitignore` e não vai para o repositório.
4. **Executar o projeto inteiro:**
   ```r
   source("run_all.R")
   ```
   Na primeira execução, o navegador abre para autorizar o acesso à conta Google. Marque todas as permissões solicitadas. Nas execuções seguintes, o token salvo é usado automaticamente.

**Tempo aproximado:** cerca de 1 a 2 minutos, a maior parte em consultas ao BigQuery (29 segundos no teste do zero, com consultas em cache).

**Onde ficam os resultados:**
- `data/processed/`: bases intermediárias e a base analítica (`.rds`, geradas pelo código; não versionadas);
- `outputs/`: tabelas (`.csv`) e gráficos (`.png`) usados no paper e na apresentação (versionados).

## Ordem de execução

O `run_all.R` executa os scripts abaixo nesta ordem, cada um em ambiente isolado. Os scripts se comunicam apenas pelos arquivos salvos em `data/processed/`.

| Script | O que faz | Entrada | Saída |
|---|---|---|---|
| `01_municipios_amazonia.R` | Lista dos 772 municípios da Amazônia Legal | BigQuery (IBGE) | `municipios_amazonia.rds` |
| `02_credito_municipio_ano.R` | Crédito por município-ano, com zeros para municípios-ano sem operação | BigQuery (Sicor) + script 01 | `credito_mun_ano.rds` |
| `03_desmatamento_municipio_ano.R` | Desmatamento anual e média de 3 anos por município | BigQuery (Prodes) + script 01 | `desmatamento_mun_ano.rds` |
| `04_base_analitica.R` | Junta crédito e desmatamento e marca os municípios-ano expostos | scripts 02 e 03 | `base_analitica.rds` |
| `05_credito_quebras.R` | Crédito por finalidade, atividade, porte e tipo de instituição | BigQuery (Sicor) + scripts 01 e 02 | `credito_quebras.rds` |
| `06_resultados.R` | Tabelas e gráficos de resultados, incluindo o confronto com a CPI | scripts 04 e 05 | `outputs/` |
| `07_estimacao.R` | Regressões em painel com efeitos fixos | script 04 | `outputs/tabela_estimacao.csv` |

## Estrutura do repositório

```
├── run_all.R                     # executa o projeto inteiro
├── scripts/                      # scripts de 01 a 07
├── outputs/                      # tabelas e gráficos
├── docs/
│   ├── decisoes.md               # registro de decisões metodológicas e verificações
│   ├── consultas_verificacao.sql # consultas SQL que sustentam as verificações
│   └── dicionario_dados.md       # dicionário da base analítica
├── paper/                        # policy paper (PDF)
├── data/                         # dados gerados pelo código (não versionados)
├── apresentacao.pdf              # slides da apresentação
├── USO_DE_IA.md                  # registro do uso de inteligência artificial
├── renv.lock                     # ambiente declarado (versões dos pacotes)
└── .Renviron.example             # modelo do arquivo de configuração do Google Cloud
```

## Dados

| Base | Fonte | Acesso |
|---|---|---|
| Sicor: microdados do crédito rural | Banco Central | `basedosdados.br_bcb_sicor` (BigQuery) |
| Prodes: desmatamento por município | INPE | `basedosdados.br_inpe_prodes` (BigQuery) |
| Municípios da Amazônia Legal | IBGE | `basedosdados.br_bd_diretorios_brasil` (BigQuery) |
| MDCR: validação dos totais | Banco Central | API OData do BCB (consulta registrada em `docs/decisoes.md`) |

Nenhum dado bruto é armazenado no repositório: o código consulta as fontes diretamente.

## Decisões metodológicas (resumo)

O registro completo, com justificativas e verificações, está em `docs/decisoes.md`.

- **Universo:** crédito rural com recursos públicos ou controlados. Entre as tabelas do Sicor na Base dos Dados, é o único conjunto em que o município da operação aparece; o crédito com recursos livres fica de fora.
- **Unidade:** município-ano, 772 municípios × 11 anos.
- **Desmatamento recente:** média do desmatamento anual do Prodes nos 3 anos até o ano do crédito, somando todos os biomas do município.
- **Exposição:** município-ano com desmatamento recente acima do percentil 75, calculado uma vez para todo o período. Medida principal relativa à área do município; alternativa em km²; sensibilidade com P50 e P90.
- **Validação:** o critério de soma do crédito reproduz o total oficial do Banco Central (MDCR) com diferença de 0,009%.

## Limitações

O estudo feito é descritivo e a estimação identifica associações condicionais, e não efeitos causais, pois não há fonte de variação exógena que permita atribuir mudanças no desmatamento ao crédito nem afirmar que o desmatamento atrai crédito. Além disso, como o estudo é feito em escala municipal, não é possível identificar se quem recebeu o crédito é quem está desmatando.

O estudo também se restringe ao crédito com recursos públicos ou controlados, pois é nesse conjunto que a fonte utilizada disponibiliza o município da operação, e as operações com recursos livres ficam fora da análise.

O Prodes não diferencia o desmatamento legal do ilegal. Esse fato interfere mais no Cerrado, pois a legislação permite uma reserva legal menor em áreas desse bioma quando comparado com a floresta amazônica, então o desmatamento legal nessas áreas pode ser maior. Portanto, estar exposto não significa que o desmatamento do município tenha sido ilegal.

O limiar P75 é relativo aos municípios da região, então identifica os territórios com maior intensidade de desmatamento entre os municípios estudados e não segue um padrão definido por critérios externos, ou seja, ser exposto não indica, por si só, um nível de desmatamento inaceitável.

Por fim, 21 municípios maranhenses parcialmente inseridos na Amazônia Legal foram considerados integralmente, seguindo a convenção do IBGE. A série do Cerrado é bienal antes de 2013; por isso, as janelas de três anos referentes a 2013 e 2014 incorporam a distribuição do incremento de 2011–2012. Além disso, os valores monetários são nominais e não devem ser interpretados como crescimento real do crédito.

## Documentação

- `docs/decisoes.md`: decisões, verificações e resultados, em ordem cronológica.
- `docs/consultas_verificacao.sql`: as consultas SQL que sustentam as verificações.
- `docs/dicionario_dados.md`: origem e definição de cada variável.
- `USO_DE_IA.md`: como a inteligência artificial foi usada no projeto.
