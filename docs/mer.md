# MER — Modelo Entidade-Relacionamento

## Entidades e Relacionamentos

1. **CD (1) —— contém —— (N) MUSICA:** Um álbum contém várias faixas; cada faixa pertence a um único álbum. `MUSICA` é entidade fraca identificada parcialmente por `numero_musica` no contexto de `CD`.
2. **CANTOR (1) —— interpreta —— (N) MUSICA:** Um artista interpreta zero ou muitas músicas; cada música tem um intérprete principal obrigatório.
3. **CD (1) —— possui —— (N) EXEMPLAR:** Um álbum possui zero ou muitas cópias físicas em estoque; cada exemplar físico corresponde a exatamente um álbum.
4. **CLIENTE (1) —— realiza —— (N) TROCA:** Um cliente realiza zero ou muitas trocas; cada troca é realizada por um único cliente.
5. **EXEMPLAR (0..1) —— entregue_em —— (0..1) TROCA:** Um exemplar pode ser entregue pelo cliente em no máximo uma troca.
6. **EXEMPLAR (0..1) —— adquirido_em —— (0..1) TROCA:** Um exemplar pode ser adquirido pelo cliente em no máximo uma troca.

## Diagrama Conceitual (Mermaid)

```mermaid
erDiagram
    CD ||--|{ MUSICA : contem
    CANTOR ||--o{ MUSICA : interpreta
    CD ||--o{ EXEMPLAR : possui
    CLIENTE ||--o{ TROCA : realiza
    EXEMPLAR ||--o| TROCA : entregue_em
    EXEMPLAR ||--o| TROCA : adquirido_em