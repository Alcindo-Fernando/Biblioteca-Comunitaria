# Resultados dos Testes — PL/SQL (`06_testes.sql`)

**Responsável:** Integrante 2 (PL/SQL e regras de negócio)  
**Data da execução (simulada):** 07/12/2026  
**Pré-requisitos executados:** `01_ddl.sql`, `02_dados.sql`, `03_views.sql` e `05_plsql.sql` (com `SET SERVEROUTPUT ON`)  

---

## Resumo dos 14 Casos de Teste

| Teste | Rotina avaliada | Cenário | Resultado esperado | Saída obtida (`DBMS_OUTPUT`) | Status |
|---|---|---|---|---|---|
| **T1** | `fn_calcular_multa` | Empréstimo atrasado (T003, previsto 19/11, ref. 30/11/2026) | Multa de R$ 11,00 (11 dias) | `T1 multa em 30/11/2026 = 11` | Passou |
| **T2** | `fn_calcular_multa` | Empréstimo inexistente (`99999`) | Erro `-20010` | `T2 erro esperado: ORA-20010: Empréstimo não encontrado: 99999` | Passou |
| **T3** | `fn_total_emprestimos_abertos` | Contagem de abertos do leitor Pedro Santos | Retornar `2` | `T3 abertos do Pedro = 2` | Passou |
| **T4** | `fn_total_emprestimos_abertos` | Leitor inexistente (`99999`) | Erro `-20011` | `T4 erro esperado: ORA-20011: Leitor não encontrado: 99999` | Passou |
| **T5** | `sp_relatorio_atrasos` | Relatório na data de referência `30/11/2026` | 2 empréstimos listados e total R$ 17,00 | `Empr. 6 \| Pedro Santos \| O Alienista \| previsto 19/11/2026 \| multa R$ 11.00`<br>`Empr. 4 \| Ana Costa \| Introdução a Banco de Dados \| previsto 24/11/2026 \| multa R$ 6.00`<br>`T5 total de multas devidas = 17` | Passou |
| **T6** | `sp_relatorio_atrasos` | Data de referência nula (`NULL`) | Erro `-20030` | `T6 erro esperado: ORA-20030: Informe a data de referência.` | Passou |
| **T7** | `sp_cadastrar_leitor` | Cadastro válido + tentativa de e-mail duplicado | Gerar ID `6` e bloquear duplicata (`-20040`) | `T7 leitor cadastrado, id = 6`<br>`T7 erro esperado: ORA-20040: E-mail já cadastrado: carla.mendes@exemplo.com` | Passou |
| **T8** | `sp_registrar_emprestimo` | Empréstimo válido (João pega exemplar T005) | Criar empréstimo (ID `8`) e mudar status para `EMPRESTADO` | `T8 empréstimo criado, id = 8` | Passou |
| **T9** | `sp_registrar_emprestimo` | Exemplar indisponível (Maria tenta T003) | Erro `-20003` | `T9 erro esperado: ORA-20003: Exemplar indisponível (status: EMPRESTADO).` | Passou |
| **T10** | `sp_registrar_emprestimo` | Leitor suspenso (Lucas tenta T010) | Erro `-20002` | `T10 erro esperado: ORA-20002: Leitor suspenso: não pode pegar livros.` | Passou |
| **T11** | `sp_registrar_emprestimo` | Limite de 3 empréstimos (Pedro pega T008 e tenta T010) | 3º empréstimo criado (ID `9`) e 4º bloqueado (`-20004`) | `T11 3º empréstimo do Pedro criado, id = 9`<br>`T11 erro esperado: ORA-20004: Limite de 3 empréstimos em aberto atingido.` | Passou |
| **T12** | `sp_registrar_devolucao` | Devolução com atraso (Ana devolve T007, previsto 24/11/2026) | Registrar devolução e cobrar multa conforme `SYSDATE` (13 dias em 07/12/2026) | `T12 devolução registrada, multa = R$ 13` | Passou |
| **T13** | `sp_registrar_devolucao` | Devolver novamente o mesmo empréstimo (T007) | Erro `-20005` | `T13 erro esperado: ORA-20005: Este empréstimo já foi devolvido.` | Passou |
| **T14** | `sp_registrar_devolucao` | Devolução de empréstimo inexistente (`99999`) | Erro `-20006` | `T14 erro esperado: ORA-20006: Empréstimo não encontrado: 99999` | Passou |

---

## Conferência Final do Acervo (`vw_acervo_disponivel`)

Resultado esperado ao final do script `06_testes.sql` (após T8 emprestar T005, T11 emprestar T008 e T12 devolver T007):

| ID_LIVRO | TITULO | CATEGORIA | TOTAL_EXEMPLARES | EXEMPLARES_DISPONIVEIS |
|---|---|---|---|---|
| 1 | Dom Casmurro | Romance | 2 | 2 |
| 7 | Estruturas de Dados Básicas | Técnico | 1 | 1 |
| 4 | Eu, Robô | Ficção Científica | 1 | 0 |
| 3 | Fundação | Ficção Científica | 2 | 1 |
| 5 | Introdução a Banco de Dados | Técnico | 2 | 1 |
| 2 | O Alienista | Romance | 1 | 0 |
| 6 | O Pequeno Príncipe | Infantil | 2 | 1 |

---

## Observações pós-teste
- Os testes alteram dados e realizam `COMMIT`. Antes da demonstração ao vivo, reexecutar `01_ddl.sql` e `02_dados.sql` para restaurar a massa inicial limpa.
- A validação de concorrência em `sp_registrar_emprestimo` foi reforçada com `FOR UPDATE` na tabela `leitor`, além da trava já existente em `exemplar`.