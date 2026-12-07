-- Insercao dos dados de teste
-- Os IDs sao consultados pelos campos unicos de cada tabela

-- Cadastro das categorias
INSERT INTO categoria (nome) VALUES ('Romance');
INSERT INTO categoria (nome) VALUES ('Ficção Científica');
INSERT INTO categoria (nome) VALUES ('Técnico');
INSERT INTO categoria (nome) VALUES ('Infantil');

-- Cadastro dos autores
INSERT INTO autor (nome) VALUES ('Machado de Assis');
INSERT INTO autor (nome) VALUES ('Isaac Asimov');
INSERT INTO autor (nome) VALUES ('Antoine de Saint-Exupéry');
INSERT INTO autor (nome) VALUES ('Ana Souza');
INSERT INTO autor (nome) VALUES ('Carlos Lima');

-- Cadastro dos livros
INSERT INTO livro (titulo, isbn, ano_publicacao, id_categoria) VALUES
  ('Dom Casmurro', '9788500000011', 1899, (SELECT id_categoria FROM categoria WHERE nome = 'Romance'));
INSERT INTO livro (titulo, isbn, ano_publicacao, id_categoria) VALUES
  ('O Alienista', '9788500000028', 1882, (SELECT id_categoria FROM categoria WHERE nome = 'Romance'));
INSERT INTO livro (titulo, isbn, ano_publicacao, id_categoria) VALUES
  ('Fundação', '9788500000035', 1951, (SELECT id_categoria FROM categoria WHERE nome = 'Ficção Científica'));
INSERT INTO livro (titulo, isbn, ano_publicacao, id_categoria) VALUES
  ('Eu, Robô', '9788500000042', 1950, (SELECT id_categoria FROM categoria WHERE nome = 'Ficção Científica'));
INSERT INTO livro (titulo, isbn, ano_publicacao, id_categoria) VALUES
  ('Introdução a Banco de Dados', '9788500000059', 2019, (SELECT id_categoria FROM categoria WHERE nome = 'Técnico'));
INSERT INTO livro (titulo, isbn, ano_publicacao, id_categoria) VALUES
  ('O Pequeno Príncipe', '9788500000066', 1943, (SELECT id_categoria FROM categoria WHERE nome = 'Infantil'));
INSERT INTO livro (titulo, isbn, ano_publicacao, id_categoria) VALUES
  ('Estruturas de Dados Básicas', '9788500000073', 2021, (SELECT id_categoria FROM categoria WHERE nome = 'Técnico'));

-- Associacao dos livros aos seus autores
INSERT INTO livro_autor (id_livro, id_autor) VALUES
  ((SELECT id_livro FROM livro WHERE isbn = '9788500000011'), (SELECT id_autor FROM autor WHERE nome = 'Machado de Assis'));
INSERT INTO livro_autor (id_livro, id_autor) VALUES
  ((SELECT id_livro FROM livro WHERE isbn = '9788500000028'), (SELECT id_autor FROM autor WHERE nome = 'Machado de Assis'));
INSERT INTO livro_autor (id_livro, id_autor) VALUES
  ((SELECT id_livro FROM livro WHERE isbn = '9788500000035'), (SELECT id_autor FROM autor WHERE nome = 'Isaac Asimov'));
INSERT INTO livro_autor (id_livro, id_autor) VALUES
  ((SELECT id_livro FROM livro WHERE isbn = '9788500000042'), (SELECT id_autor FROM autor WHERE nome = 'Isaac Asimov'));
INSERT INTO livro_autor (id_livro, id_autor) VALUES
  ((SELECT id_livro FROM livro WHERE isbn = '9788500000059'), (SELECT id_autor FROM autor WHERE nome = 'Ana Souza'));
INSERT INTO livro_autor (id_livro, id_autor) VALUES
  ((SELECT id_livro FROM livro WHERE isbn = '9788500000059'), (SELECT id_autor FROM autor WHERE nome = 'Carlos Lima'));
INSERT INTO livro_autor (id_livro, id_autor) VALUES
  ((SELECT id_livro FROM livro WHERE isbn = '9788500000066'), (SELECT id_autor FROM autor WHERE nome = 'Antoine de Saint-Exupéry'));
INSERT INTO livro_autor (id_livro, id_autor) VALUES
  ((SELECT id_livro FROM livro WHERE isbn = '9788500000073'), (SELECT id_autor FROM autor WHERE nome = 'Carlos Lima'));

