-- ============================================================================
-- Projeto: Ô, Meu! Troca Esse Disco
-- Arquivo: database/dql/consultas.sql
-- Descrição: 20 consultas analíticas + validações de carga e integridade
-- ============================================================================

USE troca_esse_disco;

-- ============================================================================
-- BLOCO 1: CONSULTAS INTRODUTÓRIAS, FILTROS E ORDENAÇÃO (Card OM-7)
-- ============================================================================

-- Q01. Listar todos os artistas cadastrados em ordem alfabética, exibindo nome e gênero principal.
SELECT
    id_cantor,
    nome,
    genero_principal
FROM cantor
ORDER BY nome ASC;

-- Q02. Listar os CDs lançados a partir de 2010, ordenados do lançamento mais recente para o mais antigo.
SELECT
    id_cd,
    nome AS titulo_cd,
    gravadora,
    data_lancamento
FROM cd
WHERE data_lancamento >= '2010-01-01'
ORDER BY data_lancamento DESC, nome ASC;

-- Q03. Listar todos os exemplares disponíveis com estado de conservação 'NOVO' ou 'OTIMO', ordenados pelo menor preço-base.
SELECT
    id_exemplar,
    id_cd,
    conservacao,
    status,
    preco_base,
    data_entrada
FROM exemplar
WHERE status = 'DISPONIVEL'
  AND conservacao IN ('NOVO', 'OTIMO')
ORDER BY preco_base ASC;

-- Q04. Listar as músicas com duração superior a 4 minutos (240 segundos), ordenadas da mais longa para a mais curta.
SELECT
    id_cd,
    numero_musica,
    titulo,
    tempo_segundos,
    ROUND(tempo_segundos / 60, 2) AS duracao_minutos,
    genero
FROM musica
WHERE tempo_segundos > 240
ORDER BY tempo_segundos DESC;

-- Q05. Listar os clientes cujo nome ou e-mail contém determinado termo (ex.: 'silva' ou domínio específico), ordenados por nome.
SELECT
    id_cliente,
    nome,
    email
FROM cliente
WHERE nome LIKE '%a%'
ORDER BY nome ASC;


-- ============================================================================
-- BLOCO 2: JUNÇÕES (JOIN) E AGRUPAMENTOS (GROUP BY / HAVING) (Card OM-8)
-- ============================================================================

-- Q06. Exibir o catálogo completo de faixas com título do CD, número da faixa, nome da música, duração e intérprete principal.
SELECT
    c.nome AS album,
    m.numero_musica,
    m.titulo AS faixa,
    m.tempo_segundos,
    ca.nome AS interprete
FROM musica m
INNER JOIN cd c ON m.id_cd = c.id_cd
INNER JOIN cantor ca ON m.id_cantor = ca.id_cantor
ORDER BY c.nome ASC, m.numero_musica ASC;

-- Q07. Listar os exemplares disponíveis em estoque com o título do álbum, gravadora, conservação e preço-base.
SELECT
    e.id_exemplar,
    c.nome AS album,
    c.gravadora,
    e.conservacao,
    e.preco_base,
    e.data_entrada
FROM exemplar e
INNER JOIN cd c ON e.id_cd = c.id_cd
WHERE e.status = 'DISPONIVEL'
ORDER BY c.nome ASC, e.preco_base ASC;

-- Q08. Identificar CDs cadastrados no catálogo que atualmente NÃO possuem nenhum exemplar disponível em estoque (RN01).
SELECT
    c.id_cd,
    c.nome AS album,
    c.gravadora,
    c.data_lancamento
FROM cd c
LEFT JOIN exemplar e
    ON c.id_cd = e.id_cd
   AND e.status = 'DISPONIVEL'
WHERE e.id_exemplar IS NULL
ORDER BY c.nome ASC;

-- Q09. Calcular a quantidade de faixas e a duração total (em segundos e minutos) de cada CD.
SELECT
    c.id_cd,
    c.nome AS album,
    COUNT(m.numero_musica) AS total_faixas,
    SUM(m.tempo_segundos) AS duracao_total_segundos,
    ROUND(SUM(m.tempo_segundos) / 60, 2) AS duracao_total_minutos
FROM cd c
LEFT JOIN musica m ON c.id_cd = m.id_cd
GROUP BY c.id_cd, c.nome
ORDER BY duracao_total_segundos DESC;

-- Q10. Listar os intérpretes que gravaram mais de 50 músicas no catálogo, ordenados pela quantidade de faixas.
SELECT
    ca.id_cantor,
    ca.nome AS interprete,
    ca.genero_principal,
    COUNT(*) AS total_musicas_interpretadas
FROM cantor ca
INNER JOIN musica m ON ca.id_cantor = m.id_cantor
GROUP BY ca.id_cantor, ca.nome, ca.genero_principal
HAVING COUNT(*) > 50
ORDER BY total_musicas_interpretadas DESC;

