No DESAFIO 1.2 da parte1_logica_1 não foi possível definir a seguinte regra:
	3. Plano do beneficiario deve cobrir o procedimento
	
Motivo: não há uma ligação entre as tabelas de procedimento e plano, tornando inviável identificar qual procedimento é coberto por cada plano.
Visando tornar possível tal regra, seria necessário criar uma nova tabela responsável por salvar quais procedimentos fazem parte de cada plano, como por exemplo:

CREATE TABLE procedimento_plano (
    id              NUMBER PRIMARY KEY,
    id_procedimento NUMBER REFERENCES procedimento(id),
    id_plano        NUMBER REFERENCES plano(id),
    status  		VARCHAR2(20) DEFAULT 'ATIVO',
);

Com isso seria possível realizar adicionar a seguinte query na função fn_verificar_elegibilidade:

select count(1)
into v_count
from beneficiario a,
	 plano b,
	 procedimento_plano c
where a.id_plano = b.id
and b.id = c.id_plano
and c.status = 'ATIVO'
and a.id = p_id_beneficiario
and c.id_procedimento = p_id_procedimento;

E em seguida adicionaria a seguinte condição:

if v_count = 0 then
	v_retorno := 'NAO_COBERTO';
	goto retorno;
end if;
