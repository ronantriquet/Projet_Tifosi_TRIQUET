-- =====================================================================
-- Tifosi — Script 4 : requêtes de vérification
--   mysql -u tifosi -p tifosi -t < sql/04_test_queries.sql
--
-- Pour chaque requête : numéro et but, code SQL, résultat attendu,
-- résultat obtenu, commentaire sur les écarts.
-- « Attendu » = calculé à la main à partir des fichiers Excel fournis.
-- « Obtenu »  = sortie réelle du serveur (MariaDB 10.11, compatible MySQL 8).
-- =====================================================================

USE tifosi;
SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- Requête 1 — Liste des noms des focaccias par ordre alphabétique croissant
-- ---------------------------------------------------------------------
SELECT nom
FROM focaccia
ORDER BY nom ASC;
-- Attendu : 8 focaccias : Américaine, Emmentalaccia, Gorgonzollaccia, Hawaienne,
--           Mozaccia, Paysanne, Raclaccia, Tradizione
-- Obtenu  : Américaine | Emmentalaccia | Gorgonzollaccia | Hawaienne |
--           Mozaccia | Paysanne | Raclaccia | Tradizione   (8 lignes)
-- Écart   : aucun. La collation utf8mb4_unicode_ci ignore les accents :
--           « Américaine » est bien classée à la lettre A.

-- ---------------------------------------------------------------------
-- Requête 2 — Nombre total d'ingrédients
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS nombre_ingredients
FROM ingredient;
-- Attendu : 25 (lignes de ingredient.xlsx)
-- Obtenu  : 25
-- Écart   : aucun.

-- ---------------------------------------------------------------------
-- Requête 3 — Prix moyen des focaccias
-- ---------------------------------------------------------------------
SELECT ROUND(AVG(prix), 2) AS prix_moyen
FROM focaccia;
-- Attendu : (9.80 + 10.80 + 8.90 + 9.80 + 8.90 + 11.20 + 10.80 + 12.80) / 8
--           = 83.00 / 8 = 10.375 → 10.38 € arrondi au centime
-- Obtenu  : 10.38
-- Écart   : aucun. Sans ROUND(), MySQL affiche 10.375000.

-- ---------------------------------------------------------------------
-- Requête 4 — Liste des boissons avec leur marque, triée par nom de boisson
-- ---------------------------------------------------------------------
SELECT b.nom AS boisson, m.nom AS marque
FROM boisson b
JOIN marque m ON m.id_marque = b.id_marque
ORDER BY b.nom ASC;
-- Attendu : les 12 boissons de boisson.xlsx avec leur marque, triées A → Z
-- Obtenu  :
--   Capri-sun                 | Coca-cola
--   Coca-cola original        | Coca-cola
--   Coca-cola zéro            | Coca-cola
--   Eau de source             | Cristalline
--   Fanta citron              | Coca-cola
--   Fanta orange              | Coca-cola
--   Lipton Peach              | Pepsico
--   Lipton zéro citron        | Pepsico
--   Monster energy ultra blue | Monster
--   Monster energy ultra gold | Monster
--   Pepsi                     | Pepsico
--   Pepsi Max Zéro            | Pepsico
-- Écart   : aucun (12 lignes). Le tri ignore la casse : « Lipton Peach » avant
--           « Lipton zéro citron ».

-- ---------------------------------------------------------------------
-- Requête 5 — Liste des ingrédients d'une Raclaccia
-- ---------------------------------------------------------------------
SELECT i.nom AS ingredient, c.quantite AS quantite_g
FROM focaccia f
JOIN comprend c   ON c.id_focaccia   = f.id_focaccia
JOIN ingredient i ON i.id_ingredient = c.id_ingredient
WHERE f.nom = 'Raclaccia'
ORDER BY i.nom;
-- Attendu : Base tomate, raclette, cresson, ail, champignon, parmesan, poivre (7)
-- Obtenu  :
--   Ail 2 g | Base Tomate 200 g | Champignon 40 g | Cresson 20 g |
--   Parmesan 50 g | Poivre 1 g | Raclette 50 g   (7 lignes)
-- Écart   : aucun. La quantité a été ajoutée pour plus d'information.

