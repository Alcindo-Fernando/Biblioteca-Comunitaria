-- Seguranca do sistema da biblioteca
-- para criar e excluir usuarios e roles

-- Exclui o usuario se ja existir
BEGIN
  EXECUTE IMMEDIATE 'DROP USER usr_atendente CASCADE';
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE <> -1918 THEN RAISE; END IF;
END;
/

-- Exclui a role se ja existir
BEGIN
  EXECUTE IMMEDIATE 'DROP ROLE rl_atendente';
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE <> -1919 THEN RAISE; END IF;
END;
/

-- Criacao da role
CREATE ROLE rl_atendente;

-- Acesso as views
GRANT SELECT  ON vw_acervo_disponivel    TO rl_atendente;
GRANT SELECT  ON vw_emprestimos_abertos  TO rl_atendente;

-- Acesso as procedures e functions
GRANT EXECUTE ON sp_cadastrar_leitor     TO rl_atendente;
GRANT EXECUTE ON sp_registrar_emprestimo TO rl_atendente;
GRANT EXECUTE ON sp_registrar_devolucao  TO rl_atendente;
GRANT EXECUTE ON sp_relatorio_atrasos    TO rl_atendente;
GRANT EXECUTE ON fn_calcular_multa       TO rl_atendente;
GRANT EXECUTE ON fn_total_emprestimos_abertos TO rl_atendente;

-- Criacao do usuario atendente
-- A senha deve ser definida fora do repositorio
CREATE USER usr_atendente IDENTIFIED BY "DEFINIR_SENHA_AQUI";

-- Libera a conexao e associa a role
GRANT CREATE SESSION TO usr_atendente;
GRANT rl_atendente   TO usr_atendente;

-- Testes de acesso do atendente
-- Informar o nome do esquema utilizado

-- Deve permitir a consulta
-- SELECT * FROM <ESQUEMA_DONO>.vw_acervo_disponivel;

-- Nao deve permitir a exclusao
-- DELETE FROM <ESQUEMA_DONO>.emprestimo;