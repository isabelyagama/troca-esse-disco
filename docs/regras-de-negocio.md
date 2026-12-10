# Regras de Negócio — Ô, Meu! Troca Esse Disco

- **RN01 — Álbum vs. Unidade Física:** `cd` representa a obra/álbum abstrato. Um álbum pode ter zero ou muitos exemplares físicos (`exemplar`), podendo existir no catálogo sem estoque disponível.
- **RN02 — Identificação de Faixas:** Cada música pertence a um único CD e é identificada pela chave primária composta `(id_cd, numero_musica)`, reiniciando a numeração em cada álbum.
- **RN03 — Intérprete Principal:** Cada música possui exatamente um intérprete principal (`id_cantor` obrigatório); um artista pode interpretar zero ou muitas músicas.
- **RN04 — Domínio de Exemplares:** Todo exemplar pertence a um CD (`id_cd`). Os valores válidos para `conservacao` são `'REGULAR'`, `'BOM'`, `'OTIMO'` ou `'NOVO'`. Os valores válidos para `status` são `'DISPONIVEL'` ou `'TROCADO'`.
- **RN05 — Unicidade de Cliente:** O `email` do cliente é único (`UNIQUE`). Um cliente pode realizar zero ou várias trocas.
- **RN06 — Integridade das Trocas:** Cada troca relaciona um cliente, um exemplar entregue (`id_exemplar_entregue`) e um exemplar adquirido (`id_exemplar_adquirido`):
  - Os dois exemplares da mesma troca devem ser distintos (`id_exemplar_entregue <> id_exemplar_adquirido`).
  - Um mesmo exemplar não pode ser entregue duas vezes (`UNIQUE (id_exemplar_entregue)`) nem adquirido duas vezes (`UNIQUE (id_exemplar_adquirido)`).
- **RN07 — Tabela de Descontos:**
  - `REGULAR` = **5%**
  - `BOM` = **10%**
  - `OTIMO` = **15%**
  - `NOVO` = **20%**
  - O desconto não é cumulativo e incide exclusivamente sobre o `preco_base` do exemplar adquirido.
- **RN08 — Fórmula do Valor Final:** `valor_final = ROUND(preco_base_do_adquirido * (1 - desconto_percentual / 100), 2)`. Não há devolução ou crédito em dinheiro caso o exemplar entregue tenha valor superior ao adquirido.
- **RN09 — Status Pós-Carga:** Na massa inicial, exemplares adquiridos em troca possuem status `'TROCADO'` e exemplares entregues pelos clientes integram o estoque da loja com status `'DISPONIVEL'`.
- **RN10 — Escopo:** O sistema modela apenas trocas concluídas, sem módulo de caixa, pagamentos ou interface web.