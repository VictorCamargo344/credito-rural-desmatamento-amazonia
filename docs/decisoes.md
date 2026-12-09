# Registro de decisões e observações

As consultas que sustentam as verificações estão em `docs/consultas_verificacao.sql`.

## 03/12/2026

### Municípios
- Amazônia Legal: 773 municípios (IBGE 2024), via coluna `amazonia_legal` da tabela `br_bd_diretorios_brasil.municipio`.
- Boa Esperança do Norte (MT), código 5101837, excluído do painel, que fica com 772 municípios. Criado por lei estadual em 2000, teve a criação validada pelo STF em outubro de 2023 e foi instalado em 1º de janeiro de 2025, com território desmembrado de Sorriso e Nova Ubiratã. Não existia como município em 2013–2023; o crédito e o desmatamento desse território estão registrados nos municípios de origem. Verificado em 04/12: o código não aparece em nenhuma linha da base de crédito nem da tabela do Prodes.
- Maranhão: 21 municípios parcialmente na Amazônia Legal; seguida a convenção do IBGE de considerá-los integralmente. Vai para limitações.

### Sicor: estrutura das tabelas
- A tabela `operacao` possui 30,2 milhões de linhas, 6,4 GB e é particionada por `ano_emissao` (2013–2026).
- A mesma operação (`id_referencia_bacen`) pode ocupar diversas linhas (ordens, `numero_ordem`). Contratos são contados como valores distintos de `id_referencia_bacen`.
- Verificado em 03/12 (amostra de 5 contratos com várias ordens, 2020): cada ordem é um item com `id_empreendimento` e `valor_parcela_credito` próprios. O valor da operação é a soma das ordens; somar `valor_parcela_credito` não duplica valores. Consequência: um contrato pode ter ordens com finalidades diferentes, então a contagem de contratos por finalidade pode somar mais que o total de contratos. Validado em 04/12 contra o total publicado pelo BCB (ver "Validação com o Banco Central").
- A tabela `operacao` não tem município, só UF (`sigla_uf`).
- O município (`id_municipio`, 7 dígitos) está em `recurso_publico_complemento_operacao` (24,6 milhões de linhas), que cobre essencialmente as operações com fontes públicas/controladas. Segundo a descrição da tabela na Base dos Dados, são as fontes com `indicador_recurso_publico = 1` em `fonte_recurso`, e operações com recursos livres têm cobertura inferior a 2%, por desenho da fonte.
- Junção entre `operacao` e o complemento pelo par `id_referencia_bacen` + `numero_ordem`.
- As tabelas `recurso_publico_mutuario` e `recurso_publico_propriedade` contêm CPF/CNPJ. Essas colunas não são usadas: a análise é municipal e não requer dados pessoais.
- Verificado em 03/12: o par `id_referencia_bacen` + `numero_ordem` é único nas duas tabelas em 2013–2023 (`operacao`: 23.334.339 linhas e pares distintos; complemento: 18.811.339 linhas e pares distintos). Em 2020, todas as 1.554.645 linhas do complemento encontram par na `operacao` (junção um para um).
- Verificado em 03/12: as tabelas do Sicor têm restrição de acesso por linha, mas ela não afeta 2013–2023. Comparando a contagem por ano com as linhas armazenadas por partição (`INFORMATION_SCHEMA.PARTITIONS`), os números batem em todos os anos de 2013 a 2025, nas duas tabelas. As linhas restritas estão em 2026 ou além, com uma exceção: 16.956 linhas do complemento sem `ano_emissao` (partição `__NULL__`), que não podem ser atribuídas a um ano. Mesmo no pior caso, seriam 0,09% das linhas do complemento em 2013–2023, efeito desprezível.

### Universo de crédito
- Universo: crédito rural com recursos públicos ou controlados, 2013–2023. Entre as tabelas do Sicor na Base dos Dados, o município da operação aparece apenas em `recurso_publico_complemento_operacao`. Verificado em 03/12: `operacao`, `liberacao`, `saldo`, `recurso_publico_mutuario`, `recurso_publico_propriedade` e `recurso_publico_gleba` não têm coluna de município.
- MDCR (BCB): traz crédito agregado por município, mas, pelos recursos listados no portal de dados abertos, os recortes por instituição financeira e por programa não descem ao nível municipal. Por isso não foi usada como base principal.
- Cobertura preliminar: em 2020, no Brasil, 80,8% das linhas da `operacao` encontram par no complemento (1.554.645 de 1.924.778). Não foi medida por valor nem restrita à Amazônia Legal: o universo do estudo é definido pelo próprio complemento, então essa cobertura não altera as parcelas.

