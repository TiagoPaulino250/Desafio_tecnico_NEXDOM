-- ============================================================
-- NEXDOM HEALTHTECH - TESTE TECNICO JR PL/SQL
-- Parte 1: Logica de Programacao (40 pontos)
-- ============================================================
-- INSTRUCAO: Preencha os blocos PL/SQL abaixo com suas solucoes.
-- Nao remova os comentarios de enunciado.
-- Execute: SET SERVEROUTPUT ON  antes de testar procedures.
-- ============================================================


-- ------------------------------------------------------------
-- DESAFIO 1.1 - Calculo de Coparticipacao (15 pontos)
-- ------------------------------------------------------------
-- Implemente uma FUNCTION PL/SQL que receba o tipo do procedimento
-- e o valor total, retornando o valor de coparticipacao a ser
-- cobrado do beneficiario, conforme a tabela:
--
--   TIPO           | COPART. | TETO (R$)
--   ---------------+---------+----------
--   Consulta       |   20%   |    50,00
--   Exame simples  |   30%   |    80,00
--   Exame complexo |   15%   |   200,00
--   Internacao     |   10%   |   500,00
--   Outro          |    0%   |    ---
--
-- Exemplos:
--   Internacao R$ 8.000,00 -> retorna R$ 500,00 (atingiu o teto)
--   Consulta   R$   180,00 -> retorna R$  36,00 (20%, sem atingir teto)
--
-- Requisito: documente o tratamento de valores NULL e tipos desconhecidos.
-- ------------------------------------------------------------

CREATE OR REPLACE FUNCTION fn_calcular_coparticipacao(
    p_tipo_procedimento IN VARCHAR2,
    p_valor_total       IN NUMBER
) RETURN NUMBER IS

    -- Declare suas variaveis locais aqui
    v_percentual  NUMBER;
    v_teto        NUMBER;
    v_copart      NUMBER;
    v_retorno     NUMBER;
BEGIN

    -- Escreva sua logica aqui
    -- Dica: use IF/ELSIF ou CASE para cada tipo
    if p_tipo_procedimento is null or p_valor_total is null then
        return 0;
    end if;
    
    if p_tipo_procedimento = 'Consulta' then
        v_percentual := 0.2;
        v_teto := 50;
    elsif p_tipo_procedimento = 'Exame simples' then
        v_percentual := 0.3;
        v_teto := 80;
    elsif p_tipo_procedimento = 'Exame complexo' then
        v_percentual := 0.15;
        v_teto := 200;
    elsif p_tipo_procedimento = 'Internacao' then
        v_percentual := 0.1;
        v_teto := 500;
    else
        return 0;
    end if;
    
    v_retorno := round(p_valor_total * v_percentual, 2);
    
    if v_retorno > v_teto then
        v_retorno := v_teto;
    end if;

    RETURN v_retorno; -- Substitua pelo valor calculado correto

END fn_calcular_coparticipacao;
/

-- Testes (descomente para validar):
-- SELECT fn_calcular_coparticipacao('Internacao',   8000) FROM dual; -- esperado: 500,00
-- SELECT fn_calcular_coparticipacao('Consulta',      180) FROM dual; -- esperado:  36,00
-- SELECT fn_calcular_coparticipacao('Exame simples', 200) FROM dual; -- esperado:  60,00
-- SELECT fn_calcular_coparticipacao('Exame complexo',1500)FROM dual; -- esperado: 200,00
-- SELECT fn_calcular_coparticipacao(NULL,            100) FROM dual; -- esperado:   0,00
-- SELECT fn_calcular_coparticipacao('Desconhecido',  100) FROM dual; -- esperado:   0,00


-- ------------------------------------------------------------
-- DESAFIO 1.2 - Analise de Elegibilidade (15 pontos)
-- ------------------------------------------------------------
-- Implemente uma FUNCTION PL/SQL que determine se um beneficiario
-- esta elegivel para realizar um procedimento.
--
-- Verificar NESTA ORDEM de prioridade:
--   1. Beneficiario deve estar com status ATIVO
--   2. Carencia deve ter expirado:
--      data_inicio_vigencia + dias_carencia <= SYSDATE
--   3. Plano do beneficiario deve cobrir o procedimento
--   4. Beneficiario nao pode ter debito em aberto ha mais de 60 dias
--
-- Retornar exatamente uma das strings:
--   'ELEGIVEL' | 'INATIVO' | 'CARENCIA' | 'NAO_COBERTO' | 'INADIMPLENTE'
--
-- Requisito: teste pelo menos 3 cenarios distintos com os dados inseridos.
-- ------------------------------------------------------------

