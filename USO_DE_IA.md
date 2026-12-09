# Uso de inteligência artificial

Este arquivo registra como usei inteligência artificial (IA) neste projeto: em quais etapas, o que aceitei, o que corrigi e como verifiquei o que as ferramentas produziram.

## Ferramenta

- **Claude (Anthropic)**, em conversa contínua ao longo do projeto.
- **Outro assistente de IA**, uma única vez, para redigir parte de um parágrafo do paper (seção 3.5; detalhes abaixo).

Usei a IA como mentor técnico: ela explicava conceitos, propunha caminhos e revisava meu código; eu escrevia o código, executava as consultas e tomava as decisões. A IA não tinha acesso aos dados: todas as consultas ao BigQuery e todas as execuções em R foram feitas por mim, e a IA trabalhava sobre os resultados que eu enviava e sobre as saídas versionadas no repositório público.

## Em quais etapas

| Etapa | Como a IA foi usada |
|---|---|
| Planejamento | Organizar as etapas do case dentro do prazo e priorizar o que tinha maior risco (acesso aos dados) |
| Acesso aos dados | Orientar a configuração do Google Cloud, do BigQuery e da conexão no R (`bigrquery`, `DBI`, `.Renviron`) |
| Exploração das tabelas | Ajudar a ler esquemas e descrições das tabelas do Sicor e do Prodes e a formular as verificações |
| SQL | Explicar conceitos (`JOIN`, `GROUP BY`, `COUNT(DISTINCT)`, partições) e revisar as consultas que eu escrevia |
| Código em R | Em parte dos scripts, fornecer esqueletos com lacunas que eu preenchia; nos demais, revisar código que eu já trazia pronto; em ambos os casos, explicar funções (`lag`, `case_when`, `left_join`, `fixest`) e revisar cada trecho antes da execução |
| Decisões metodológicas | Discutir alternativas (universo, biomas, medida e limiar de exposição, janela, especificação da regressão), com prós e contras; a escolha final foi minha em cada caso |
| Interpretação | Discutir a leitura dos resultados e os limites da interpretação, em especial o caráter não causal |
| Documentação | Redigir versões iniciais do `decisoes.md`, do `consultas_verificacao.sql`, do dicionário de dados e do README, a partir das decisões e verificações feitas; revisei cada uma |
| Auditoria e revisão final do repositório | Conferir, a meu pedido, o repositório no GitHub após cada etapa (arquivos, versões, `renv.lock`, saídas); na revisão final, corrigir ortografia, padronizar comentários dos scripts (sem alterar o código) e alinhar a documentação ao que foi verificado, alterações que conferi antes do commit |
| Policy paper: estrutura | Propor o roteiro do paper (seções, o que cada uma deve conter e os números de cada resultado) |
| Policy paper: redação | Redigir a primeira versão da metodologia, do resumo e das recomendações, que reescrevi ou adaptei, corrigindo algumas coisas; na introdução e nos resultados, o texto partiu de mim e a IA revisou parágrafo por parágrafo, conferindo os números e propondo correções de redação e de conteúdo, algumas extensas (seções 3.3 e 3.4) |
| Policy paper: limitações | Escritas por mim; a IA apontou problemas de lógica e de redação sem reescrever o conteúdo |
| Policy paper: referências e formatação | Verificar autores, títulos e dados de publicação das referências; ajustar a formatação do documento (espaçamento, tamanho das figuras) sem alterar o texto |
| Apresentação | Montar a primeira versão dos slides (estrutura, textos curtos e gráficos) a partir do paper; ajustei o conteúdo e o visual ao meu estilo (títulos, capa, logo) e a IA padronizou as posições dos elementos a meu pedido |

## O que aceitei sem alteração (após verificar)

- A **estrutura do repositório** (pastas, `.gitignore`, `renv`), o **`run_all.R`** e o padrão de **checagens com `stopifnot()`** em cada script.
- A **padronização de comentários e cabeçalhos** dos scripts: o código era meu, e a IA reorganizou os comentários para explicar o porquê de cada etapa.
- As **versões iniciais da documentação**, depois de conferir cada número contra os resultados que eu mesmo tinha obtido.

Nenhum número foi aceito sem conferência: todos os valores vêm de consultas e scripts que executei ou de contas simples sobre essas saídas (como os 84,7% do crédito exposto), que conferi.

## O que foi corrigido

**Erros da IA:**

