-- Criacao das views da biblioteca

-- Consulta da quantidade de exemplares por livro e sua disponibilidade
CREATE OR REPLACE VIEW vw_acervo_disponivel AS
SELECT li.id_livro,
       li.titulo,
       c.nome                                              AS categoria,
       COUNT(x.id_exemplar)                                AS total_exemplares,
       SUM(CASE WHEN x.status = 'DISPONIVEL' THEN 1 ELSE 0 END) AS exemplares_disponiveis
  FROM livro li
  JOIN categoria c ON c.id_categoria = li.id_categoria
  JOIN exemplar  x ON x.id_livro     = li.id_livro
 GROUP BY li.id_livro, li.titulo, c.nome;

-- Consulta dos emprestimos em aberto e dias de atraso
CREATE OR REPLACE VIEW vw_emprestimos_abertos AS
SELECT e.id_emprestimo,
       l.nome                 AS leitor,
       li.titulo,
       x.codigo_tombo,
       e.dt_emprestimo,
       e.dt_prevista_devolucao,
       GREATEST(TRUNC(SYSDATE) - e.dt_prevista_devolucao, 0) AS dias_atraso
  FROM emprestimo e
  JOIN leitor   l  ON l.id_leitor    = e.id_leitor
  JOIN exemplar x  ON x.id_exemplar  = e.id_exemplar
  JOIN livro    li ON li.id_livro    = x.id_livro
 WHERE e.dt_devolucao IS NULL;