CREATE OR REPLACE FUNCTION fn_verificar_elegibilidade(
    p_id_beneficiario IN NUMBER,
    p_id_procedimento IN NUMBER
) RETURN VARCHAR2 IS

    -- Declare suas variaveis locais aqui
    v_retorno varchar2(50);
    v_status varchar2(10);
    v_data_inicio_vigencia date;
    v_dias_carencia number;
    v_count number;
BEGIN

    -- Escreva sua logica aqui
    if p_id_beneficiario is null then
        v_retorno := 'Beneficiário não informado';
        goto retorno;
    elsif p_id_procedimento is null then
        v_retorno := 'Procedimento não informado';
        goto retorno;
    end if;
    
    select status, data_inicio_vigencia
    into v_status, v_data_inicio_vigencia
    from beneficiario
    where id = p_id_beneficiario;
    
    if v_status != 'ATIVO' then
        v_retorno := 'INATIVO';
        goto retorno;
    end if;
    
    select dias_carencia
    into v_dias_carencia
    from procedimento
    where id = p_id_procedimento;
    
    if v_data_inicio_vigencia + v_dias_carencia > sysdate then
        v_retorno := 'CARENCIA';
        goto retorno;
    end if;
    
    select count(1)
    into v_count
    from cobranca
    where id_beneficiario = p_id_beneficiario
    and data_pagamento is null
    and sysdate - data_vencimento > 60;
    
    if v_count > 0 then
        v_retorno := 'INADIMPLENTE';
        goto retorno;
    end if;
    
    v_retorno := 'ELEGIVEL';
    
    <<retorno>>
    RETURN v_retorno; -- Substitua pelo resultado correto

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        -- Trate o caso de ID inexistente

        RETURN 'ID não encontrado';

END fn_verificar_elegibilidade;
/

-- Testes (descomente para validar - escolha pelo menos 3 cenarios):
-- Cenario: beneficiario INATIVO
-- SELECT fn_verificar_elegibilidade(4, 1) FROM dual; -- Fernando Costa, INATIVO

-- Cenario: adicione outros cenarios com base nos dados inseridos
-- SELECT fn_verificar_elegibilidade(1, 4) FROM dual;
-- SELECT fn_verificar_elegibilidade(3, 5) FROM dual;
-- SELECT fn_verificar_elegibilidade(7, 3) FROM dual;

-- Documente aqui qual resultado voce esperava e qual obteve:
-- Cenario 1: id_beneficiario= 1, id_procedimento= 4 | Esperado: INADIMPLENTE | Obtido: INADIMPLENTE
-- Cenario 2: id_beneficiario= 3, id_procedimento= 5 | Esperado: ELEGIVEL | Obtido: ELEGIVEL
-- Cenario 3: id_beneficiario= 7, id_procedimento= 3 | Esperado: ELEGIVEL | Obtido: ELEGIVEL


-- ------------------------------------------------------------
-- DESAFIO 1.3 - Tabela de Reajuste Composto (10 pontos)
-- ------------------------------------------------------------
-- Escreva uma PROCEDURE que receba:
--   p_percentual: percentual de reajuste anual (ex: 5 representa 5%)
--   p_anos:       numero de anos a projetar
--
-- Exiba via DBMS_OUTPUT o valor do plano a cada ano.
-- Valor inicial fixo: R$ 350,00
-- Reajuste: composto (aplicado ano a ano sobre o valor acumulado)
-- Formato obrigatorio: "Ano N: R$ VALOR" com 2 casas decimais
--
-- Saida esperada para p_percentual=5, p_anos=4:
--   Ano 1: R$ 367,50
--   Ano 2: R$ 385,88
--   Ano 3: R$ 405,17
--   Ano 4: R$ 425,43
-- ------------------------------------------------------------

CREATE OR REPLACE PROCEDURE sp_tabela_reajuste(
    p_percentual IN NUMBER,
    p_anos       IN NUMBER
) IS

    -- Declare suas variaveis locais aqui
    v_valor number := 350;
BEGIN
    
    -- Escreva sua logica aqui
    -- Dica: use um loop FOR de 1 ate p_anos
    if nvl(p_anos, 0) = 0 then
        return;
    end if;
    
    for i in 1..p_anos 
    loop
        v_valor := v_valor + (v_valor*(p_percentual/100));
        dbms_output.put_line('Ano ' || i ||': R$ ' || trim(to_char(round(v_valor, 2), '99999999D99')));
    end loop;

END sp_tabela_reajuste;
/

-- Teste (descomente para validar):
-- SET SERVEROUTPUT ON
-- EXEC sp_tabela_reajuste(5, 4);
-- EXEC sp_tabela_reajuste(10, 3);
