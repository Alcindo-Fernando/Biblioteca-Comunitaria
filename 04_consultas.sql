-- Consultas da biblioteca

-- 1. Livros mais emprestados
SELECT li.titulo, COUNT(e.id_emprestimo) AS total_emprestimos
  FROM livro li
  JOIN exemplar   x ON x.id_livro    = li.id_livro
  JOIN emprestimo e ON e.id_exemplar = x.id_exemplar
 GROUP BY li.titulo
 ORDER BY total_emprestimos DESC, li.titulo;

-- 2. Emprestimos em atraso
SELECT l.nome AS leitor, li.titulo, e.dt_prevista_devolucao,
       TRUNC(SYSDATE) - e.dt_prevista_devolucao AS dias_atraso
  FROM emprestimo e
  JOIN leitor   l  ON l.id_leitor   = e.id_leitor
  JOIN exemplar x  ON x.id_exemplar = e.id_exemplar
  JOIN livro    li ON li.id_livro   = x.id_livro
 WHERE e.dt_devolucao IS NULL
   AND e.dt_prevista_devolucao < TRUNC(SYSDATE)
 ORDER BY dias_atraso DESC;

-- 3. Leitores com quantidade de emprestimos acima da media
SELECT l.nome, COUNT(*) AS total_emprestimos
  FROM leitor l
  JOIN emprestimo e ON e.id_leitor = l.id_leitor
 GROUP BY l.id_leitor, l.nome
HAVING COUNT(*) > (SELECT AVG(qtd)
                     FROM (SELECT COUNT(*) AS qtd
                             FROM emprestimo
                            GROUP BY id_leitor))
 ORDER BY total_emprestimos DESC;

-- 4. Valor total das multas por leitor
SELECT l.nome, SUM(e.multa_valor) AS total_multas
  FROM leitor l
  JOIN emprestimo e ON e.id_leitor = l.id_leitor
 GROUP BY l.id_leitor, l.nome
HAVING SUM(e.multa_valor) > 0
 ORDER BY total_multas DESC;

-- 5. Livros que nunca foram emprestados
SELECT li.titulo, c.nome AS categoria
  FROM livro li
  JOIN categoria c ON c.id_categoria = li.id_categoria
 WHERE NOT EXISTS (SELECT 1
                     FROM exemplar x
                     JOIN emprestimo e ON e.id_exemplar = x.id_exemplar
                    WHERE x.id_livro = li.id_livro);

-- Consulta do acervo
SELECT * FROM vw_acervo_disponivel ORDER BY titulo;

-- Consulta dos emprestimos em aberto
SELECT * FROM vw_emprestimos_abertos ORDER BY dias_atraso DESC;