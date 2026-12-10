### `docs/der.md` (Card `OM-3`)
```markdown
# DER — Diagrama Entidade-Relacionamento (Lógico)

## Mapeamento de Chaves (PK, FK e UK)

- **`cantor`**: `id_cantor` (PK)
- **`cd`**: `id_cd` (PK)
- **`musica`**: `(id_cd, numero_musica)` (PK Composta), `id_cd` (FK → `cd.id_cd`), `id_cantor` (FK → `cantor.id_cantor`)
- **`cliente`**: `id_cliente` (PK), `email` (UK)
- **`exemplar`**: `id_exemplar` (PK), `id_cd` (FK → `cd.id_cd`)
- **`troca`**: `id_troca` (PK), `id_cliente` (FK → `cliente.id_cliente`), `id_exemplar_entregue` (FK → `exemplar.id_exemplar`, UK), `id_exemplar_adquirido` (FK → `exemplar.id_exemplar`, UK)

## Diagrama Lógico (Mermaid)

```mermaid
erDiagram
    CD ||--|{ MUSICA : contem
    CANTOR ||--o{ MUSICA : interpreta
    CD ||--o{ EXEMPLAR : possui
    CLIENTE ||--o{ TROCA : realiza
    EXEMPLAR ||--o| TROCA : entregue_em
    EXEMPLAR ||--o| TROCA : adquirido_em

    CANTOR {
        INT id_cantor PK
        VARCHAR nome
        TEXT biografia
        VARCHAR genero_principal
    }

    CD {
        INT id_cd PK
        VARCHAR nome
        VARCHAR gravadora
        DATE data_lancamento
    }

    MUSICA {
        INT id_cd PK,FK
        INT numero_musica PK
        VARCHAR titulo
        INT tempo_segundos
        VARCHAR genero
        INT id_cantor FK
    }

    CLIENTE {
        INT id_cliente PK
        VARCHAR nome
        VARCHAR email UK
    }

    EXEMPLAR {
        INT id_exemplar PK
        INT id_cd FK
        VARCHAR conservacao
        VARCHAR status
        DECIMAL preco_base
        DATE data_entrada
    }

    TROCA {
        INT id_troca PK
        INT id_cliente FK
        INT id_exemplar_entregue FK,UK
        INT id_exemplar_adquirido FK,UK
        DECIMAL desconto_percentual
        DATE data_troca
    }