-- Q11. Apurar a quantidade de exemplares em estoque e o valor médio do preço-base por estado de conservação.
SELECT
    conservacao,
    COUNT(id_exemplar) AS qtd_disponivel,
    MIN(preco_base) AS menor_preco,
    ROUND(AVG(preco_base), 2) AS preco_medio,
    MAX(preco_base) AS maior_preco
FROM exemplar
WHERE status = 'DISPONIVEL'
GROUP BY conservacao
ORDER BY preco_medio DESC;

-- Q12. Listar as gravadoras que possuem mais de 30 álbuns cadastrados no catálogo.
SELECT
    gravadora,
    COUNT(id_cd) AS total_albums
FROM cd
GROUP BY gravadora
HAVING COUNT(id_cd) > 30
ORDER BY total_albums DESC;

-- Q13. Listar os artistas que ainda não possuem nenhuma música vinculada no catálogo (RN03).
SELECT
    ca.id_cantor,
    ca.nome AS interprete,
    ca.genero_principal
FROM cantor ca
LEFT JOIN musica m ON ca.id_cantor = m.id_cantor
WHERE m.id_cantor IS NULL
ORDER BY ca.nome ASC;


-- ============================================================================
-- BLOCO 3: TROCAS, CÁLCULOS FINANCEIROS, UNION ALL E VALIDAÇÃO (Card OM-9)
-- ============================================================================

-- Q14. Detalhar todas as trocas realizadas: data, cliente, álbum entregue (e conservação), álbum adquirido, preço-base, desconto (%) e valor final pago (RN08).
SELECT
    t.id_troca,
    t.data_troca,
    cl.nome AS cliente,
    cd_ent.nome AS cd_entregue,
    ex_ent.conservacao AS conservacao_entregue,
    cd_adq.nome AS cd_adquirido,
    ex_adq.preco_base AS preco_base_adquirido,
    t.desconto_percentual,
    ROUND(ex_adq.preco_base * (1 - t.desconto_percentual / 100), 2) AS valor_final
FROM troca t
INNER JOIN cliente cl ON t.id_cliente = cl.id_cliente
INNER JOIN exemplar ex_ent ON t.id_exemplar_entregue = ex_ent.id_exemplar
INNER JOIN cd cd_ent ON ex_ent.id_cd = cd_ent.id_cd
INNER JOIN exemplar ex_adq ON t.id_exemplar_adquirido = ex_adq.id_exemplar
INNER JOIN cd cd_adq ON ex_adq.id_cd = cd_adq.id_cd
ORDER BY t.data_troca DESC, t.id_troca ASC;

-- Q15. Calcular o faturamento total líquido (soma dos valores finais) e o total de descontos concedidos em todas as trocas.
SELECT
    COUNT(t.id_troca) AS total_trocas,
    SUM(ex_adq.preco_base) AS valor_bruto_adquiridos,
    SUM(ROUND(ex_adq.preco_base * (t.desconto_percentual / 100), 2)) AS total_descontos_concedidos,
    SUM(ROUND(ex_adq.preco_base * (1 - t.desconto_percentual / 100), 2)) AS faturamento_liquido_total
FROM troca t
INNER JOIN exemplar ex_adq ON t.id_exemplar_adquirido = ex_adq.id_exemplar;

-- Q16. Listar os clientes que realizaram 2 ou mais trocas, mostrando total de trocas e valor total desembolsado.
SELECT
    cl.id_cliente,
    cl.nome AS cliente,
    cl.email,
    COUNT(t.id_troca) AS qtd_trocas,
    SUM(ROUND(ex_adq.preco_base * (1 - t.desconto_percentual / 100), 2)) AS total_gasto
FROM cliente cl
INNER JOIN troca t ON cl.id_cliente = t.id_cliente
INNER JOIN exemplar ex_adq ON t.id_exemplar_adquirido = ex_adq.id_exemplar
GROUP BY cl.id_cliente, cl.nome, cl.email
HAVING COUNT(t.id_troca) >= 2
ORDER BY total_gasto DESC;

-- Q17. Listar os clientes cadastrados que nunca realizaram nenhuma troca (RN05).
SELECT
    cl.id_cliente,
    cl.nome,
    cl.email
FROM cliente cl
LEFT JOIN troca t ON cl.id_cliente = t.id_cliente
WHERE t.id_troca IS NULL
ORDER BY cl.nome ASC;

-- Q18. Histórico unificado de movimentação de exemplares nas trocas (ENTRADA na loja vs. SAÍDA da loja) utilizando UNION ALL.
SELECT
    t.id_troca,
    t.data_troca,
    'ENTRADA (Entregue pelo Cliente)' AS tipo_movimentacao,
    ex.id_exemplar,
    c.nome AS album,
    ex.conservacao,
    ex.status AS status_atual
