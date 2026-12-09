-- Consultas de verificação executadas no console do BigQuery em 03 e 04/12/2026.
-- Sustentam as afirmações registradas em docs/decisoes.md.
-- Projeto de faturamento: o projeto do Google Cloud de quem executa (GCP_PROJECT). Fonte dos dados: projeto público basedosdados.


-- 1. Número de municípios da Amazônia Legal
-- Resultado: 773
SELECT COUNT(*) AS n_municipios
FROM `basedosdados.br_bd_diretorios_brasil.municipio`
WHERE amazonia_legal = 1;


-- 2. Linhas da operacao em 2020
-- Resultado: 1.924.778
SELECT COUNT(*) AS n_linhas_operacao
FROM `basedosdados.br_bcb_sicor.operacao`
WHERE ano_emissao = 2020;


-- 3. Linhas da operacao que encontram par no complemento (município), 2020
-- Resultado: 1.554.645 (80,8% das linhas da operacao em 2020)
SELECT COUNT(*) AS n_linhas_pareadas
FROM `basedosdados.br_bcb_sicor.operacao` AS o
INNER JOIN `basedosdados.br_bcb_sicor.recurso_publico_complemento_operacao` AS c
  ON o.id_referencia_bacen = c.id_referencia_bacen
  AND o.numero_ordem = c.numero_ordem
WHERE o.ano_emissao = 2020
  AND c.ano_emissao = 2020;


-- 4. Unicidade do par id_referencia_bacen + numero_ordem na operacao, 2013-2023
-- Resultado: 23.334.339 linhas e 23.334.339 pares distintos (par único)
SELECT
  COUNT(*) AS n_linhas,
  COUNT(DISTINCT CONCAT(id_referencia_bacen, '-', numero_ordem)) AS n_pares_distintos
FROM `basedosdados.br_bcb_sicor.operacao`
WHERE ano_emissao BETWEEN 2013 AND 2023;


-- 5. Unicidade do par id_referencia_bacen + numero_ordem no complemento, 2013-2023
-- Resultado: 18.811.339 linhas e 18.811.339 pares distintos (par único)
-- Em 2020: 1.554.645 linhas, igual ao total pareado da consulta 3 (junção um para um)
SELECT
  COUNT(*) AS n_linhas,
  COUNT(DISTINCT CONCAT(id_referencia_bacen, '-', numero_ordem)) AS n_pares_distintos
FROM `basedosdados.br_bcb_sicor.recurso_publico_complemento_operacao`
WHERE ano_emissao BETWEEN 2013 AND 2023;


-- 6. Amostra de linhas da operacao ordenadas por contrato e ordem, 2020
-- Resultado: as 50 primeiras linhas têm numero_ordem = 1 (nenhum contrato com várias ordens na amostra)
SELECT id_referencia_bacen, numero_ordem, id_empreendimento, valor_parcela_credito
FROM `basedosdados.br_bcb_sicor.operacao`
WHERE ano_emissao = 2020
ORDER BY id_referencia_bacen, numero_ordem
LIMIT 50;


-- 7. Contratos com pelo menos duas ordens, 2020 (numero_ordem é STRING)
-- Resultado: 509617784, 509617797, 509617836, 509617837, 509617841
SELECT id_referencia_bacen
FROM `basedosdados.br_bcb_sicor.operacao`
WHERE ano_emissao = 2020
  AND numero_ordem = '2'
ORDER BY id_referencia_bacen
LIMIT 5;


-- 8. Todas as ordens dos 5 contratos da consulta 7
-- Resultado: cada ordem tem id_empreendimento e valor_parcela_credito próprios;
-- o valor da operação é a soma das ordens
SELECT id_referencia_bacen, numero_ordem, id_empreendimento, valor_parcela_credito
FROM `basedosdados.br_bcb_sicor.operacao`
WHERE ano_emissao = 2020
  AND id_referencia_bacen IN ('509617784', '509617797', '509617836', '509617837', '509617841')
ORDER BY id_referencia_bacen, numero_ordem;


-- 9. Linhas visíveis por ano: operacao (2013-2026)
-- Resultado: soma 2013-2023 = 23.334.339; soma total visível = 29.044.979 (tabela armazena 30.249.738)
SELECT ano_emissao, COUNT(*) AS n_linhas
FROM `basedosdados.br_bcb_sicor.operacao`
GROUP BY ano_emissao
ORDER BY ano_emissao;


