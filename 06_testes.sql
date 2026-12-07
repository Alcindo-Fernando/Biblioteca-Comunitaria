-- =====================================================================
-- 06_testes.sql  |  Testes das functions e procedures
-- ANTES de rodar: execute 01_ddl, 02_dados, 03_views e 05_plsql.
-- Para repetir os testes, rode 01_ddl.sql e 02_dados.sql de novo
-- (os testes alteram dados e fazem COMMIT).
-- Data de referência do relatório: 30/11/2026.
-- =====================================================================
SET SERVEROUTPUT ON

-- T1: fn_calcular_multa (esperado: T003 previsto 19/11 -> 11 dias -> 11)
DECLARE
  v_id emprestimo.id_emprestimo%TYPE;
BEGIN
  SELECT e.id_emprestimo INTO v_id
    FROM emprestimo e JOIN exemplar x ON x.id_exemplar = e.id_exemplar
   WHERE x.codigo_tombo = 'T003' AND e.dt_devolucao IS NULL;
  DBMS_OUTPUT.PUT_LINE('T1 multa em 30/11/2026 = ' || fn_calcular_multa(v_id, DATE '2026-11-30'));
END;
/

-- T2: fn_calcular_multa com empréstimo inexistente (esperado: erro -20010)
BEGIN
  DBMS_OUTPUT.PUT_LINE('T2 ' || fn_calcular_multa(99999));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T2 erro esperado: ' || SQLERRM);
END;
/

-- T3: fn_total_emprestimos_abertos (esperado: Pedro = 2)
DECLARE
  v_id leitor.id_leitor%TYPE;
BEGIN
  SELECT id_leitor INTO v_id FROM leitor WHERE email = 'pedro.santos@exemplo.com';
  DBMS_OUTPUT.PUT_LINE('T3 abertos do Pedro = ' || fn_total_emprestimos_abertos(v_id));
END;
/

-- T4: fn_total_emprestimos_abertos com leitor inexistente (esperado: -20011)
BEGIN
  DBMS_OUTPUT.PUT_LINE('T4 ' || fn_total_emprestimos_abertos(99999));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T4 erro esperado: ' || SQLERRM);
END;
/

-- T5: sp_relatorio_atrasos (esperado: 2 linhas, total R$ 17)
DECLARE
  v_total NUMBER;
BEGIN
  sp_relatorio_atrasos(DATE '2026-11-30', v_total);
  DBMS_OUTPUT.PUT_LINE('T5 total de multas devidas = ' || v_total);
END;
/

-- T6: sp_relatorio_atrasos com data nula (esperado: -20030)
DECLARE
  v_total NUMBER;
BEGIN
  sp_relatorio_atrasos(NULL, v_total);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T6 erro esperado: ' || SQLERRM);
END;
/

-- T7: sp_cadastrar_leitor com sucesso, e depois com e-mail repetido (-20040)
DECLARE
  v_id leitor.id_leitor%TYPE;
BEGIN
  sp_cadastrar_leitor('Carla Mendes', 'carla.mendes@exemplo.com', '16990000006', v_id);
  DBMS_OUTPUT.PUT_LINE('T7 leitor cadastrado, id = ' || v_id);
  sp_cadastrar_leitor('Carla Outra', 'carla.mendes@exemplo.com', NULL, v_id);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T7 erro esperado: ' || SQLERRM);
END;
/

-- T8: sp_registrar_emprestimo com sucesso (João pega T005)
DECLARE
  v_leitor   leitor.id_leitor%TYPE;
  v_exemplar exemplar.id_exemplar%TYPE;
  v_emp      emprestimo.id_emprestimo%TYPE;
BEGIN
  SELECT id_leitor   INTO v_leitor   FROM leitor   WHERE email = 'joao.pereira@exemplo.com';
  SELECT id_exemplar INTO v_exemplar FROM exemplar WHERE codigo_tombo = 'T005';
  sp_registrar_emprestimo(v_leitor, v_exemplar, 14, v_emp);
  DBMS_OUTPUT.PUT_LINE('T8 empréstimo criado, id = ' || v_emp);
END;
/

