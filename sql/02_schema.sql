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

-- ---------------------------------------------------------------------
-- Tables avec clés étrangères (associations (1,1) du MCD)
-- ---------------------------------------------------------------------

-- appartient : une boisson a exactement une marque (1,1)
CREATE TABLE boisson (
    id_boisson INT         NOT NULL AUTO_INCREMENT,
    nom        VARCHAR(50) NOT NULL,
    id_marque  INT         NOT NULL,
    CONSTRAINT pk_boisson        PRIMARY KEY (id_boisson),
    CONSTRAINT uq_boisson_nom    UNIQUE (nom),
    CONSTRAINT fk_boisson_marque FOREIGN KEY (id_marque)
        REFERENCES marque (id_marque)
        ON UPDATE CASCADE
        ON DELETE RESTRICT          -- on ne supprime pas une marque encore utilisée
) ENGINE=InnoDB;

-- est constitué : un menu contient exactement une focaccia (1,1)
CREATE TABLE menu (
    id_menu     INT          NOT NULL AUTO_INCREMENT,
    nom         VARCHAR(50)  NOT NULL,
    prix        DECIMAL(5,2) NOT NULL,
    id_focaccia INT          NOT NULL,
    CONSTRAINT pk_menu          PRIMARY KEY (id_menu),
    CONSTRAINT uq_menu_nom      UNIQUE (nom),
    CONSTRAINT ck_menu_prix     CHECK (prix > 0),
    CONSTRAINT fk_menu_focaccia FOREIGN KEY (id_focaccia)
        REFERENCES focaccia (id_focaccia)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Tables d'association (associations (x,n)-(x,n) du MCD)
-- ---------------------------------------------------------------------

-- comprend : quels ingrédients, et en quelle quantité (en grammes), dans chaque focaccia
CREATE TABLE comprend (
    id_focaccia   INT NOT NULL,
    id_ingredient INT NOT NULL,
    quantite      INT NOT NULL,
    CONSTRAINT pk_comprend            PRIMARY KEY (id_focaccia, id_ingredient),
    CONSTRAINT ck_comprend_quantite   CHECK (quantite > 0),
    CONSTRAINT fk_comprend_focaccia   FOREIGN KEY (id_focaccia)
        REFERENCES focaccia (id_focaccia)
        ON UPDATE CASCADE
        ON DELETE CASCADE,          -- supprimer une focaccia supprime sa recette
    CONSTRAINT fk_comprend_ingredient FOREIGN KEY (id_ingredient)
        REFERENCES ingredient (id_ingredient)
        ON UPDATE CASCADE
        ON DELETE RESTRICT          -- on ne supprime pas un ingrédient encore utilisé
) ENGINE=InnoDB;

-- contient : les boissons proposées dans chaque menu
CREATE TABLE contient (
    id_menu    INT NOT NULL,
    id_boisson INT NOT NULL,
    CONSTRAINT pk_contient         PRIMARY KEY (id_menu, id_boisson),
    CONSTRAINT fk_contient_menu    FOREIGN KEY (id_menu)
        REFERENCES menu (id_menu)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_contient_boisson FOREIGN KEY (id_boisson)
        REFERENCES boisson (id_boisson)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- achete : historique des achats de menus par les clients
-- date_achat fait partie de la clé : un client peut racheter le même menu un autre jour
CREATE TABLE achete (
    id_client  INT  NOT NULL,
    id_menu    INT  NOT NULL,
    date_achat DATE NOT NULL,
    CONSTRAINT pk_achete        PRIMARY KEY (id_client, id_menu, date_achat),
    CONSTRAINT fk_achete_client FOREIGN KEY (id_client)
        REFERENCES client (id_client)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,         -- on conserve l'historique des ventes
    CONSTRAINT fk_achete_menu   FOREIGN KEY (id_menu)
        REFERENCES menu (id_menu)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Remarque : les cardinalités minimales « 1 » côté focaccia (comprend 1,n) et
-- menu (contient 1,n) ne peuvent pas être imposées par une simple contrainte SQL ;
-- elles sont garanties par le script d'insertion (chaque focaccia reçoit ses ingrédients).
