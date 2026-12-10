-- ============================================================================
-- Projeto: Ô, Meu! Troca Esse Disco
-- Arquivo: database/dml/00_carga_teste_e_operacoes.sql
-- Descrição: Massa de dados fictícia para testes + operações UPDATE e DELETE
-- ============================================================================

USE troca_esse_disco;

-- 1. Inserção de Cantores / Bandas (fictícios)
INSERT INTO cantor (id_cantor, nome, biografia, genero_principal) VALUES
    (1, 'Banda Horizonte Cinza', 'Banda ficticia de rock alternativo formada em Sao Paulo.', 'Rock'),
    (2, 'Mariana Solis', 'Cantora e compositora ficticia de MPB contemporanea.', 'MPB'),
    (3, 'Quarteto Estacao Jazz', 'Grupo instrumental ficticio focado em jazz moderno.', 'Jazz'),
    (4, 'Coletivo Onda Sonora', 'Projeto ficticio de musica eletronica experimental.', 'Eletronica'),
    (5, 'Artista Sem Faixas Teste', 'Registro ficticio criado para validar LEFT JOIN (Q13).', 'Indie');

-- 2. Inserção de CDs (fictícios)
INSERT INTO cd (id_cd, nome, gravadora, data_lancamento) VALUES
    (1, 'Ecos da Cidade', 'Selo Atlantico Sul', '2014-05-10'),
    (2, 'Mare de Outono', 'Estudio Luar', '2018-09-22'),
    (3, 'Noite em Improviso', 'Blue Note Ficticia', '2011-03-15'),
    (4, 'Frequencia Urbana', 'Neon Records', '2021-11-04'),
    (5, 'Album Esgotado Teste', 'Selo Atlantico Sul', '2009-07-19');

-- 3. Inserção de Músicas (PK composta: id_cd + numero_musica)
INSERT INTO musica (id_cd, numero_musica, titulo, tempo_segundos, genero, id_cantor) VALUES
    -- CD 1: Ecos da Cidade
    (1, 1, 'Asfalto Molhado', 215, 'Rock', 1),
    (1, 2, 'Sinal Verde', 252, 'Rock', 1),
    (1, 3, 'Ultimo Trem da Noite', 284, 'Rock', 1),
    -- CD 2: Mare de Outono
    (2, 1, 'Vento Sul', 198, 'MPB', 2),
    (2, 2, 'Folhas no Quintal', 246, 'MPB', 2),
    -- CD 3: Noite em Improviso
    (3, 1, 'Tema de Abertura', 340, 'Jazz', 3),
    (3, 2, 'Cafe e Vinil', 310, 'Jazz', 3),
    -- CD 4: Frequencia Urbana
    (4, 1, 'Pulso Sintetico', 265, 'Eletronica', 4),
    (4, 2, 'Luzes de Neon', 230, 'Eletronica', 4);

-- 4. Inserção de Clientes (fictícios)
INSERT INTO cliente (id_cliente, nome, email) VALUES
    (1, 'Lucas Ferreira', 'lucas.ferreira.fict@email.com'),
    (2, 'Camila Andrade', 'camila.andrade.fict@email.com'),
    (3, 'Rafael Nogueira', 'rafael.nogueira.fict@email.com'),
    (4, 'Beatriz Lima (Sem Trocas)', 'beatriz.lima.fict@email.com');

-- 5. Inserção de Exemplares Físicos (fictícios)
-- Observação RN09:
--   - Exemplares 1 e 2 foram adquiridos em troca -> status = 'TROCADO'
--   - Exemplares 3 e 4 foram entregues pelos clientes na troca -> status = 'DISPONIVEL'
--   - Exemplares 5 a 8 estão disponíveis no estoque normal -> status = 'DISPONIVEL'
INSERT INTO exemplar (id_exemplar, id_cd, conservacao, status, preco_base, data_entrada) VALUES
    (1, 1, 'OTIMO',   'TROCADO',    45.00, '2026-01-10'),
    (2, 2, 'NOVO',    'TROCADO',    60.00, '2026-01-12'),
    (3, 3, 'BOM',     'DISPONIVEL', 38.00, '2026-02-05'),
    (4, 4, 'OTIMO',   'DISPONIVEL', 50.00, '2026-02-18'),
    (5, 1, 'REGULAR', 'DISPONIVEL', 25.00, '2026-01-15'),
    (6, 2, 'BOM',     'DISPONIVEL', 40.00, '2026-01-20'),
    (7, 3, 'NOVO',    'DISPONIVEL', 65.00, '2026-02-01'),
    (8, 4, 'OTIMO',   'DISPONIVEL', 52.00, '2026-02-10');

-- 6. Inserção de Trocas (respeitando RN06, RN07 e RN09)
-- Troca 1: Cliente 1 entrega exemplar 3 ('BOM' -> 10.00%) e adquire exemplar 1 (preco_base 45.00 -> valor_final 40.50)
-- Troca 2: Cliente 1 entrega exemplar 4 ('OTIMO' -> 15.00%) e adquire exemplar 2 (preco_base 60.00 -> valor_final 51.00)
INSERT INTO troca (id_troca, id_cliente, id_exemplar_entregue, id_exemplar_adquirido, desconto_percentual, data_troca) VALUES
    (1, 1, 3, 1, 10.00, '2026-02-05'),
    (2, 1, 4, 2, 15.00, '2026-02-18');

-- 7. Operação UPDATE (ajuste de preço-base de um exemplar disponível em estoque)
UPDATE exemplar
SET preco_base = 28.00
WHERE id_exemplar = 5
  AND status = 'DISPONIVEL';

-- 8. Operação DELETE (inserção e remoção de um registro exclusivamente de teste sem dependências)
INSERT INTO cliente (id_cliente, nome, email)
VALUES (999, 'Cliente Temporario Teste', 'teste.temporario.fict@email.com');

DELETE FROM cliente
WHERE id_cliente = 999;