### Base de crédito município-ano
- Agregação: soma de `valor_parcela_credito` e contagem de `id_referencia_bacen` distintos por município e ano, filtrando a Amazônia Legal por junção com `br_bd_diretorios_brasil.municipio`.
- Resultado da consulta (03/12): 8.139 linhas de município-ano em 2013–2023, de 8.492 possíveis (772 × 11). As 353 combinações ausentes são municípios sem nenhuma operação com recurso público naquele ano. Em 2020: 727 de 772 municípios com crédito.
- Os municípios sem operação num ano entram na base com valor zero, e não como ausentes: "não recebeu crédito" é informação, e excluí-los alteraria as parcelas de exposição. Verificado em 04/12: a base completa tem 8.492 linhas, das quais 353 com crédito zero.
- A contagem de contratos distintos é feita dentro de cada município: um contrato com ordens em municípios diferentes conta uma vez em cada um.

## 04/12/2026

### Prodes: estrutura da tabela
- Tabela `br_inpe_prodes.municipio_bioma`: 156.864 linhas, 10,5 MB, não particionada, a partir de 2000. Uma linha por município, bioma e ano. Colunas de área: `area_total`, `desmatado`, `vegetacao_natural`, `nao_vegetacao_natural` e `hidrografia`.
- Verificado em 04/12 (Porto Velho, 1100205, 2000–2023): `desmatado` é o estoque acumulado, não o desmatamento do ano. Ele só cresce entre anos; as quatro categorias somam a `area_total`; e `desmatado` + `vegetacao_natural` é constante (32.905,2 em 2000 e em 2023), ou seja, cada área desmatada sai da vegetação natural.
- Consequência: o desmatamento anual (incremento) é calculado como a diferença do `desmatado` entre anos consecutivos. Exemplo: Porto Velho em 2020, 10.893,5 − 10.443,9 = 449,6 km².
- Unidade: km². Verificado em 04/12: a soma de `area_total` dos municípios da Amazônia Legal em 2023 é cerca de 5,03 milhões, compatível com a área oficial da Amazônia Legal (5.014.107,875 km², IBGE); a pequena diferença vem dos municípios do Maranhão contados integralmente.
- Malha municipal: o Prodes usa a malha anterior à criação de Boa Esperança do Norte (o código 5101837 não aparece na tabela). Crédito e desmatamento do território estão nos mesmos municípios de origem; as bases são coerentes.

### Desmatamento: biomas
- Em 2023, os municípios da Amazônia Legal se distribuem em Amazônia (556 municípios), Cerrado (332) e Pantanal (13). Como a soma (901) supera os 772 municípios, cerca de 130 municípios têm área em mais de um bioma.
- Decisão: o desmatamento do município é a soma de todos os biomas presentes nele. Justificativa: a unidade de análise é o município e o crédito não tem bioma; a CPI também cruza o Prodes em todos os biomas. Restringir ao bioma Amazônia zeraria, por definição, o desmatamento dos municípios só de Cerrado ou Pantanal. Ressalva para as limitações: no Cerrado, o Código Florestal permite desmatar uma fração maior da propriedade, e o Prodes não distingue desmatamento legal de ilegal. A restrição ao bioma Amazônia seria um teste de robustez possível, não realizado.
- Verificado em 04/12 (Cerrado, Amazônia Legal, 2010–2023): o estoque desmatado cresce todo ano, e a série é anual em 2013–2023. Em 2011 e 2012 o incremento é idêntico (3.760,2 km²), sinal de mapeamento bienal antes de 2013, com o desmatamento do biênio dividido igualmente.

### Base de desmatamento município-ano
- Script 03: soma dos biomas por município-ano, incremento anual calculado com `lag()` dentro de cada município, após ordenar por ano; média dos últimos 3 anos calculada com `lag()` de 1 e 2 anos. Consulta a partir de 2010 para permitir a média de 2013. Verificado em 04/12: 772 municípios presentes nos 11 anos, nenhum incremento ou média ausente, nenhum incremento negativo; Porto Velho em 2020 = 449,6 km² e média de 2015 = 270,8 km², iguais aos cálculos manuais.
- Distribuição do desmatamento anual (município-ano, 2013–2023): 88,7% dos municípios-ano têm desmatamento maior que zero. Absoluto: mediana 4,1 km²; P75 16,9; P90 40,6; P99 194,1. Relativo à área do município: mediana 0,16% ao ano; P75 0,48%; P90 1,0%; P99 2,2%.

