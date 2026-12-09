-- =====================================================================
-- Tifosi — Script 1 : création de la base de données et de l'utilisateur
-- À exécuter avec un compte administrateur (root) :
--   mysql -u root -p < sql/01_create_database_and_user.sql
-- =====================================================================

-- Repartir d'une base propre (le script peut être relancé)
DROP DATABASE IF EXISTS tifosi;

-- utf8mb4 : gère tous les caractères (é, è, œ, emojis…)
CREATE DATABASE tifosi
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

-- Utilisateur dédié, limité à la connexion locale.
-- ⚠️ Remplacez le mot de passe ci-dessous avant toute utilisation réelle.
DROP USER IF EXISTS 'tifosi'@'localhost';
CREATE USER 'tifosi'@'localhost' IDENTIFIED BY 'Tifosi_2026!ChangeMe';

-- Droits d'administration sur la base tifosi UNIQUEMENT (pas sur le serveur entier) :
-- il peut créer/modifier/supprimer les tables et gérer les données de tifosi.
GRANT ALL PRIVILEGES ON tifosi.* TO 'tifosi'@'localhost';

FLUSH PRIVILEGES;
