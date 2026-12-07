-- =====================================================================
-- 05_plsql.sql  |  Regras de negócio em PL/SQL
-- 2 functions + 4 procedures (reexecutável: CREATE OR REPLACE)
--
-- Códigos de erro de negócio (RAISE_APPLICATION_ERROR):
--   -20001 leitor ou exemplar não encontrado (empréstimo)
--   -20002 leitor suspenso
--   -20003 exemplar indisponível
--   -20004 limite de empréstimos em aberto excedido
--   -20005 empréstimo já devolvido
--   -20006 empréstimo não encontrado (devolução)
--   -20010 empréstimo não encontrado (cálculo de multa)
--   -20011 leitor não encontrado (contagem de empréstimos)
--   -20030 data de referência inválida
--   -20040 e-mail já cadastrado
-- =====================================================================

-- ---------------------------------------------------------------------
-- FUNCTION fn_calcular_multa
-- Regra: R$ 1,00 por dia de atraso em relação à data prevista.
-- IN : p_id_emprestimo, p_dt_referencia (data da devolução; padrão hoje)
-- Retorna o valor da multa (0 se não houve atraso).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_calcular_multa (
  p_id_emprestimo IN emprestimo.id_emprestimo%TYPE,
  p_dt_referencia IN DATE DEFAULT SYSDATE
) RETURN NUMBER IS
  c_valor_dia   CONSTANT NUMBER := 1.00;
  v_dt_prevista emprestimo.dt_prevista_devolucao%TYPE;
  v_dias        NUMBER;
BEGIN
  SELECT dt_prevista_devolucao
    INTO v_dt_prevista
    FROM emprestimo
   WHERE id_emprestimo = p_id_emprestimo;

  v_dias := TRUNC(p_dt_referencia) - TRUNC(v_dt_prevista);

  IF v_dias <= 0 THEN
    RETURN 0;
  END IF;
  RETURN v_dias * c_valor_dia;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20010, 'Empréstimo não encontrado: ' || p_id_emprestimo);
END fn_calcular_multa;
/

-- ---------------------------------------------------------------------
-- FUNCTION fn_total_emprestimos_abertos
-- Conta os empréstimos não devolvidos de um leitor.
-- IN : p_id_leitor
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_total_emprestimos_abertos (
  p_id_leitor IN leitor.id_leitor%TYPE
) RETURN NUMBER IS
  v_id    leitor.id_leitor%TYPE;
  v_total NUMBER;
BEGIN
  -- garante que o leitor existe
  SELECT id_leitor INTO v_id FROM leitor WHERE id_leitor = p_id_leitor;

  SELECT COUNT(*)
    INTO v_total
    FROM emprestimo
   WHERE id_leitor = p_id_leitor
     AND dt_devolucao IS NULL;
  RETURN v_total;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20011, 'Leitor não encontrado: ' || p_id_leitor);
END fn_total_emprestimos_abertos;
/

-- ---------------------------------------------------------------------
-- PROCEDURE sp_cadastrar_leitor
-- IN : p_nome, p_email, p_telefone
-- OUT: p_id_leitor (id gerado)
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_cadastrar_leitor (
  p_nome      IN  leitor.nome%TYPE,
  p_email     IN  leitor.email%TYPE,
  p_telefone  IN  leitor.telefone%TYPE,
  p_id_leitor OUT leitor.id_leitor%TYPE
) IS
BEGIN
  INSERT INTO leitor (nome, email, telefone)
  VALUES (p_nome, p_email, p_telefone)
  RETURNING id_leitor INTO p_id_leitor;

  COMMIT;
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    ROLLBACK;
    p_id_leitor := NULL;
    RAISE_APPLICATION_ERROR(-20040, 'E-mail já cadastrado: ' || p_email);
  WHEN OTHERS THEN
    ROLLBACK;
    p_id_leitor := NULL;
    RAISE;
END sp_cadastrar_leitor;
/

-- ---------------------------------------------------------------------
-- PROCEDURE sp_registrar_emprestimo
-- Regras: leitor ATIVO; no máximo 3 empréstimos em aberto;
--         exemplar DISPONIVEL.
-- IN : p_id_leitor, p_id_exemplar, p_dias (prazo; padrão 14)
-- OUT: p_id_emprestimo
-- Transação: INSERT + UPDATE juntos; COMMIT no sucesso, ROLLBACK no erro.
-- O FOR UPDATE trava o exemplar: se dois atendentes tentarem emprestar o
-- mesmo exemplar ao mesmo tempo, o segundo espera e depois vê o status
-- já alterado (e recebe o erro -20003).
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_registrar_emprestimo (
  p_id_leitor     IN  leitor.id_leitor%TYPE,
  p_id_exemplar   IN  exemplar.id_exemplar%TYPE,
  p_dias          IN  NUMBER DEFAULT 14,
  p_id_emprestimo OUT emprestimo.id_emprestimo%TYPE
) IS
  c_limite CONSTANT NUMBER := 3;
  e_leitor_suspenso       EXCEPTION;
  e_limite_excedido       EXCEPTION;
  e_exemplar_indisponivel EXCEPTION;
  v_situacao leitor.situacao%TYPE;
  v_status   exemplar.status%TYPE;