### Definição de exposição
- Um município-ano é "exposto" quando tem desmatamento recente acima do limiar; a parcela exposta é o crédito contratado em municípios expostos dividido pelo crédito total.
- Por que é necessário um limiar: como 88,7% dos municípios-ano têm algum desmatamento, a regra "desmatamento maior que zero" marcaria quase todos como expostos e não discriminaria.
- Medida principal: desmatamento relativo à área do município (% da área por ano), que mede a intensidade e não favorece municípios grandes. Medida alternativa: desmatamento absoluto (km² por ano). A comparação entre as duas mostra se o crédito exposto está em municípios grandes que desmatam muito em km² ou em municípios onde o desmatamento pesa mais no território.
- Janela: média anual dos anos Prodes t−2, t−1 e t para o crédito do ano civil t. Justificativa: capta o padrão recente do município e é menos sensível a anos atípicos; a média mantém a escala "por ano". O ano Prodes t vai de agosto de t−1 a julho de t; a janela cobre, portanto, de agosto de t−3 a julho de t. Exige dados do Prodes a partir de 2010. Limitação: no Cerrado, 2011 e 2012 são a média do biênio, o que afeta as janelas de 2013 e 2014.
- Limiar: percentil 75 da distribuição da medida (média de 3 anos), calculado uma única vez com todos os municípios-ano de 2013–2023 e aplicado como régua fixa a todo o período. Não é recalculado ano a ano, o que forçaria 25% de expostos em cada ano e apagaria a evolução no tempo. Com a régua fixa, a proporção de expostos varia entre anos e entre municípios; 25% é apenas a média do período.
- Leitura: como cerca de 25% dos municípios-ano são expostos por construção, uma parcela de crédito exposto acima de 25% indica crédito concentrado nos municípios que mais desmatam; abaixo, sub-representado.
- Sensibilidade: parcela exposta também calculada com os limiares P50 e P90, apresentada na Tabela 1 do paper.
- O limiar é relativo aos próprios municípios da Amazônia Legal: mede crédito para os municípios que mais desmatam na região, não desmatamento ilegal ou acima de um padrão externo, que não existe em nível municipal.

### Base analítica (script 04)
- Junção de crédito e desmatamento por município-ano (8.492 linhas), medida relativa (`desmatamento_rel_3a` = média de 3 anos ÷ área do município) e marcação de exposição nas duas medidas.
- Limiares calculados em 04/12: relativo = 0,48% da área por ano (0,004835); absoluto = 17,0 km² por ano (16,97). Verificado: cerca de 25% dos municípios-ano ficam acima de cada limiar.
- Resultado preliminar (04/12, 2013–2023): parcela do crédito exposta de 28,8% pela medida relativa e 47,6% pela medida absoluta.

### Quebras do crédito (script 05)
- Uma única consulta traz o crédito por município, ano, finalidade, atividade, porte e segmento da instituição (76.153 linhas em 2013–2023).
- Tabelas de códigos juntadas com `LEFT JOIN`, para que operações sem correspondência no catálogo sejam mantidas com a categoria vazia, em vez de descartadas. Verificado em 04/12: as chaves são únicas (`empreendimento`: 3.319 linhas e ids distintos; `instituicao_financeira`: 652 linhas e CNPJs distintos), e o total de crédito de 2020 é o mesmo antes e depois das junções (R$ 17.646.244.724).
- Finalidade e atividade: da tabela `empreendimento`. São 4 finalidades (custeio, investimento, comercialização, industrialização) e 2 atividades (agrícola, pecuária).
- Porte: código `id_categoria_emitente`, traduzido pelo `dicionario`: 2222 pequeno, 3333 médio, 4444 grande produtor. Os códigos 5555 (todas as categorias, 2012–2013), 7777 e 8888 (repasse a cooperativa singular e central, 2013–2018) não têm porte e formam a categoria "Não classificado".
- Tipo de instituição: a partir do `segmento` da tabela `instituicao_financeira`, em 4 grupos: banco público; banco privado; cooperativa (cooperativa de crédito + banco cooperativo, mesmo modelo); outros (banco de desenvolvimento e sociedade de crédito, com poucas operações no universo).
- Cobertura das categorias (04/12, valor do crédito em 2013–2023): sem finalidade 0%; porte não classificado 0,16%; instituição "Outros" 0,19%. Todas as instituições do universo têm segmento.