-- T9: exemplar indisponível (Maria tenta T003, que está emprestado) -> -20003
DECLARE
  v_leitor   leitor.id_leitor%TYPE;
  v_exemplar exemplar.id_exemplar%TYPE;
  v_emp      emprestimo.id_emprestimo%TYPE;
BEGIN
  SELECT id_leitor   INTO v_leitor   FROM leitor   WHERE email = 'maria.silva@exemplo.com';
  SELECT id_exemplar INTO v_exemplar FROM exemplar WHERE codigo_tombo = 'T003';
  sp_registrar_emprestimo(v_leitor, v_exemplar, 14, v_emp);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T9 erro esperado: ' || SQLERRM);
END;
/

-- T10: leitor suspenso (Lucas tenta T010) -> -20002
DECLARE
  v_leitor   leitor.id_leitor%TYPE;
  v_exemplar exemplar.id_exemplar%TYPE;
  v_emp      emprestimo.id_emprestimo%TYPE;
BEGIN
  SELECT id_leitor   INTO v_leitor   FROM leitor   WHERE email = 'lucas.oliveira@exemplo.com';
  SELECT id_exemplar INTO v_exemplar FROM exemplar WHERE codigo_tombo = 'T010';
  sp_registrar_emprestimo(v_leitor, v_exemplar, 14, v_emp);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T10 erro esperado: ' || SQLERRM);
END;
/

-- T11: limite de 3 empréstimos (Pedro tem 2; o 3º passa, o 4º falha -20004)
DECLARE
  v_leitor   leitor.id_leitor%TYPE;
  v_exemplar exemplar.id_exemplar%TYPE;
  v_emp      emprestimo.id_emprestimo%TYPE;
BEGIN
  SELECT id_leitor INTO v_leitor FROM leitor WHERE email = 'pedro.santos@exemplo.com';

  SELECT id_exemplar INTO v_exemplar FROM exemplar WHERE codigo_tombo = 'T008';
  sp_registrar_emprestimo(v_leitor, v_exemplar, 14, v_emp);
  DBMS_OUTPUT.PUT_LINE('T11 3º empréstimo do Pedro criado, id = ' || v_emp);

  SELECT id_exemplar INTO v_exemplar FROM exemplar WHERE codigo_tombo = 'T010';
  sp_registrar_emprestimo(v_leitor, v_exemplar, 14, v_emp);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T11 erro esperado: ' || SQLERRM);
END;
/

-- T12: sp_registrar_devolucao com atraso (Ana devolve T007; multa depende de hoje)
DECLARE
  v_emp   emprestimo.id_emprestimo%TYPE;
  v_multa emprestimo.multa_valor%TYPE;
BEGIN
  SELECT e.id_emprestimo INTO v_emp
    FROM emprestimo e JOIN exemplar x ON x.id_exemplar = e.id_exemplar
   WHERE x.codigo_tombo = 'T007' AND e.dt_devolucao IS NULL;
  sp_registrar_devolucao(v_emp, v_multa);
  DBMS_OUTPUT.PUT_LINE('T12 devolução registrada, multa = R$ ' || v_multa);
END;
/

-- T13: devolver de novo o mesmo empréstimo -> -20005
DECLARE
  v_emp   emprestimo.id_emprestimo%TYPE;
  v_multa emprestimo.multa_valor%TYPE;
BEGIN
  SELECT e.id_emprestimo INTO v_emp
    FROM emprestimo e JOIN exemplar x ON x.id_exemplar = e.id_exemplar
   WHERE x.codigo_tombo = 'T007' AND e.dt_devolucao IS NOT NULL
     AND e.dt_emprestimo = DATE '2026-11-10';
  sp_registrar_devolucao(v_emp, v_multa);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T13 erro esperado: ' || SQLERRM);
END;
/

-- T14: devolução de empréstimo inexistente -> -20006
DECLARE
  v_multa emprestimo.multa_valor%TYPE;
BEGIN
  sp_registrar_devolucao(99999, v_multa);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('T14 erro esperado: ' || SQLERRM);
END;
/

-- Conferência final
SELECT * FROM vw_acervo_disponivel ORDER BY titulo;
