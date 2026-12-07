# Proposta do Projeto – Biblioteca Comunitária (Checkpoint 1)

**Disciplina:** Banco de Dados 2 (ARQDBA2) – TSI
**Equipe:** [Nome 1], [Nome 2], [Nome 3]

## Papéis
| Integrante | Papel principal |
|---|---|
| [Nome 1] | Modelagem |
| [Nome 2] | PL/SQL |
| [Nome 3] | Integração/aplicação, documentação e apresentação |

> Todos devem dominar o projeto inteiro (defesa oral individual).

## Problema
[Descrever o problema REAL observado: qual biblioteca comunitária/clube do
livro, como o controle é feito hoje (caderno, planilha?) e quais problemas
isso causa: livros que não voltam, não saber quem está com qual exemplar,
multas calculadas "de cabeça", empréstimos a leitores com pendência.]

## Usuários
- **Atendente/bibliotecário:** registra empréstimos e devoluções.
- **Coordenador:** acompanha atrasos, multas e livros mais procurados.

## Dores
1. Não saber quais exemplares estão disponíveis.
2. Empréstimo para leitor suspenso ou acima do limite.
3. Cálculo manual de multa por atraso.

## Escopo (viável em um semestre)
**Dentro:** cadastro de leitores, acervo (livros, autores, categorias,
exemplares), empréstimo, devolução, multa por atraso (R$ 1,00/dia),
consultas e relatório de atrasos.
**Fora:** reservas, pagamento de multas, notificações, controle de
múltiplas filiais.

## Entregas deste checkpoint
- DER conceitual e lógico: `docs/modelagem.md`
- Script DDL: `sql/01_ddl.sql`
- Repositório: [link]