### Resultados (script 06)
- Valores em reais são nominais (sem correção pela inflação). As parcelas não são afetadas, pois dividem valores do mesmo ano; o crescimento do volume de crédito entre 2013 e 2023 inclui a inflação do período. No paper, volumes citados como "valores nominais".
- Crédito total do universo em 2013–2023: R$ 192,6 bilhões (nominais). Verificado em 04/12: o mesmo total nas tabelas de evolução, finalidade, porte, instituição e atividade, e a participação soma 1 em cada quebra.
- Tabelas em `outputs/`: parcela exposta geral com sensibilidade (P50, P75, P90), evolução anual, e quebras por finalidade, porte, tipo de instituição e atividade.
- Gráficos em `outputs/`: evolução anual (parcelas exposta relativa e absoluta, e proporção de municípios expostos como referência); parcela exposta por tipo de instituição e por porte (medida relativa, com a parcela do crédito total como referência). Nos gráficos de barras, "Outros" e "Não classificado" ficam de fora por somarem 0,2% do crédito cada.

### Validação com o Banco Central
- Verificado em 04/12: o critério de soma (somar `valor_parcela_credito` das ordens) reproduz o total oficial publicado pelo BCB. Comparação para Rondônia em 2020, todas as fontes de recurso: MDCR (recurso "Contratos por Região e UF", soma de custeio, investimento, comercialização e industrialização) = R$ 4.175.769.688,26; Sicor, tabela `operacao` da Base dos Dados = R$ 4.175.401.688,26. Diferença de R$ 368.000,00 (0,009%).
- A comparação usa um estado, e não o Brasil, porque a API da MDCR retorna no máximo 10.000 linhas por consulta (RO em 2020 tem 604 linhas). A conta validada é a mesma em qualquer recorte. Usa todas as fontes de recurso, e não só as públicas, para comparar o mesmo conjunto de operações nas duas bases sem depender do mapeamento entre os códigos de fonte de recurso da MDCR e do Sicor.
- A diferença, em valor redondo, sugere poucas operações registradas de forma distinta nas duas bases, provavelmente por datas de atualização diferentes (a MDCR é atualizada mensalmente pelo BCB; a tabela da Base dos Dados é um retrato) ou por operações desclassificadas após o registro. Não altera nenhum resultado.
- Consequência: como o total da MDCR para RO em 2020 coincide com a soma de todas as operações do Sicor (incluindo recursos livres), a MDCR inclui o crédito com recursos livres.
- Consulta à MDCR (API OData do BCB): https://olinda.bcb.gov.br/olinda/servico/SICOR/versao/v2/odata/RegiaoUF?$top=10000&$filter=AnoEmissao%20eq%20'2020'%20and%20nomeUF%20eq%20'RO'&$format=text/csv&$select=nomeUF,AnoEmissao,VlCusteio,VlInvestimento,VlComercializacao,VlIndustrializacao. Os valores vêm com vírgula como separador decimal.

### Confronto com a CPI (Tabela 7)
- Recorte comparável: parcela exposta deste estudo em 2020–2023, o período mais próximo do da CPI (2020–2024; os dados deste estudo vão até 2023). Calculada com as marcações de exposição do limiar do período inteiro (régua fixa), e não com um limiar recalculado só para 2020–2023. Resultado: 31,7% pela medida relativa e 48,4% pela absoluta. Referências da CPI (Souza et al., 2024, conforme o enunciado do case): 36% (desmatamento desde 2009, por imóvel), 17% (desmatamento 2020–2023, por imóvel) e 7% (desmatamento 2020–2023, por gleba).
- Os números não medem a mesma coisa; a proximidade entre 31,7% e 36% não é uma confirmação. Diferenças:
  1. Universo: CPI mede o crédito subsidiado em todo o Brasil; este estudo, o crédito com recursos públicos ou controlados (conjunto mais amplo, que inclui recursos obrigatórios sem subsídio) apenas na Amazônia Legal, onde o desmatamento é maior. O recorte regional tende a elevar a parcela deste estudo.
  2. Unidade de análise: CPI usa o imóvel (o crédito é exposto se a propriedade desmatou); este estudo usa o município (todo o crédito de um município exposto conta, inclusive o de propriedades que não desmataram; e o crédito de propriedades que desmataram em municípios de baixo desmatamento não conta). O efeito líquido não tem sinal definido.
  3. Definição de desmatamento: CPI considera qualquer desmatamento no imóvel; este estudo exige intensidade acima do P75 da Amazônia Legal, régua mais exigente, que tende a baixar a parcela.
  4. Período e janela: CPI 2020–2024, com desmatamento acumulado desde 2009 na versão de 36% (janela longa, que tende a elevar a parcela); este estudo 2020–2023, com janela de 3 anos.
  5. Agregação municipal: a medida deste estudo identifica onde o crédito foi, não quem o recebeu. Mede presença do crédito em territórios de desmatamento intenso, não financiamento a desmatadores.