-- 10. Linhas armazenadas por partição: operacao
-- Resultado: 2013-2025 iguais à consulta 9; __UNPARTITIONED__ = 2.144.116 (939.357 visíveis em 2026)
SELECT partition_id, total_rows
FROM `basedosdados.br_bcb_sicor.INFORMATION_SCHEMA.PARTITIONS`
WHERE table_name = 'operacao'
ORDER BY partition_id;


-- 11. Linhas visíveis por ano: complemento (2013-2026)
-- Resultado: soma 2013-2023 = 18.811.339; soma total visível = 23.534.643 (tabela armazena 24.576.404)
SELECT ano_emissao, COUNT(*) AS n_linhas
FROM `basedosdados.br_bcb_sicor.recurso_publico_complemento_operacao`
GROUP BY ano_emissao
ORDER BY ano_emissao;


-- 12. Linhas armazenadas por partição: complemento
-- Resultado: 2013-2025 iguais à consulta 11; __UNPARTITIONED__ = 1.812.625 (787.820 visíveis em 2026);
-- __NULL__ = 16.956 (invisíveis, sem ano)
SELECT partition_id, total_rows
FROM `basedosdados.br_bcb_sicor.INFORMATION_SCHEMA.PARTITIONS`
WHERE table_name = 'recurso_publico_complemento_operacao'
ORDER BY partition_id;

-- 13. Crédito por município, 2020 (Brasil, antes do filtro da Amazônia Legal)
SELECT
  c.id_municipio,
  SUM(o.valor_parcela_credito) AS valor_total,
  COUNT(DISTINCT o.id_referencia_bacen) AS n_contratos
FROM `basedosdados.br_bcb_sicor.operacao` AS o
INNER JOIN `basedosdados.br_bcb_sicor.recurso_publico_complemento_operacao` AS c
  ON o.id_referencia_bacen = c.id_referencia_bacen
  AND o.numero_ordem = c.numero_ordem
WHERE o.ano_emissao = 2020
  AND c.ano_emissao = 2020
GROUP BY c.id_municipio
ORDER BY valor_total DESC;


-- 14. Crédito por município da Amazônia Legal, 2020
-- Resultado: 727 municípios com ao menos uma operação (de 773; antes da exclusão de Boa Esperança do Norte)
SELECT
  c.id_municipio,
  SUM(o.valor_parcela_credito) AS valor_total,
  COUNT(DISTINCT o.id_referencia_bacen) AS n_contratos
FROM `basedosdados.br_bcb_sicor.operacao` AS o
INNER JOIN `basedosdados.br_bcb_sicor.recurso_publico_complemento_operacao` AS c
  ON o.id_referencia_bacen = c.id_referencia_bacen
  AND o.numero_ordem = c.numero_ordem
INNER JOIN `basedosdados.br_bd_diretorios_brasil.municipio` AS m
  ON c.id_municipio = m.id_municipio
WHERE o.ano_emissao = 2020
  AND c.ano_emissao = 2020
  AND m.amazonia_legal = 1
GROUP BY c.id_municipio
ORDER BY valor_total DESC;


-- 15. Crédito por município-ano da Amazônia Legal, 2013-2023 (base do script 02)
-- Resultado: 8.139 linhas de município-ano (máximo possível: 773 x 11 = 8.503; antes da exclusão de Boa Esperança do Norte)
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
  c.id_municipio;
  
  
-- 16. Prodes: série de um município (Porto Velho), para entender a coluna desmatado
-- Resultado: desmatado só cresce (estoque acumulado); as quatro categorias somam area_total
SELECT
  ano,
  bioma,
  area_total,
  desmatado,
  vegetacao_natural,
  nao_vegetacao_natural,
  hidrografia
FROM `basedosdados.br_inpe_prodes.municipio_bioma`
WHERE id_municipio = '1100205'
ORDER BY
  bioma,
  ano;


-- 17. Prodes: Boa Esperança do Norte existe na tabela?
-- Resultado: nenhuma linha (malha municipal anterior à criação do município)
SELECT
  ano,
  bioma,
  desmatado
FROM `basedosdados.br_inpe_prodes.municipio_bioma`
WHERE id_municipio = '5101837'
ORDER BY ano;


-- 18. Prodes: biomas nos municípios da Amazônia Legal, 2023
-- Resultado: Amazônia 556, Cerrado 332, Pantanal 13 municípios; área total ~5,03 milhões de km²
SELECT
  p.bioma,
  COUNT(DISTINCT p.id_municipio) AS n_municipios,
  SUM(p.area_total) AS area_total
