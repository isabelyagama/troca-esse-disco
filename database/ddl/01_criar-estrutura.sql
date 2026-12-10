-- ============================================================================
-- PROJETO: Ô, Meu! Troca Esse Disco
-- ARQUIVO: database/ddl/01_criar-estrutura.sql
-- SGBD: MySQL 8.0.16+ (Suporte nativo a CHECK constraints e utf8mb4)
-- ============================================================================

DROP DATABASE IF EXISTS troca_esse_disco;
CREATE DATABASE troca_esse_disco
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE troca_esse_disco;

-- 1. Tabela cantor
CREATE TABLE cantor (
    id_cantor INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(150) NOT NULL,
    biografia TEXT NULL,
    genero_principal VARCHAR(80) NOT NULL,
    CONSTRAINT pk_cantor PRIMARY KEY (id_cantor)
) ENGINE=InnoDB;

-- 2. Tabela cd
CREATE TABLE cd (
    id_cd INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(150) NOT NULL,
    gravadora VARCHAR(100) NOT NULL,
    data_lancamento DATE NOT NULL,
    CONSTRAINT pk_cd PRIMARY KEY (id_cd)
) ENGINE=InnoDB;

-- 3. Tabela musica (Entidade fraca com PK composta)
CREATE TABLE musica (
    id_cd INT UNSIGNED NOT NULL,
    numero_musica SMALLINT UNSIGNED NOT NULL,
    titulo VARCHAR(150) NOT NULL,
    tempo_segundos INT UNSIGNED NOT NULL,
    genero VARCHAR(80) NOT NULL,
    id_cantor INT UNSIGNED NOT NULL,
    CONSTRAINT pk_musica PRIMARY KEY (id_cd, numero_musica),
    CONSTRAINT fk_musica_cd FOREIGN KEY (id_cd)
        REFERENCES cd (id_cd)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_musica_cantor FOREIGN KEY (id_cantor)
        REFERENCES cantor (id_cantor)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_musica_numero CHECK (numero_musica > 0),
    CONSTRAINT chk_musica_tempo CHECK (tempo_segundos > 0)
) ENGINE=InnoDB;

-- 4. Tabela cliente
CREATE TABLE cliente (
    id_cliente INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(180) NOT NULL,
    CONSTRAINT pk_cliente PRIMARY KEY (id_cliente),
    CONSTRAINT uq_cliente_email UNIQUE (email)
) ENGINE=InnoDB;

-- 5. Tabela exemplar
CREATE TABLE exemplar (
    id_exemplar INT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_cd INT UNSIGNED NOT NULL,
    conservacao ENUM('REGULAR', 'BOM', 'OTIMO', 'NOVO') NOT NULL,
    status ENUM('DISPONIVEL', 'TROCADO') NOT NULL DEFAULT 'DISPONIVEL',
    preco_base DECIMAL(10, 2) NOT NULL,
    data_entrada DATE NOT NULL,
    CONSTRAINT pk_exemplar PRIMARY KEY (id_exemplar),
    CONSTRAINT fk_exemplar_cd FOREIGN KEY (id_cd)
        REFERENCES cd (id_cd)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_exemplar_preco CHECK (preco_base >= 0.00)
) ENGINE=InnoDB;

-- 6. Tabela troca
CREATE TABLE troca (
    id_troca INT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_cliente INT UNSIGNED NOT NULL,
    id_exemplar_entregue INT UNSIGNED NOT NULL,
    id_exemplar_adquirido INT UNSIGNED NOT NULL,
    desconto_percentual DECIMAL(5, 2) NOT NULL,
    data_troca DATE NOT NULL,
    CONSTRAINT pk_troca PRIMARY KEY (id_troca),
    CONSTRAINT fk_troca_cliente FOREIGN KEY (id_cliente)
        REFERENCES cliente (id_cliente)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_troca_exemplar_entregue FOREIGN KEY (id_exemplar_entregue)
        REFERENCES exemplar (id_exemplar)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_troca_exemplar_adquirido FOREIGN KEY (id_exemplar_adquirido)
        REFERENCES exemplar (id_exemplar)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT uq_troca_entregue UNIQUE (id_exemplar_entregue),
    CONSTRAINT uq_troca_adquirido UNIQUE (id_exemplar_adquirido),
    CONSTRAINT chk_troca_exemplares_distintos CHECK (id_exemplar_entregue <> id_exemplar_adquirido),
    CONSTRAINT chk_troca_desconto_valido CHECK (desconto_percentual IN (5.00, 10.00, 15.00, 20.00))
) ENGINE=InnoDB;