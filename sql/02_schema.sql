-- =====================================================================
-- Tifosi — Script 2 : création du schéma (tables et contraintes)
--   mysql -u tifosi -p tifosi < sql/02_schema.sql
--
-- Sécurité / intégrité des données :
--   * NOT NULL       : champs obligatoires
--   * UNIQUE         : pas de doublon sur les noms et les emails
--   * CHECK          : prix et quantités strictement positifs, email plausible
--   * FOREIGN KEY    : impossible de référencer une ligne qui n'existe pas
--   * ENGINE=InnoDB  : moteur qui applique réellement les clés étrangères
-- (CHECK est appliqué à partir de MySQL 8.0.16 / MariaDB 10.2.1)
-- =====================================================================

USE tifosi;

-- Suppression dans l'ordre inverse des dépendances (script relançable)
DROP TABLE IF EXISTS achete;
DROP TABLE IF EXISTS contient;
DROP TABLE IF EXISTS comprend;
DROP TABLE IF EXISTS menu;
DROP TABLE IF EXISTS client;
DROP TABLE IF EXISTS boisson;
DROP TABLE IF EXISTS focaccia;
DROP TABLE IF EXISTS marque;
DROP TABLE IF EXISTS ingredient;

-- ---------------------------------------------------------------------
-- Tables « simples » (aucune clé étrangère)
-- ---------------------------------------------------------------------

CREATE TABLE ingredient (
    id_ingredient INT          NOT NULL AUTO_INCREMENT,
    nom           VARCHAR(50)  NOT NULL,
    CONSTRAINT pk_ingredient     PRIMARY KEY (id_ingredient),
    CONSTRAINT uq_ingredient_nom UNIQUE (nom)
) ENGINE=InnoDB;

CREATE TABLE marque (
    id_marque INT         NOT NULL AUTO_INCREMENT,
    nom       VARCHAR(50) NOT NULL,
    CONSTRAINT pk_marque     PRIMARY KEY (id_marque),
    CONSTRAINT uq_marque_nom UNIQUE (nom)
) ENGINE=InnoDB;

CREATE TABLE focaccia (
    id_focaccia INT          NOT NULL AUTO_INCREMENT,
    nom         VARCHAR(50)  NOT NULL,
    prix        DECIMAL(5,2) NOT NULL,
    CONSTRAINT pk_focaccia      PRIMARY KEY (id_focaccia),
    CONSTRAINT uq_focaccia_nom  UNIQUE (nom),
    CONSTRAINT ck_focaccia_prix CHECK (prix > 0)
) ENGINE=InnoDB;

CREATE TABLE client (
    id_client   INT          NOT NULL AUTO_INCREMENT,
    nom         VARCHAR(50)  NOT NULL,
    email       VARCHAR(150) NOT NULL,
    code_postal INT          NOT NULL,
    CONSTRAINT pk_client          PRIMARY KEY (id_client),
    CONSTRAINT uq_client_email    UNIQUE (email),
    CONSTRAINT ck_client_email    CHECK (email LIKE '%_@_%._%'),
    CONSTRAINT ck_client_cp       CHECK (code_postal BETWEEN 1000 AND 99999)
) ENGINE=InnoDB;