FROM `basedosdados.br_inpe_prodes.municipio_bioma` AS p
INNER JOIN `basedosdados.br_bd_diretorios_brasil.municipio` AS m
  ON p.id_municipio = m.id_municipio
WHERE m.amazonia_legal = 1
  AND p.ano = 2023
GROUP BY
  p.bioma
ORDER BY
  p.bioma;


-- 19. Prodes: estoque desmatado do Cerrado na Amazônia Legal, 2010-2023
-- Resultado: cresce todo ano; incrementos de 2011 e 2012 idênticos (3.760,2 km²), mapeamento bienal antes de 2013
SELECT
  p.ano,
  SUM(p.desmatado) AS desmatado_total
FROM `basedosdados.br_inpe_prodes.municipio_bioma` AS p
INNER JOIN `basedosdados.br_bd_diretorios_brasil.municipio` AS m
  ON p.id_municipio = m.id_municipio
WHERE m.amazonia_legal = 1
  AND p.bioma = 'Cerrado'
  AND p.ano BETWEEN 2010 AND 2023
GROUP BY
  p.ano
ORDER BY
  p.ano;
  

-- 20. Empreendimento: unicidade da chave id_empreendimento
-- Resultado: 3.319 linhas e 3.319 ids distintos (chave única; a junção com operacao não duplica crédito)
SELECT
  COUNT(*) AS n_linhas,
  COUNT(DISTINCT id_empreendimento) AS n_ids_distintos
FROM `basedosdados.br_bcb_sicor.empreendimento`;


-- 21. Empreendimento: categorias de finalidade e atividade no catálogo
-- Resultado: 4 finalidades (Comercialização, Custeio, Industrialização, Investimento)
-- x 2 atividades (Agrícola, Pecuário(a)); 1 empreendimento com finalidade e atividade nulas
SELECT
  COUNT(*) AS n,
  finalidade,
  atividade
FROM `basedosdados.br_bcb_sicor.empreendimento`
GROUP BY
  finalidade,
  atividade
ORDER BY
  finalidade,
  atividade;


-- 22. Dicionário: códigos da categoria do emitente (porte do produtor)
-- Resultado: 2222 Pequeno, 3333 Médio, 4444 Grande Produtor Rural (2013 em diante);
-- 5555 Todas as categorias (2012-2013); 7777 e 8888 Repasse a cooperativa singular/central (2013-2018)
SELECT *
FROM `basedosdados.br_bcb_sicor.dicionario`
WHERE nome_coluna = 'id_categoria_emitente';



-- 23. Instituição financeira: unicidade da chave cnpj_basico
-- Resultado: 652 linhas e 652 CNPJs distintos (chave única; a junção com operacao não duplica crédito)
SELECT
  COUNT(*) AS n_linhas,
  COUNT(DISTINCT cnpj_basico) AS n_cnpj_distintos
FROM `basedosdados.br_bcb_sicor.instituicao_financeira`;


-- 24. Instituição financeira: segmentos
-- Resultado: Cooperativa de crédito 567, Banco privado 45, sem segmento 16, Banco de desenvolvimento 10,
-- Banco público 8, Sociedade de crédito 4, Banco cooperativo 2 (contagem de instituições, não de crédito)
SELECT
  COUNT(*) AS n,
  segmento
FROM `basedosdados.br_bcb_sicor.instituicao_financeira`
GROUP BY segmento
ORDER BY n DESC;


-- 25. Total de crédito de 2020 após as junções com as tabelas de códigos
-- Resultado: R$ 17.646.244.724, igual ao total de 2020 da base do script 02
-- (os LEFT JOIN com empreendimento e instituicao_financeira não perdem nem duplicam crédito)
SELECT
  SUM(o.valor_parcela_credito) AS valor_total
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
WHERE o.ano_emissao = 2020
  AND c.ano_emissao = 2020
  AND m.amazonia_legal = 1;
  
-- 26. Validação com o BCB: crédito total de Rondônia em 2020, todas as fontes (Sicor)
-- Resultado: R$ 4.175.401.688,26. MDCR (BCB), mesmo recorte: R$ 4.175.769.688,26.
-- Diferença de R$ 368.000,00 (0,009%): o critério de somar as ordens reproduz o total oficial.
-- A consulta à MDCR está registrada em docs/decisoes.md (seção "Validação com o Banco Central").
SELECT
  SUM(valor_parcela_credito) AS valor_total
FROM `basedosdados.br_bcb_sicor.operacao`
WHERE ano_emissao = 2020
  AND sigla_uf = 'RO';
