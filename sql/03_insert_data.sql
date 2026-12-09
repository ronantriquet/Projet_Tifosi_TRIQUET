-- =====================================================================
-- Tifosi — Script 3 : insertion des données de test
--   mysql -u tifosi -p tifosi < sql/03_insert_data.sql
-- Source : fichiers ingredient.xlsx, marque.xlsx, boisson.xlsx, focaccia.xlsx
-- =====================================================================

USE tifosi;
SET NAMES utf8mb4;

-- Vider les tables (script relançable), enfants d'abord
DELETE FROM comprend;
DELETE FROM boisson;
DELETE FROM focaccia;
DELETE FROM marque;
DELETE FROM ingredient;

-- ---------------------------------------------------------------------
-- Ingrédients (ingredient.xlsx)
-- ---------------------------------------------------------------------
INSERT INTO ingredient (id_ingredient, nom) VALUES
    (1, 'Ail'),
    (2, 'Ananas'),
    (3, 'Artichaut'),
    (4, 'Bacon'),
    (5, 'Base Tomate'),
    (6, 'Base crème'),
    (7, 'Champignon'),
    (8, 'Chevre'),
    (9, 'Cresson'),
    (10, 'Emmental'),
    (11, 'Gorgonzola'),
    (12, 'Jambon cuit'),
    (13, 'Jambon fumé'),
    (14, 'Oeuf'),
    (15, 'Oignon'),
    (16, 'Olive noire'),
    (17, 'Olive verte'),
    (18, 'Parmesan'),
    (19, 'Piment'),
    (20, 'Poivre'),
    (21, 'Pomme de terre'),
    (22, 'Raclette'),
    (23, 'Salami'),
    (24, 'Tomate cerise'),
    (25, 'Mozarella');

-- ---------------------------------------------------------------------
-- Marques (marque.xlsx)
-- ---------------------------------------------------------------------
INSERT INTO marque (id_marque, nom) VALUES
    (1, 'Coca-cola'),
    (2, 'Cristalline'),
    (3, 'Monster'),
    (4, 'Pepsico');

-- ---------------------------------------------------------------------
-- Boissons (boisson.xlsx) — la marque est convertie en id_marque
-- ---------------------------------------------------------------------
INSERT INTO boisson (id_boisson, nom, id_marque) VALUES
    (1, 'Coca-cola zéro', 1),  -- Coca-cola
    (2, 'Coca-cola original', 1),  -- Coca-cola
    (3, 'Fanta citron', 1),  -- Coca-cola
    (4, 'Fanta orange', 1),  -- Coca-cola
    (5, 'Capri-sun', 1),  -- Coca-cola
    (6, 'Pepsi', 4),  -- Pepsico
    (7, 'Pepsi Max Zéro', 4),  -- Pepsico
    (8, 'Lipton zéro citron', 4),  -- Pepsico
    (9, 'Lipton Peach', 4),  -- Pepsico
    (10, 'Monster energy ultra gold', 3),  -- Monster
    (11, 'Monster energy ultra blue', 3),  -- Monster
    (12, 'Eau de source', 2);  -- Cristalline

-- ---------------------------------------------------------------------
-- Focaccias (focaccia.xlsx)
-- ---------------------------------------------------------------------
INSERT INTO focaccia (id_focaccia, nom, prix) VALUES
    (1, 'Mozaccia', 9.80),
    (2, 'Gorgonzollaccia', 10.80),
    (3, 'Raclaccia', 8.90),
    (4, 'Emmentalaccia', 9.80),
    (5, 'Tradizione', 8.90),
    (6, 'Hawaienne', 11.20),
    (7, 'Américaine', 10.80),
    (8, 'Paysanne', 12.80);
