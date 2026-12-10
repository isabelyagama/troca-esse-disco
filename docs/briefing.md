# Briefing & Requisitos — Ô, Meu! Troca Esse Disco

## Contexto do Negócio
A loja **Ô, Meu! Troca Esse Disco** recebe CDs usados, controla exemplares físicos individuais de cada álbum e permite que clientes entreguem um exemplar de CD para adquirir outro com desconto progressivo baseado no estado de conservação do item entregue. O catálogo contempla **exclusivamente CDs** (vinis, livros, fitas ou outros itens estão fora do escopo).

## Requisitos Funcionais (RF)
- **RF01:** Cadastrar e consultar artistas (`cantor`) com código, nome, biografia e gênero principal.
- **RF02:** Cadastrar e consultar álbuns (`cd`) com título, gravadora e data de lançamento.
- **RF03:** Registrar faixas numeradas por CD (`musica`), com título, duração em segundos, gênero e intérprete principal.
- **RF04:** Cadastrar clientes (`cliente`) com nome e e-mail único.
- **RF05:** Controlar unidades físicas (`exemplar`) dos CDs, com conservação, status, preço-base e data de entrada.
- **RF06:** Registrar trocas (`troca`) associando cliente, exemplar entregue e exemplar adquirido.
- **RF07:** Calcular o percentual de desconto aplicável e o valor final de cada troca.
- **RF08:** Consultar catálogo, estoque, intérpretes, trocas e valores utilizando SQL (DQL).
- **RF09:** Permitir carga inicial dos dados didáticos fornecidos por scripts SQL.

## Requisitos Não Funcionais (RNF)
- **RNF01:** Compatibilidade com **MySQL 8.0.16+** (phpMyAdmin/XAMPP, MySQL Workbench ou CLI).
- **RNF02:** Integridade referencial garantida por chaves primárias (`PK`), chaves estrangeiras (`FK`), `NOT NULL`, `UNIQUE` e `CHECK`.
- **RNF03:** Dados financeiros armazenados em `DECIMAL(10, 2)`, datas em `DATE` e charset `utf8mb4`.
- **RNF04:** Separação clara entre scripts DDL, DML e DQL, reproduzíveis em banco vazio.
- **RNF05:** Versionamento no GitHub com commits semânticos e incrementais.
- **RNF06:** Utilização exclusiva de dados fictícios de teste.