-- ---------------------------------------------------------------------
-- Requête 6 — Nom et nombre d'ingrédients de chaque focaccia
-- ---------------------------------------------------------------------
SELECT f.nom AS focaccia, COUNT(c.id_ingredient) AS nombre_ingredients
FROM focaccia f
LEFT JOIN comprend c ON c.id_focaccia = f.id_focaccia
GROUP BY f.id_focaccia, f.nom
ORDER BY f.nom;
-- Attendu : Mozaccia 10, Gorgonzollaccia 8, Raclaccia 7, Emmentalaccia 7,
--           Tradizione 9, Hawaienne 9, Américaine 8, Paysanne 12
-- Obtenu  : Américaine 8 | Emmentalaccia 7 | Gorgonzollaccia 8 | Hawaienne 9 |
--           Mozaccia 10 | Paysanne 12 | Raclaccia 7 | Tradizione 9
-- Écart   : aucun. LEFT JOIN : une focaccia sans ingrédient apparaîtrait avec 0.

-- ---------------------------------------------------------------------
-- Requête 7 — Nom de la focaccia qui a le plus d'ingrédients
-- ---------------------------------------------------------------------
SELECT f.nom AS focaccia, COUNT(c.id_ingredient) AS nombre_ingredients
FROM focaccia f
JOIN comprend c ON c.id_focaccia = f.id_focaccia
GROUP BY f.id_focaccia, f.nom
HAVING COUNT(c.id_ingredient) = (
    SELECT MAX(nb) FROM (
        SELECT COUNT(*) AS nb FROM comprend GROUP BY id_focaccia
    ) AS t
);
-- Attendu : Paysanne (12 ingrédients)
-- Obtenu  : Paysanne | 12
-- Écart   : aucun. On compare au maximum plutôt que d'utiliser « LIMIT 1 »,
--           pour afficher toutes les focaccias en cas d'égalité.

-- ---------------------------------------------------------------------
-- Requête 8 — Liste des focaccias qui contiennent de l'ail
-- ---------------------------------------------------------------------
SELECT f.nom AS focaccia
FROM focaccia f
JOIN comprend c   ON c.id_focaccia   = f.id_focaccia
JOIN ingredient i ON i.id_ingredient = c.id_ingredient
WHERE i.nom = 'Ail'
ORDER BY f.nom;
-- Attendu : Mozaccia, Gorgonzollaccia, Raclaccia, Paysanne
-- Obtenu  : Gorgonzollaccia | Mozaccia | Paysanne | Raclaccia   (4 lignes)
-- Écart   : aucun.

-- ---------------------------------------------------------------------
-- Requête 9 — Liste des ingrédients inutilisés
-- ---------------------------------------------------------------------
SELECT i.nom AS ingredient_inutilise
FROM ingredient i
LEFT JOIN comprend c ON c.id_ingredient = i.id_ingredient
WHERE c.id_ingredient IS NULL
ORDER BY i.nom;
-- Attendu : Salami, Tomate cerise (présents dans ingredient.xlsx mais
--           dans aucune recette de focaccia.xlsx)
-- Obtenu  : Salami | Tomate cerise
-- Écart   : aucun.

-- ---------------------------------------------------------------------
-- Requête 10 — Liste des focaccias qui n'ont pas de champignons
-- ---------------------------------------------------------------------
SELECT f.nom AS focaccia
FROM focaccia f
WHERE NOT EXISTS (
    SELECT 1
    FROM comprend c
    JOIN ingredient i ON i.id_ingredient = c.id_ingredient
    WHERE c.id_focaccia = f.id_focaccia
      AND i.nom = 'Champignon'
)
ORDER BY f.nom;
-- Attendu : Hawaienne, Américaine
-- Obtenu  : Américaine | Hawaienne
-- Écart   : aucun. Un simple « WHERE i.nom <> 'Champignon' » serait faux : il
--           renverrait toutes les focaccias ayant au moins un autre ingrédient.