FROM troca t
INNER JOIN exemplar ex ON t.id_exemplar_entregue = ex.id_exemplar
INNER JOIN cd c ON ex.id_cd = c.id_cd

UNION ALL

SELECT
    t.id_troca,
    t.data_troca,
    'SAIDA (Adquirido pelo Cliente)' AS tipo_movimentacao,
    ex.id_exemplar,
    c.nome AS album,
    ex.conservacao,
    ex.status AS status_atual
FROM troca t
INNER JOIN exemplar ex ON t.id_exemplar_adquirido = ex.id_exemplar
INNER JOIN cd c ON ex.id_cd = c.id_cd
ORDER BY id_troca ASC, tipo_movimentacao ASC;

-- Q19. Ranking dos 10 CDs mais adquiridos em trocas, exibindo título, gravadora e quantidade de vezes trocado.
SELECT
    c.id_cd,
    c.nome AS album,
    c.gravadora,
    COUNT(t.id_troca) AS vezes_adquirido
FROM troca t
INNER JOIN exemplar ex_adq ON t.id_exemplar_adquirido = ex_adq.id_exemplar
INNER JOIN cd c ON ex_adq.id_cd = c.id_cd
GROUP BY c.id_cd, c.nome, c.gravadora
ORDER BY vezes_adquirido DESC, c.nome ASC
LIMIT 10;

-- Q20. Apurar o ticket médio líquido e a quantidade de trocas agrupados por percentual de desconto concedido.
SELECT
    t.desconto_percentual,
    COUNT(t.id_troca) AS qtd_trocas,
    ROUND(AVG(ex_adq.preco_base * (1 - t.desconto_percentual / 100)), 2) AS ticket_medio_liquido,
    SUM(ROUND(ex_adq.preco_base * (1 - t.desconto_percentual / 100), 2)) AS receita_liquida
FROM troca t
INNER JOIN exemplar ex_adq ON t.id_exemplar_adquirido = ex_adq.id_exemplar
GROUP BY t.desconto_percentual
ORDER BY t.desconto_percentual ASC;


-- ============================================================================
-- CONSULTAS DE AUDITORIA E VALIDAÇÃO DA CARGA (Cards OM-6 e OM-9)
-- ============================================================================

-- V01. Conferência das contagens oficiais esperadas (64, 520, 3640, 48, 680, 40)
SELECT 'cantor'   AS tabela, COUNT(*) AS registros_carregados, 64   AS esperado FROM cantor
UNION ALL
SELECT 'cd'       AS tabela, COUNT(*) AS registros_carregados, 520  AS esperado FROM cd
UNION ALL
SELECT 'musica'   AS tabela, COUNT(*) AS registros_carregados, 3640 AS esperado FROM musica
UNION ALL
SELECT 'cliente'  AS tabela, COUNT(*) AS registros_carregados, 48   AS esperado FROM cliente
UNION ALL
SELECT 'exemplar' AS tabela, COUNT(*) AS registros_carregados, 680  AS esperado FROM exemplar
UNION ALL
SELECT 'troca'    AS tabela, COUNT(*) AS registros_carregados, 40   AS esperado FROM troca;

-- V02. Auditoria de coerência dos descontos (RN07): deve retornar 0 linhas divergentes
SELECT
    t.id_troca,
    ex_ent.conservacao,
    t.desconto_percentual AS desconto_registrado,
    CASE ex_ent.conservacao
        WHEN 'REGULAR' THEN 5.00
        WHEN 'BOM'     THEN 10.00
        WHEN 'OTIMO'   THEN 15.00
        WHEN 'NOVO'    THEN 20.00
    END AS desconto_esperado_rn07
FROM troca t
INNER JOIN exemplar ex_ent ON t.id_exemplar_entregue = ex_ent.id_exemplar
WHERE t.desconto_percentual <> CASE ex_ent.conservacao
    WHEN 'REGULAR' THEN 5.00
    WHEN 'BOM'     THEN 10.00
    WHEN 'OTIMO'   THEN 15.00
    WHEN 'NOVO'    THEN 20.00
END;

-- V03. Auditoria de status pós-carga (RN09): exemplares adquiridos devem estar 'TROCADO' e entregues 'DISPONIVEL'
SELECT
    t.id_troca,
    ex_ent.id_exemplar AS exemplar_entregue,
    ex_ent.status AS status_entregue_esperado_disponivel,
    ex_adq.id_exemplar AS exemplar_adquirido,
    ex_adq.status AS status_adquirido_esperado_trocado
FROM troca t
INNER JOIN exemplar ex_ent ON t.id_exemplar_entregue = ex_ent.id_exemplar
INNER JOIN exemplar ex_adq ON t.id_exemplar_adquirido = ex_adq.id_exemplar
WHERE ex_ent.status <> 'DISPONIVEL'
   OR ex_adq.status <> 'TROCADO';