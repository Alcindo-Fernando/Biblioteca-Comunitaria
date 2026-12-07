# Modelagem – Biblioteca Comunitária

## DER Conceitual

![Modelo conceitual](diagramas/der_conceitual.png)

## DER Lógico

![Modelo lógico](diagramas/der_logico.png)

## Cardinalidades

- Categoria 1:N Livro.
- Livro N:N Autor (resolvida pela tabela LIVRO_AUTOR).
- Livro 1:N Exemplar.
- Exemplar 1:N Empréstimo.
- Leitor 1:N Empréstimo.

## Normalização até a 3FN

**1FN:** Todos os atributos possuem valores atômicos. Os autores de um livro são armazenados separadamente por meio da tabela LIVRO_AUTOR.

**2FN:** A tabela LIVRO_AUTOR possui uma chave primária composta e não possui atributos que dependam parcialmente dessa chave.

**3FN:** Não existem dependências transitivas identificadas. Os dados dos livros, categorias, autores e leitores são armazenados em suas respectivas tabelas, evitando a repetição de informações.

## Decisões de modelagem

- O campo multa_valor armazena o valor histórico da multa cobrada na devolução.
- O status do exemplar é atualizado pelas procedures de empréstimo e devolução.
- A tabela LIVRO_AUTOR permite relacionar vários autores a vários livros.