BEGIN
  SELECT situacao INTO v_situacao
    FROM leitor
   WHERE id_leitor = p_id_leitor;

  IF v_situacao <> 'ATIVO' THEN
    RAISE e_leitor_suspenso;
  END IF;

  IF fn_total_emprestimos_abertos(p_id_leitor) >= c_limite THEN
    RAISE e_limite_excedido;
  END IF;

  SELECT status INTO v_status
    FROM exemplar
   WHERE id_exemplar = p_id_exemplar
     FOR UPDATE;

  IF v_status <> 'DISPONIVEL' THEN
    RAISE e_exemplar_indisponivel;
  END IF;

  INSERT INTO emprestimo (id_exemplar, id_leitor, dt_emprestimo, dt_prevista_devolucao)
  VALUES (p_id_exemplar, p_id_leitor, TRUNC(SYSDATE), TRUNC(SYSDATE) + p_dias)
  RETURNING id_emprestimo INTO p_id_emprestimo;

  UPDATE exemplar SET status = 'EMPRESTADO' WHERE id_exemplar = p_id_exemplar;

  COMMIT;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    ROLLBACK;
    p_id_emprestimo := NULL;
    RAISE_APPLICATION_ERROR(-20001, 'Leitor ou exemplar não encontrado.');
  WHEN e_leitor_suspenso THEN
    ROLLBACK;
    p_id_emprestimo := NULL;
    RAISE_APPLICATION_ERROR(-20002, 'Leitor suspenso: não pode pegar livros.');
  WHEN e_limite_excedido THEN
    ROLLBACK;
    p_id_emprestimo := NULL;
    RAISE_APPLICATION_ERROR(-20004, 'Limite de ' || c_limite || ' empréstimos em aberto atingido.');
  WHEN e_exemplar_indisponivel THEN
    ROLLBACK;
    p_id_emprestimo := NULL;
    RAISE_APPLICATION_ERROR(-20003, 'Exemplar indisponível (status: ' || v_status || ').');
  WHEN OTHERS THEN
    ROLLBACK;
    p_id_emprestimo := NULL;
    RAISE;
END sp_registrar_emprestimo;
/

-- ---------------------------------------------------------------------
-- PROCEDURE sp_registrar_devolucao
-- Regras: empréstimo deve existir e estar em aberto; multa via
--         fn_calcular_multa; exemplar volta a DISPONIVEL.
-- IN : p_id_emprestimo
-- OUT: p_multa (valor cobrado)
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_registrar_devolucao (
  p_id_emprestimo IN  emprestimo.id_emprestimo%TYPE,
  p_multa         OUT emprestimo.multa_valor%TYPE
) IS
  e_ja_devolvido EXCEPTION;
  v_id_exemplar  emprestimo.id_exemplar%TYPE;
  v_dt_devolucao emprestimo.dt_devolucao%TYPE;
BEGIN
  SELECT id_exemplar, dt_devolucao
    INTO v_id_exemplar, v_dt_devolucao
    FROM emprestimo
   WHERE id_emprestimo = p_id_emprestimo
     FOR UPDATE;

  IF v_dt_devolucao IS NOT NULL THEN
    RAISE e_ja_devolvido;
  END IF;

  p_multa := fn_calcular_multa(p_id_emprestimo, SYSDATE);

  UPDATE emprestimo
     SET dt_devolucao = TRUNC(SYSDATE),
         multa_valor  = p_multa
   WHERE id_emprestimo = p_id_emprestimo;

  UPDATE exemplar SET status = 'DISPONIVEL' WHERE id_exemplar = v_id_exemplar;

  COMMIT;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    ROLLBACK;
    p_multa := NULL;
    RAISE_APPLICATION_ERROR(-20006, 'Empréstimo não encontrado: ' || p_id_emprestimo);
  WHEN e_ja_devolvido THEN
    ROLLBACK;
    p_multa := NULL;
    RAISE_APPLICATION_ERROR(-20005, 'Este empréstimo já foi devolvido.');
  WHEN OTHERS THEN
    ROLLBACK;
    p_multa := NULL;
    RAISE;
END sp_registrar_devolucao;
/

-- ---------------------------------------------------------------------
-- PROCEDURE sp_relatorio_atrasos
-- Lista (DBMS_OUTPUT) os empréstimos em atraso na data informada, usando
-- cursor com parâmetro e FOR loop, e soma as multas devidas.
-- IN : p_data (data de referência)
-- OUT: p_total_multa (soma das multas devidas na data)
-- Somente leitura: não há COMMIT/ROLLBACK.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_relatorio_atrasos (
  p_data         IN  DATE,
  p_total_multa  OUT NUMBER
) IS
  CURSOR c_atrasos (pc_data DATE) IS
    SELECT e.id_emprestimo,
           l.nome AS leitor,
           li.titulo,
           e.dt_prevista_devolucao
      FROM emprestimo e
      JOIN leitor   l  ON l.id_leitor   = e.id_leitor
      JOIN exemplar x  ON x.id_exemplar = e.id_exemplar
      JOIN livro    li ON li.id_livro   = x.id_livro
     WHERE e.dt_devolucao IS NULL
       AND e.dt_prevista_devolucao < TRUNC(pc_data)
     ORDER BY e.dt_prevista_devolucao;
  v_multa NUMBER;
BEGIN
  IF p_data IS NULL THEN
    RAISE_APPLICATION_ERROR(-20030, 'Informe a data de referência.');
  END IF;

  p_total_multa := 0;
  FOR r IN c_atrasos(p_data) LOOP
    v_multa := fn_calcular_multa(r.id_emprestimo, p_data);
    p_total_multa := p_total_multa + v_multa;
    DBMS_OUTPUT.PUT_LINE('Empr. ' || r.id_emprestimo || ' | ' || r.leitor || ' | ' ||
                         r.titulo || ' | previsto ' || TO_CHAR(r.dt_prevista_devolucao, 'DD/MM/YYYY') ||
                         ' | multa R$ ' || TO_CHAR(v_multa, 'FM990.00'));
  END LOOP;
END sp_relatorio_atrasos;
/
