-- Consultas de verificação executadas no console do BigQuery em 03/12/2026.
-- Sustentam as afirmações registradas em docs/decisoes.md.
-- Projeto de faturamento: credito-rural-case. Fonte dos dados: projeto público basedosdados.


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