-- Cadastro dos exemplares disponiveis e emprestados
INSERT INTO exemplar (id_livro, codigo_tombo, status) VALUES ((SELECT id_livro FROM livro WHERE isbn = '9788500000011'), 'T001', 'DISPONIVEL');
INSERT INTO exemplar (id_livro, codigo_tombo, status) VALUES ((SELECT id_livro FROM livro WHERE isbn = '9788500000011'), 'T002', 'DISPONIVEL');
INSERT INTO exemplar (id_livro, codigo_tombo, status) VALUES ((SELECT id_livro FROM livro WHERE isbn = '9788500000028'), 'T003', 'EMPRESTADO');
INSERT INTO exemplar (id_livro, codigo_tombo, status) VALUES ((SELECT id_livro FROM livro WHERE isbn = '9788500000035'), 'T004', 'DISPONIVEL');
INSERT INTO exemplar (id_livro, codigo_tombo, status) VALUES ((SELECT id_livro FROM livro WHERE isbn = '9788500000035'), 'T005', 'DISPONIVEL');
INSERT INTO exemplar (id_livro, codigo_tombo, status) VALUES ((SELECT id_livro FROM livro WHERE isbn = '9788500000042'), 'T006', 'EMPRESTADO');
INSERT INTO exemplar (id_livro, codigo_tombo, status) VALUES ((SELECT id_livro FROM livro WHERE isbn = '9788500000059'), 'T007', 'EMPRESTADO');
INSERT INTO exemplar (id_livro, codigo_tombo, status) VALUES ((SELECT id_livro FROM livro WHERE isbn = '9788500000059'), 'T008', 'DISPONIVEL');
INSERT INTO exemplar (id_livro, codigo_tombo, status) VALUES ((SELECT id_livro FROM livro WHERE isbn = '9788500000066'), 'T009', 'EMPRESTADO');
INSERT INTO exemplar (id_livro, codigo_tombo, status) VALUES ((SELECT id_livro FROM livro WHERE isbn = '9788500000066'), 'T010', 'DISPONIVEL');
INSERT INTO exemplar (id_livro, codigo_tombo, status) VALUES ((SELECT id_livro FROM livro WHERE isbn = '9788500000073'), 'T011', 'DISPONIVEL');

-- Cadastro dos leitores
INSERT INTO leitor (nome, email, telefone, dt_cadastro, situacao) VALUES ('Maria Silva',    'maria.silva@exemplo.com',    '16990000001', DATE '2026-08-10', 'ATIVO');
INSERT INTO leitor (nome, email, telefone, dt_cadastro, situacao) VALUES ('João Pereira',   'joao.pereira@exemplo.com',   '16990000002', DATE '2026-08-12', 'ATIVO');
INSERT INTO leitor (nome, email, telefone, dt_cadastro, situacao) VALUES ('Ana Costa',      'ana.costa@exemplo.com',      '16990000003', DATE '2026-09-01', 'ATIVO');
INSERT INTO leitor (nome, email, telefone, dt_cadastro, situacao) VALUES ('Pedro Santos',   'pedro.santos@exemplo.com',   '16990000004', DATE '2026-09-15', 'ATIVO');
INSERT INTO leitor (nome, email, telefone, dt_cadastro, situacao) VALUES ('Lucas Oliveira', 'lucas.oliveira@exemplo.com', '16990000005', DATE '2026-08-20', 'SUSPENSO');

-- Emprestimos finalizados com e sem multa
-- Multa de R$ 1,00 por dia de atraso
INSERT INTO emprestimo (id_exemplar, id_leitor, dt_emprestimo, dt_prevista_devolucao, dt_devolucao, multa_valor) VALUES
  ((SELECT id_exemplar FROM exemplar WHERE codigo_tombo = 'T001'), (SELECT id_leitor FROM leitor WHERE email = 'maria.silva@exemplo.com'),
   DATE '2026-10-01', DATE '2026-10-15', DATE '2026-10-14', 0);
INSERT INTO emprestimo (id_exemplar, id_leitor, dt_emprestimo, dt_prevista_devolucao, dt_devolucao, multa_valor) VALUES
  ((SELECT id_exemplar FROM exemplar WHERE codigo_tombo = 'T004'), (SELECT id_leitor FROM leitor WHERE email = 'joao.pereira@exemplo.com'),
   DATE '2026-10-05', DATE '2026-10-19', DATE '2026-10-24', 5);
INSERT INTO emprestimo (id_exemplar, id_leitor, dt_emprestimo, dt_prevista_devolucao, dt_devolucao, multa_valor) VALUES
  ((SELECT id_exemplar FROM exemplar WHERE codigo_tombo = 'T002'), (SELECT id_leitor FROM leitor WHERE email = 'lucas.oliveira@exemplo.com'),
   DATE '2026-09-01', DATE '2026-09-15', DATE '2026-09-30', 15);

-- Emprestimos que ainda nao foram devolvidos
INSERT INTO emprestimo (id_exemplar, id_leitor, dt_emprestimo, dt_prevista_devolucao) VALUES
  ((SELECT id_exemplar FROM exemplar WHERE codigo_tombo = 'T007'), (SELECT id_leitor FROM leitor WHERE email = 'ana.costa@exemplo.com'),
   DATE '2026-11-10', DATE '2026-11-24');
INSERT INTO emprestimo (id_exemplar, id_leitor, dt_emprestimo, dt_prevista_devolucao) VALUES
  ((SELECT id_exemplar FROM exemplar WHERE codigo_tombo = 'T009'), (SELECT id_leitor FROM leitor WHERE email = 'maria.silva@exemplo.com'),
   DATE '2026-11-20', DATE '2026-12-04');
INSERT INTO emprestimo (id_exemplar, id_leitor, dt_emprestimo, dt_prevista_devolucao) VALUES
  ((SELECT id_exemplar FROM exemplar WHERE codigo_tombo = 'T003'), (SELECT id_leitor FROM leitor WHERE email = 'pedro.santos@exemplo.com'),
   DATE '2026-11-05', DATE '2026-11-19');
INSERT INTO emprestimo (id_exemplar, id_leitor, dt_emprestimo, dt_prevista_devolucao) VALUES
  ((SELECT id_exemplar FROM exemplar WHERE codigo_tombo = 'T006'), (SELECT id_leitor FROM leitor WHERE email = 'pedro.santos@exemplo.com'),
   DATE '2026-11-25', DATE '2026-12-09');

-- Confirma as insercoes
COMMIT;