1. **Número de municípios da Amazônia Legal.** A IA informou 772 municípios como referência para validar minha primeira consulta. A consulta retornou 773. A conferência na fonte mostrou que o número correto, na lista do IBGE de 2024, é 773: o 772 era de uma lista anterior. (Exemplo detalhado abaixo.)
2. **Afirmação sobre o universo de crédito.** A IA propôs justificar o universo dizendo que o complemento de recursos públicos era "o único universo do Sicor em que o município é observável", sem ter verificado as demais tabelas. Questionei se a frase era 100% correta. Verificamos então as outras cinco tabelas do Sicor (nenhuma tem município) e a MDCR do Banco Central, e a frase foi reescrita para dizer só o que foi verificado.
3. **Limitação irrelevante.** A IA registrou como limitação as linhas com acesso restrito no BigQuery, que estavam fora do período do estudo (2026 em diante). Questionei por que algo que não entra nos cálculos seria limitação; a nota foi corrigida para registrar apenas a verificação, e a única parte que toca o período (16.956 linhas sem ano, no máximo 0,09%) foi tratada como desprezível.
4. **Autoria de uma referência.** A IA indicou que o working paper de 2013 (Assunção et al.) tinha os mesmos quatro autores do artigo de 2020. Ao verificar a publicação original, constatou-se que a versão de 2013 tem três autores; a referência e a citação no texto foram corrigidas.
5. **Leitura errada do PDF.** Na revisão do paper, a IA afirmou que faltava o espaço entre dois parágrafos da metodologia, com base no texto extraído do PDF. Contestei; a conferência da página renderizada mostrou que o parágrafo começava na página seguinte e que não havia erro.
6. **Ritmo e verificação.** Em vários momentos a IA tirou conclusões e deixou verificações "para depois". Pedi que as verificações fossem feitas antes de seguir, para evitar retrabalho. Foi assim que verificamos, antes de qualquer soma, a unicidade da chave de junção, a forma como o valor se distribui entre as ordens de um contrato e a restrição de acesso por linha.

**Ajustes de decisões propostas pela IA, a partir dos dados:**

- A proposta inicial de **cinco grupos de instituição financeira** foi reduzida para quatro quando os dados mostraram que os bancos de desenvolvimento apareciam em apenas 2 linhas do universo.

**Erros meus apontados na revisão:** a IA também identificou erros no meu código antes ou depois da execução, como um `=` no lugar de `==` em uma checagem, a medida de desmatamento usada no lugar da marcação de exposição dentro de um filtro e um `+` faltando em um gráfico. Em todos os casos, entendi o erro e corrigi o código.

**Uso do outro assistente de IA:** na seção 3.5 do paper (estimação), usei outro assistente para redigir as frases sobre as especificações alternativas e a ressalva causal. Conferi os números contra a `tabela_estimacao.csv` e submeti o trecho à revisão. Uma frase foi removida por ser imprecisa: afirmava que a associação persistia "também" dentro dos municípios, quando o modelo com efeito fixo de município usa apenas a variação dentro de cada município.

## Exemplo concreto de erro e como foi identificado

**O erro:** no primeiro dia, ao validar a lista de municípios, a IA indicou que a consulta deveria retornar 772 municípios da Amazônia Legal.

**Como foi identificado:** a consulta retornou 773. Em vez de supor que a consulta estava errada, conferimos a fonte: a publicação do IBGE de 2024 lista 773 municípios (Mato Grosso passou de 141 para 142). O número da IA vinha de uma versão anterior da lista.

**O que isso gerou:** a investigação da diferença revelou o município novo, Boa Esperança do Norte (MT), instalado em 2025. Como ele não existia no período do estudo, decidimos excluí-lo do painel (772 municípios) e verificamos que ele não aparece nem no crédito nem no Prodes. Um erro da ferramenta, conferido contra os dados, levou a uma decisão metodológica documentada.

**A lição que apliquei no resto do projeto:** números informados pela IA são hipóteses a conferir, não referências. Por isso o projeto tem uma checagem embutida em cada script e um registro (`docs/consultas_verificacao.sql`) das consultas que sustentam cada afirmação.

## Responsabilidade

Todas as decisões metodológicas são minhas, e todo o código foi executado e conferido por mim. A seção de limitações foi escrita por mim. Posso explicar e alterar qualquer trecho do repositório e do paper, inclusive os que tiveram redação inicial da IA.
