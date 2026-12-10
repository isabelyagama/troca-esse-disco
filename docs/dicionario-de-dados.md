### `docs/dicionario-de-dados.md` (Card `OM-4`)
```markdown
# Dicionário de Dados — Ô, Meu! Troca Esse Disco

### 1. Tabela `cantor`
Armazena os artistas e bandas intérpretes das faixas musicais.

| Coluna | Tipo | Nulo | Chave / Restrição | Descrição |
| :--- | :--- | :---: | :--- | :--- |
| `id_cantor` | `INT` | Não | `PK`, `AUTO_INCREMENT` | Identificador único do artista. |
| `nome` | `VARCHAR(150)` | Não | — | Nome artístico ou da banda. |
| `biografia` | `TEXT` | Sim | — | Resumo biográfico do artista. |
| `genero_principal` | `VARCHAR(60)` | Não | — | Gênero musical predominante. |

### 2. Tabela `cd`
Armazena os títulos de álbuns (obras) do catálogo.

| Coluna | Tipo | Nulo | Chave / Restrição | Descrição |
| :--- | :--- | :---: | :--- | :--- |
| `id_cd` | `INT` | Não | `PK`, `AUTO_INCREMENT` | Identificador único do álbum. |
| `nome` | `VARCHAR(150)` | Não | — | Título do CD. |
| `gravadora` | `VARCHAR(100)` | Não | — | Nome da gravadora responsável pelo lançamento. |
| `data_lancamento` | `DATE` | Não | — | Data de lançamento oficial do álbum. |

### 3. Tabela `musica`
Armazena as faixas de cada CD, identificadas por chave composta.

| Coluna | Tipo | Nulo | Chave / Restrição | Descrição |
| :--- | :--- | :---: | :--- | :--- |
| `id_cd` | `INT` | Não | `PK`, `FK (cd.id_cd)` | Identificador do CD ao qual a faixa pertence. |
| `numero_musica` | `INT` | Não | `PK`, `CHECK (> 0)` | Número sequencial da faixa dentro do CD. |
| `titulo` | `VARCHAR(150)` | Não | — | Nome da música. |
| `tempo_segundos` | `INT` | Não | `CHECK (> 0)` | Duração da faixa em segundos. |
| `genero` | `VARCHAR(60)` | Não | — | Gênero musical específico da faixa. |
| `id_cantor` | `INT` | Não | `FK (cantor.id_cantor)` | Intérprete principal da faixa. |

### 4. Tabela `cliente`
Armazena os clientes cadastrados para realização de trocas.

| Coluna | Tipo | Nulo | Chave / Restrição | Descrição |
| :--- | :--- | :---: | :--- | :--- |
| `id_cliente` | `INT` | Não | `PK`, `AUTO_INCREMENT` | Identificador único do cliente. |
| `nome` | `VARCHAR(150)` | Não | — | Nome completo do cliente. |
| `email` | `VARCHAR(150)` | Não | `UNIQUE` | Endereço de e-mail único do cliente. |

### 5. Tabela `exemplar`
Representa cada unidade física individual de um CD na loja.

| Coluna | Tipo | Nulo | Chave / Restrição | Descrição |
| :--- | :--- | :---: | :--- | :--- |
| `id_exemplar` | `INT` | Não | `PK`, `AUTO_INCREMENT` | Identificador único da unidade física. |
| `id_cd` | `INT` | Não | `FK (cd.id_cd)` | Álbum correspondente ao exemplar físico. |
| `conservacao` | `VARCHAR(15)` | Não | `CHECK ('REGULAR','BOM','OTIMO','NOVO')` | Estado físico do disco/encarte. |
| `status` | `VARCHAR(15)` | Não | `DEFAULT 'DISPONIVEL'`, `CHECK ('DISPONIVEL','TROCADO')` | Situação atual do exemplar na loja. |
| `preco_base` | `DECIMAL(10, 2)` | Não | `CHECK (preco_base > 0)` | Preço de tabela do exemplar em reais. |
| `data_entrada` | `DATE` | Não | — | Data de ingresso do exemplar no estoque. |

### 6. Tabela `troca`
Registra as operações de troca concluídas entre clientes e a loja.

| Coluna | Tipo | Nulo | Chave / Restrição | Descrição |
| :--- | :--- | :---: | :--- | :--- |
| `id_troca` | `INT` | Não | `PK`, `AUTO_INCREMENT` | Identificador único da troca. |
| `id_cliente` | `INT` | Não | `FK (cliente.id_cliente)` | Cliente que efetuou a troca. |
| `id_exemplar_entregue` | `INT` | Não | `FK (exemplar.id_exemplar)`, `UNIQUE` | Unidade física entregue pelo cliente à loja. |
| `id_exemplar_adquirido` | `INT` | Não | `FK (exemplar.id_exemplar)`, `UNIQUE` | Unidade física retirada pelo cliente. |
| `desconto_percentual` | `DECIMAL(5, 2)` | Não | `CHECK (5.00, 10.00, 15.00, 20.00)` | Percentual de desconto conforme conservação do entregue. |
| `data_troca` | `DATE` | Não | — | Data em que a troca foi concluída. |