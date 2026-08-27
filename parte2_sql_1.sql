-- ============================================================
-- NEXDOM HEALTHTECH - TESTE TECNICO JR PL/SQL
-- Parte 2: SQL e Modelagem (35 pontos)
-- ============================================================
-- INSTRUCAO: Escreva suas queries nos espacos indicados.
-- Substitua os comentarios "-- ..." pelo codigo SQL.
-- Justifique suas decisoes de modelagem em comentarios SQL.
-- ============================================================


-- ------------------------------------------------------------
-- DESAFIO 2.1 - Consulta Analitica por Plano (12 pontos)
-- ------------------------------------------------------------
-- Retorne, para cada plano, a quantidade de autorizacoes
-- do mes atual agrupadas por status, o valor total aprovado
-- e o ticket medio por autorizacao aprovada.
-- Ordene pelo total aprovado de forma decrescente.
--
-- Colunas esperadas na saida:
--   descricao_plano | status | qtd | total_aprovado | ticket_medio
--
-- Obs: justifique abaixo o que voce exibe para ticket_medio
--      quando o status nao e 'APROVADA'.
-- ------------------------------------------------------------

-- ESCREVA SUA QUERY AQUI:
SELECT
    a.descricao descricao_plano,
    c.status,
    count(1) qtd,
    sum(nvl(c.valor_aprovado, 0)) total_aprovado,
    round(sum(nvl(c.valor_aprovado, 0)) / count(1), 2) ticket_medio
FROM
    plano a,
    beneficiario b,
    autorizacao c
WHERE
    a.id = b.id_plano and
    b.id = c.id_beneficiario and
    extract(month from c.data_solicitacao) = extract(month from sysdate)
GROUP BY
    a.descricao,
    c.status
ORDER BY
    total_aprovado desc;

-- Justificativa para ticket_medio quando status != 'APROVADA':
-- R: como não houve qualquer menção sobre como tratar o ticket_medio para 
-- status != 'APROVADA', e os valores de qualquer status diferente de 'APROVADA' 
-- atualmente é zero, apenas mantive o valor retornado da mesma forma que é 
-- feito para o status 'APROVADA', assim sempre retornará zero, sem ocasionar 
-- erro na consulta, caso fosse necessário retornar um valor nulo, ou algo 
-- diferente para os demais status, faria da seguinte forma:
-- decode(c.status 'APROVADA', round(sum(nvl(valor_aprovado, 0)) / count(1), 2), valor_definido)


-- ------------------------------------------------------------
-- DESAFIO 2.2 - Inadimplencia (12 pontos)
-- ------------------------------------------------------------
-- Identifique beneficiarios ATIVOS com cobrancas vencidas
-- ha mais de 30 dias e ainda nao pagas (data_pagamento IS NULL).
--
-- Para cada beneficiario retornar:
--   nome | descricao_plano | qtd_cobrancas_em_aberto
--   | valor_total_em_aberto | data_vencimento_mais_antiga
--
-- Regras:
--   - Excluir beneficiarios com status INATIVO ou CANCELADO
--   - Ordenar pelo valor_total_em_aberto decrescente
-- ------------------------------------------------------------

-- ESCREVA SUA QUERY AQUI:
SELECT
    a.nome,
    b.descricao descricao_plano,
    count(1) qtd_cobrancas_em_aberto,
    sum(valor) valor_total_em_aberto,
    min(data_vencimento) data_vencimento_mais_antiga
FROM
    beneficiario a,
    plano b,
    cobranca c
WHERE
    a.id_plano = b.id and
    a.id = c.id_beneficiario and
    sysdate - c.data_vencimento > 30 and
    data_pagamento is null and
    a.status not in ('INATIVO', 'CANCELADO')
GROUP BY
    a.nome,
    b.descricao 
ORDER BY
    valor_total_em_aberto desc;
