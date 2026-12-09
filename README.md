# Tifosi — Base de données MySQL

Devoir appliqué : concevoir, créer, alimenter et tester la base de données du restaurant
de street-food italien **Tifosi** (focaccias, ingrédients, boissons, marques, menus, clients).

## Contenu du dépôt

| Fichier | Rôle |
|---|---|
| `docs/01_analyse_MCD_MLD.md` | Analyse du brief, passage du MCD au MLD, anomalies des fichiers Excel |
| `sql/01_create_database_and_user.sql` | Création de la base `tifosi` et de l'utilisateur `tifosi` |
| `sql/02_schema.sql` | **Script de création du schéma** (9 tables + contraintes) |
| `sql/03_insert_data.sql` | **Script d'insertion des données de test** |
| `sql/04_test_queries.sql` | **Script des 10 requêtes de test** (attendu / obtenu / écarts) |

## Installation et exécution

Prérequis : MySQL 8.0.16+ (ou MariaDB 10.2+), pour que les contraintes `CHECK` soient appliquées.

```bash
# 1. Base + utilisateur (compte administrateur)
mysql -u root -p < sql/01_create_database_and_user.sql

# 2. Schéma, données et tests (utilisateur tifosi)
mysql -u tifosi -p tifosi < sql/02_schema.sql
mysql -u tifosi -p tifosi < sql/03_insert_data.sql
mysql -u tifosi -p tifosi -t < sql/04_test_queries.sql
```

> ⚠️ Le mot de passe de l'utilisateur `tifosi` est défini dans `sql/01_create_database_and_user.sql`
> (`Tifosi_2026!ChangeMe`). Changez-le avant toute utilisation réelle.

Tous les scripts sont **relançables** : ils suppriment puis recréent ce qu'ils construisent.

## Le projet en 8 étapes

Chaque étape correspond à un commit de l'historique (`git log`).

### Étape 1 — Analyse du brief : du MCD au MLD
Lecture du modèle conceptuel fourni et application des règles de passage :
les associations (1,1) deviennent des clés étrangères (`boisson.id_marque`, `menu.id_focaccia`),
les associations (x,n)–(x,n) deviennent des tables d'association (`comprend`, `contient`, `achete`).
Détail, schéma et anomalies des fichiers Excel : [`docs/01_analyse_MCD_MLD.md`](docs/01_analyse_MCD_MLD.md).

```
ingredient (#id_ingredient, nom)
marque     (#id_marque, nom)
focaccia   (#id_focaccia, nom, prix)
boisson    (#id_boisson, nom, =>id_marque)
client     (#id_client, nom, email, code_postal)
menu       (#id_menu, nom, prix, =>id_focaccia)
comprend   (#=>id_focaccia, #=>id_ingredient, quantite)
contient   (#=>id_menu, #=>id_boisson)
achete     (#=>id_client, #=>id_menu, #date_achat)
```

### Étape 2 — Création de la base et de l'utilisateur
Base `tifosi` en `utf8mb4` (accents, « œ »…). Utilisateur `tifosi` limité à `localhost`,
avec tous les droits **sur la base `tifosi` uniquement** (principe du moindre privilège).

### Étape 3 — Schéma : tables indépendantes
`ingredient`, `marque`, `focaccia`, `client` : clés primaires `AUTO_INCREMENT`,
champs obligatoires (`NOT NULL`), noms et emails uniques (`UNIQUE`),
prix strictement positif et format d'email/code postal contrôlés (`CHECK`).

### Étape 4 — Schéma : clés étrangères et tables d'association
`boisson`, `menu`, `comprend`, `contient`, `achete`, en moteur InnoDB.
Les clés étrangères empêchent les références orphelines. Choix des actions :
- `ON DELETE RESTRICT` sur les référentiels (impossible de supprimer une marque ou un ingrédient encore utilisé) ;
- `ON DELETE CASCADE` sur les compositions (supprimer une focaccia supprime sa recette) ;
- `achete` garde l'historique : `date_achat` fait partie de la clé.

### Étape 5 — Insertion des données de référence
25 ingrédients, 4 marques, 12 boissons (marque convertie en `id_marque`), 8 focaccias.
Données nettoyées (espace en trop dans « Eau de source »).

### Étape 6 — Composition des focaccias (`comprend`)
Les recettes, écrites en texte libre dans `focaccia.xlsx`, sont éclatées en **70 lignes**.
Quantité par défaut de chaque ingrédient, sauf quantité précisée entre parenthèses
(ex. Tradizione : champignon 80 g, olives 10 g ; Américaine : pomme de terre 40 g).
« Chèvre » et « œuf » sont rattachés aux ingrédients « Chevre » et « Oeuf ».

### Étape 7 — Requêtes de test
Les 10 requêtes du brief, chacune documentée : but, code, résultat attendu, résultat obtenu, écarts.

| # | Requête | Résultat obtenu |
|---|---|---|
| 1 | Focaccias par ordre alphabétique | 8 lignes, de Américaine à Tradizione |
| 2 | Nombre total d'ingrédients | 25 |
| 3 | Prix moyen des focaccias | 10,38 € |
| 4 | Boissons et leur marque, triées | 12 lignes |
| 5 | Ingrédients de la Raclaccia | 7 ingrédients |
| 6 | Nombre d'ingrédients par focaccia | de 7 (Raclaccia, Emmentalaccia) à 12 (Paysanne) |
| 7 | Focaccia avec le plus d'ingrédients | Paysanne (12) |
| 8 | Focaccias avec de l'ail | Gorgonzollaccia, Mozaccia, Paysanne, Raclaccia |
| 9 | Ingrédients inutilisés | Salami, Tomate cerise |
| 10 | Focaccias sans champignons | Américaine, Hawaienne |

**Aucun écart** entre les résultats attendus (calculés à la main depuis les fichiers Excel)
et les résultats obtenus.

### Étape 8 — Vérification de la sécurité et documentation
Les contraintes ont été testées en tentant des opérations interdites ; toutes sont refusées :

| Test | Erreur renvoyée |
|---|---|
| Focaccia avec un prix négatif | `CONSTRAINT ck_focaccia_prix failed` |
| Boisson avec une marque inexistante (`id_marque = 99`) | `foreign key constraint fails` (1452) |
| Ingrédient en double (`'Ail'`) | `Duplicate entry 'Ail' for key 'uq_ingredient_nom'` (1062) |
| Suppression d'un ingrédient utilisé (`'Ail'`) | `Cannot delete or update a parent row` (1451) |

Les tables `client`, `menu`, `contient` et `achete` sont créées mais restent vides :
le brief ne fournit pas de données pour elles.
