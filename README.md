<div align="center">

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
