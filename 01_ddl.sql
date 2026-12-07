-- Criacao das tabelas da biblioteca

-- Exclui as tabelas existentes para recriar o banco
BEGIN
  FOR t IN (SELECT table_name FROM user_tables
             WHERE table_name IN ('EMPRESTIMO','EXEMPLAR','LIVRO_AUTOR',
                                  'LIVRO','AUTOR','CATEGORIA','LEITOR')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
END;
/

-- Categoria do livro (Romance, Técnico...)
CREATE TABLE categoria (
  id_categoria  NUMBER GENERATED ALWAYS AS IDENTITY,
  nome          VARCHAR2(60) NOT NULL,
  CONSTRAINT pk_categoria      PRIMARY KEY (id_categoria),
  CONSTRAINT uk_categoria_nome UNIQUE (nome)
);

-- Autor
CREATE TABLE autor (
  id_autor  NUMBER GENERATED ALWAYS AS IDENTITY,
  nome      VARCHAR2(100) NOT NULL,
  CONSTRAINT pk_autor      PRIMARY KEY (id_autor),
  CONSTRAINT uk_autor_nome UNIQUE (nome)
);

-- Livro (obra): um livro tem vários exemplares físicos
CREATE TABLE livro (
  id_livro         NUMBER GENERATED ALWAYS AS IDENTITY,
  titulo           VARCHAR2(150) NOT NULL,
  isbn             VARCHAR2(13)  NOT NULL,
  ano_publicacao   NUMBER(4),
  id_categoria     NUMBER NOT NULL,
  CONSTRAINT pk_livro      PRIMARY KEY (id_livro),
  CONSTRAINT uk_livro_isbn UNIQUE (isbn),
  CONSTRAINT fk_livro_categoria FOREIGN KEY (id_categoria)
    REFERENCES categoria (id_categoria),
  CONSTRAINT ck_livro_ano CHECK (ano_publicacao BETWEEN 1000 AND 2100)
);

-- Relação N:N entre livro e autor
CREATE TABLE livro_autor (
  id_livro  NUMBER NOT NULL,
  id_autor  NUMBER NOT NULL,
  CONSTRAINT pk_livro_autor PRIMARY KEY (id_livro, id_autor),
  CONSTRAINT fk_la_livro FOREIGN KEY (id_livro) REFERENCES livro (id_livro),
  CONSTRAINT fk_la_autor FOREIGN KEY (id_autor) REFERENCES autor (id_autor)
);

-- Exemplar físico (o que realmente é emprestado)
CREATE TABLE exemplar (
  id_exemplar   NUMBER GENERATED ALWAYS AS IDENTITY,
  id_livro      NUMBER NOT NULL,
  codigo_tombo  VARCHAR2(10) NOT NULL,
  status        VARCHAR2(12) DEFAULT 'DISPONIVEL' NOT NULL,
  CONSTRAINT pk_exemplar        PRIMARY KEY (id_exemplar),
  CONSTRAINT uk_exemplar_tombo  UNIQUE (codigo_tombo),
  CONSTRAINT fk_exemplar_livro  FOREIGN KEY (id_livro) REFERENCES livro (id_livro),
  CONSTRAINT ck_exemplar_status CHECK (status IN ('DISPONIVEL','EMPRESTADO','BAIXADO'))
);

-- Leitor cadastrado na biblioteca
CREATE TABLE leitor (
  id_leitor    NUMBER GENERATED ALWAYS AS IDENTITY,
  nome         VARCHAR2(100) NOT NULL,
  email        VARCHAR2(120) NOT NULL,
  telefone     VARCHAR2(20),
  dt_cadastro  DATE DEFAULT SYSDATE NOT NULL,
  situacao     VARCHAR2(10) DEFAULT 'ATIVO' NOT NULL,
  CONSTRAINT pk_leitor       PRIMARY KEY (id_leitor),
  CONSTRAINT uk_leitor_email UNIQUE (email),
  CONSTRAINT ck_leitor_situacao CHECK (situacao IN ('ATIVO','SUSPENSO'))
);

-- Controle dos emprestimos, devolucoes e multas
-- O valor da multa fica armazenado no historico do emprestimo
CREATE TABLE emprestimo (
  id_emprestimo          NUMBER GENERATED ALWAYS AS IDENTITY,
  id_exemplar            NUMBER NOT NULL,
  id_leitor              NUMBER NOT NULL,
  dt_emprestimo          DATE DEFAULT SYSDATE NOT NULL,
  dt_prevista_devolucao  DATE NOT NULL,
  dt_devolucao           DATE,
  multa_valor            NUMBER(8,2) DEFAULT 0 NOT NULL,
  CONSTRAINT pk_emprestimo PRIMARY KEY (id_emprestimo),
  CONSTRAINT fk_emp_exemplar FOREIGN KEY (id_exemplar) REFERENCES exemplar (id_exemplar),
  CONSTRAINT fk_emp_leitor   FOREIGN KEY (id_leitor)   REFERENCES leitor (id_leitor),
  CONSTRAINT ck_emp_prevista CHECK (dt_prevista_devolucao >= dt_emprestimo),
  CONSTRAINT ck_emp_devolucao CHECK (dt_devolucao IS NULL OR dt_devolucao >= dt_emprestimo),
  CONSTRAINT ck_emp_multa    CHECK (multa_valor >= 0)
);
