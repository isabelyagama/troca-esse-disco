

# 💿 Ô, Meu! Troca Esse Disco
### Sistema Relacional de Catálogo, Estoque Físico e Troca de CDs Usados

![MySQL](https://img.shields.io/badge/MySQL-8.0.16%2B-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Charset](https://img.shields.io/badge/Charset-utf8mb4-blue?style=for-the-badge)
![SQL](https://img.shields.io/badge/SQL-DDL%20%7C%20DML%20%7C%20DQL-orange?style=for-the-badge)
![Board](https://img.shields.io/badge/Cards-OM--1%20a%20OM--10-8A2BE2?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Conclu%C3%ADdo-brightgreen?style=for-the-badge)

*Modelagem conceitual (MER), modelagem lógica (DER), dicionário de dados, integridade referencial, carga DML e 20 consultas analíticas em SQL.*

[Visão Geral](#-visão-geral-do-negócio) •
[Modelo de Dados](#-arquitetura-do-banco-de-dados) •
[Estrutura](#-estrutura-do-repositório) •
[Como Executar](#-como-executar) •
[Consultas](#-consultas-e-auditoria-dql) •
[Board](#-board-de-desenvolvimento)

</div>

---

## 📌 Visão Geral do Negócio

A loja **Ô, Meu! Troca Esse Disco** opera exclusivamente com **CDs físicos** (álbuns novos e usados). O sistema diferencia a **obra musical (`cd`)** de cada **unidade física em prateleira (`exemplar`)**, permitindo rastrear o histórico individual de cada disco nas operações de troca (`troca`).

### Regras de Desconto (`RN07` e `RN08`)
Ao entregar um exemplar usado, o cliente recebe um desconto **não cumulativo** aplicado exclusivamente sobre o `preco_base` do exemplar adquirido:

| Estado de Conservação (`exemplar.conservacao`) | Desconto Aplicado | Fórmula do Valor Final |
| :--- | :---: | :--- |
| `REGULAR` | **5%** | `ROUND(preco_base * 0.95, 2)` |
| `BOM` | **10%** | `ROUND(preco_base * 0.90, 2)` |
| `OTIMO` | **15%** | `ROUND(preco_base * 0.85, 2)` |
| `NOVO` | **20%** | `ROUND(preco_base * 0.80, 2)` |

> **Importante:** O CD entregue passa a integrar o estoque da loja (`status = 'DISPONIVEL'`) e o CD retirado pelo cliente é baixado (`status = 'TROCADO'`). Não há geração de troco ou crédito financeiro adicional (`RN08` e `RN09`).

---

## 🧩 Arquitetura do Banco de Dados

```mermaid
erDiagram
    CD ||--|{ MUSICA : "1:N contem"
    CANTOR ||--o{ MUSICA : "1:N interpreta"
    CD ||--o{ EXEMPLAR : "1:N possui"
    CLIENTE ||--o{ TROCA : "1:N realiza"
    EXEMPLAR ||--o| TROCA : "entregue_em"
    EXEMPLAR ||--o| TROCA : "adquirido_em"

### Movimentação do estoque

Durante uma operação de troca:

1. O exemplar entregue pelo cliente passa a integrar o estoque da loja, recebendo o status `DISPONIVEL`.
2. O exemplar retirado pelo cliente recebe o status `TROCADO`.
3. O desconto é calculado conforme o estado de conservação do exemplar adquirido.
4. Não há geração de troco ou crédito financeiro adicional.

Essas regras garantem a consistência das movimentações e evitam divergências no controle do estoque.

---



### Estrutura das tabelas

| Tabela     | Chave primária (PK)      | Chaves estrangeiras (FK)                                      | Principais restrições                                              |
| ---------- | ------------------------ | ------------------------------------------------------------- | ------------------------------------------------------------------ |
| `cantor`   | `id_cantor`              | —                                                             | Nome e gênero principal obrigatórios.                              |
| `cd`       | `id_cd`                  | —                                                             | Data de lançamento com tipo `DATE`.                                |
| `musica`   | `id_cd`, `numero_musica` | `id_cd`, `id_cantor`                                          | PK composta; número da música e duração maiores que zero.          |
| `cliente`  | `id_cliente`             | —                                                             | E-mail com restrição `UNIQUE`.                                     |
| `exemplar` | `id_exemplar`            | `id_cd`                                                       | Restrições `CHECK` para conservação, status e preço positivo.      |
| `troca`    | `id_troca`               | `id_cliente`, `id_exemplar_entregue`, `id_exemplar_adquirido` | Exemplares distintos, restrições `UNIQUE` e validação de desconto. |

### Integridade e restrições

A estrutura utiliza diferentes mecanismos para manter a consistência dos dados:

- `PRIMARY KEY`: identificação única dos registros.
- `FOREIGN KEY`: relacionamento entre as tabelas.
- `UNIQUE`: prevenção de duplicidades.
- `CHECK`: validação de condições e regras de domínio.
- `NOT NULL`: obrigatoriedade de preenchimento.
- `DEFAULT`: definição de valores padrão quando aplicável.

---

## Estrutura do Repositório

O projeto está organizado em três áreas principais: scripts DDL, DML e DQL, além da documentação técnica e das evidências de execução.

```
troca-esse-disco/
│
├── README.md
│
├── database/
│   ├── ddl/
│   │   └── 01_criar-estrutura.sql
│   │
│   ├── dml/
│   │   ├── 00_carga_teste_e_operacoes.sql
│   │   ├── 01_inserir_cantores.sql
│   │   ├── 02_inserir_cds.sql
│   │   ├── 03_inserir_musicas.sql
│   │   ├── 04_inserir_clientes.sql
│   │   ├── 05_inserir_exemplares.sql
│   │   └── 06_inserir_trocas.sql
│   │
│   └── dql/
│       └── consultas.sql
│
└── docs/
    ├── evidencias/
    ├── briefing.md
    ├── der.md
    ├── dicionario-de-dados.md
    ├── mer.md
    └── regras-de-negocio.md
```

### Descrição dos arquivos SQL

| Arquivo                          | Finalidade                                                |
| -------------------------------- | --------------------------------------------------------- |
| `01_criar-estrutura.sql`         | Criação do banco de dados e das seis tabelas.             |
| `00_carga_teste_e_operacoes.sql` | Script de teste com operações de INSERT, UPDATE e DELETE. |
| `01_inserir_cantores.sql`        | Inserção de 64 artistas.                                  |
| `02_inserir_cds.sql`             | Inserção de 520 CDs.                                      |
| `03_inserir_musicas.sql`         | Inserção de 3.640 músicas.                                |
| `04_inserir_clientes.sql`        | Inserção de 48 clientes.                                  |
| `05_inserir_exemplares.sql`      | Inserção de 680 exemplares físicos.                       |
| `06_inserir_trocas.sql`          | Registro de 40 trocas concluídas.                         |
| `consultas.sql`                  | Consultas analíticas e verificações de integridade.       |

---

## Como Executar

### Pré-requisitos

- **MySQL Server 8.0.16 ou superior:** necessário para aplicação das restrições `CHECK`.
- **MySQL Workbench:** interface gráfica para execução dos scripts.
- **Alternativa:** phpMyAdmin (XAMPP) ou MySQL CLI.

### 1. Clonar o repositório

Abra o terminal e execute:

```
git clone https://github.com/isabelyagama/troca-esse-disco.git
```

Acesse a pasta:

```
cd troca-esse-disco
```

### 2. Criar o banco de dados (DDL)

Execute primeiro o arquivo:

```
database/ddl/01_criar-estrutura.sql
```

Esse script cria o schema `troca_esse_disco`, configurado com o conjunto de caracteres `utf8mb4`, além das seis tabelas e suas respectivas restrições.

**Atenção:** o script recria o schema. A execução pode apagar os dados existentes nele.

### 3. Inserir os dados (DML)

Após a criação das tabelas, execute os scripts na seguinte ordem:

| Ordem | Arquivo                     | Registros |
| ----- | --------------------------- | --------- |
| 1º    | `01_inserir_cantores.sql`   | 64        |
| 2º    | `02_inserir_cds.sql`        | 520       |
| 3º    | `03_inserir_musicas.sql`    | 3.640     |
| 4º    | `04_inserir_clientes.sql`   | 48        |
| 5º    | `05_inserir_exemplares.sql` | 680       |
| 6º    | `06_inserir_trocas.sql`     | 40        |

A ordem deve ser respeitada para evitar problemas com as dependências entre as chaves estrangeiras.

### 4. Executar pelo terminal (MySQL CLI)

Também é possível executar os scripts diretamente pelo terminal:

```
mysql -u root -p < database/ddl/01_criar-estrutura.sql

mysql -u root -p troca_esse_disco < database/dml/01_inserir_cantores.sql

mysql -u root -p troca_esse_disco < database/dml/02_inserir_cds.sql

mysql -u root -p troca_esse_disco < database/dml/03_inserir_musicas.sql

mysql -u root -p troca_esse_disco < database/dml/04_inserir_clientes.sql

mysql -u root -p troca_esse_disco < database/dml/05_inserir_exemplares.sql

mysql -u root -p troca_esse_disco < database/dml/06_inserir_trocas.sql
```

### 5. Executar consultas e auditoria (DQL)

Por último, execute:

```
database/dql/consultas.sql
```

Esse arquivo contém as consultas de negócio e as verificações de integridade do banco.

---

## Consultas e Auditoria

O arquivo `database/dql/consultas.sql` reúne 20 consultas analíticas e três consultas de auditoria, organizadas em quatro blocos.

| Bloco | Consultas | Conteúdo                                                                            |
| ----- | --------- | ----------------------------------------------------------------------------------- |
| 1     | Q01–Q05   | Filtros, operadores `WHERE`, `IN`, `LIKE`, conversões de tempo e ordenação.         |
| 2     | Q06–Q13   | Junções `INNER JOIN` e `LEFT JOIN`, agrupamentos e funções de agregação.            |
| 3     | Q14–Q20   | Cálculo de descontos, histórico de movimentações, ranking de álbuns e ticket médio. |
| 4     | V01–V03   | Auditoria de registros, percentuais de desconto e consistência dos status.          |

### Principais conceitos aplicados

- `SELECT`, `WHERE`, `IN` e `LIKE`.
- `ORDER BY`.
- `INNER JOIN` e `LEFT JOIN`.
- `GROUP BY` e `HAVING`.
- `COUNT`, `SUM` e `AVG`.
- `UNION ALL`.
- Funções matemáticas e cálculos de valores.
- Consultas de verificação e integridade.

### Auditoria dos dados

As consultas de validação verificam as quantidades esperadas de registros:

| Tabela     | Quantidade esperada |
| ---------- | ------------------- |
| Cantores   | 64                  |
| CDs        | 520                 |
| Músicas    | 3.640               |
| Clientes   | 48                  |
| Exemplares | 680                 |
| Trocas     | 40                  |

Também são verificadas a coerência dos descontos definidos na RN07 e a consistência dos status dos exemplares conforme a RN09.

---

## Board de Desenvolvimento

O desenvolvimento foi acompanhado por meio de um quadro Kanban, dividido em dez etapas identificadas de OM-1 a OM-10.

| ID    | Etapa         | Atividade                                        | Artefato principal                     | Status    |
| ----- | ------------- | ------------------------------------------------ | -------------------------------------- | --------- |
| OM-1  | Requisitos    | Levantamento de requisitos e regras de negócio.  | `briefing.md` e `regras-de-negocio.md` | Concluído |
| OM-2  | Modelagem     | Elaboração do MER conceitual.                    | `mer.md`                               | Concluído |
| OM-3  | Modelagem     | Construção do DER lógico com PK composta.        | `der.md`                               | Concluído |
| OM-4  | Modelagem     | Elaboração do dicionário de dados.               | `dicionario-de-dados.md`               | Concluído |
| OM-5  | Implementação | Criação do banco e das seis tabelas.             | Scripts DDL                            | Concluído |
| OM-6  | Implementação | Importação do catálogo e operações DML.          | Scripts DML                            | Concluído |
| OM-7  | Consultas     | Consultas introdutórias.                         | Q01–Q05                                | Concluído |
| OM-8  | Consultas     | Consultas de agrupamento e junções.              | Q06–Q13                                | Concluído |
| OM-9  | Consultas     | Consultas financeiras e validações.              | Q14–Q20 e V01–V03                      | Concluído |
| OM-10 | Entrega       | Documentação, evidências e publicação no GitHub. | README e `docs/evidencias/`            | Concluído |

---

## Tecnologias e Ferramentas

| Tecnologia      | Aplicação                                   |
| --------------- | ------------------------------------------- |
| MySQL 8.0.16+   | Sistema gerenciador de banco de dados.      |
| SQL             | Criação, manipulação e consulta de dados.   |
| MySQL Workbench | Desenvolvimento e execução dos scripts SQL. |
| phpMyAdmin      | Administração do banco de dados.            |
| Mermaid.js      | Construção de diagramas.                    |
| Git             | Controle de versão.                         |
| GitHub          | Hospedagem e documentação do projeto.       |

---

**Projeto desenvolvido para fins acadêmicos, com foco em modelagem de dados, integridade referencial, gerenciamento de estoque físico e consultas SQL.**