- Leitura: as abordagens são complementares. A da CPI responde quanto crédito foi para propriedades que desmataram; a deste estudo, quanto crédito se concentra nos territórios de desmatamento mais intenso, com série longa (2013–2023), dados abertos e sem cruzamento geoespacial no nível do imóvel.

### Estimação em painel (script 07)
- Objetivo: ir além da descrição, como pede a trilha Pesquisa, medindo se, dentro de um mesmo município, anos de desmatamento mais intenso estão associados a mais crédito. Interpretação como associação condicional, não como efeito causal.
- Especificação principal: log(1 + crédito) = β × desmatamento relativo de 3 anos (em pontos percentuais da área do município) + efeito fixo de município + efeito fixo de ano; erros-padrão agrupados por município (`fixest::feols`). Efeito fixo de município controla características fixas (tamanho, solo, vocação agrícola); efeito fixo de ano controla choques comuns (Selic, Plano Safra, preços de commodities); o agrupamento corrige a dependência entre anos de um mesmo município.
- Robustez 1 (zeros): PPML com o crédito em nível (`fixest::fepois`), que incorpora os 353 municípios-ano com crédito zero sem o log(1 + x).
- Robustez 2 (ordem temporal): desmatamento da janela anterior (t−3 a t−1), anterior ao crédito do ano t; 2013 sai da estimação (7.720 observações).
- Resultados (04/12): principal β = 0,299 (EP 0,068), +34,8% de crédito por +1 p.p. de área desmatada por ano (IC 95%: +17,9% a +54,1%); PPML β = 0,235 (EP 0,067), +26,5%; defasado β = 0,245 (EP 0,058), +27,7%. Todos significativos a 0,1%. Em termos de distribuição, passar do 1º ao 3º quartil do desmatamento relativo (0,44 p.p.) corresponde a cerca de +14% de crédito no modelo principal.
- Leitura: a associação positiva entre desmatamento e crédito aparece dentro dos municípios ao longo do tempo, não só entre municípios; é robusta à forma de tratar os zeros e à defasagem do desmatamento.
- Limites (vão para o paper): o coeficiente não é causal, por (1) causalidade reversa entre crédito e abertura de área; (2) fatores que variam no tempo dentro do município e não são controlados (preços locais, fiscalização, infraestrutura); (3) agregação municipal, que não informa sobre propriedades individuais. Não há fonte de variação exógena, como a Resolução CMN 3.545/2008 usada na literatura citada no case.
- Reprodutibilidade: desativada a restauração automática do `.RData` no RStudio e removido o arquivo `.RData` do projeto, para que os scripts não dependam de objetos de sessões anteriores.

### Execução completa (run_all.R)
- `run_all.R`, na raiz do projeto, executa os scripts 01 a 07 na ordem. Cada script roda num ambiente isolado (`source(..., local = new.env())`), de modo que nenhum depende de objetos deixados na memória pelo anterior; os scripts se comunicam apenas pelos arquivos salvos em `data/processed/`.
- Autenticação: `options(gargle_oauth_email = TRUE)` faz o `bigrquery` usar o token salvo sem o menu interativo de escolha de conta. Na primeira execução em uma máquina nova, o navegador abre uma vez para o login.
- Verificado em 04/12: execução completa sem erro e sem menu de autenticação, gerando as tabelas e os gráficos em `outputs/`.
- Teste do zero (04/12): repositório clonado do GitHub numa pasta nova; `renv::restore()` instalou os pacotes, o `.Renviron` foi criado a partir do `.Renviron.example`, e o `run_all.R` rodou sem erro em 29 segundos (com resultados de consultas em cache no BigQuery; sem cache, estimativa de 1 a 2 minutos). Depois da execução, `git status` indicou nenhuma alteração: as tabelas e os gráficos regerados são idênticos, byte a byte, aos do repositório.
