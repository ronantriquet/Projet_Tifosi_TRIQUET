# Étape 1 — Analyse du brief : du MCD au MLD

## 1. Le modèle conceptuel fourni (MCD)

Entités : `ingredient`, `focaccia`, `marque`, `boisson`, `menu`, `client`.

Associations et cardinalités :

| Association | Entité A (card.) | Entité B (card.) | Attribut porté |
|---|---|---|---|
| comprend | ingredient (0,n) | focaccia (1,n) | quantite |
| appartient | marque (0,n) | boisson (1,1) | — |
| est constitué | focaccia (0,n) | menu (1,1) | — |
| contient | menu (1,n) | boisson (0,n) | — |
| achete | client (0,n) | menu (0,n) | date_achat |

## 2. Règles de passage au modèle logique (MLD)

- **Chaque entité devient une table**, son identifiant devient la clé primaire.
- **Association avec une cardinalité (1,1)** → pas de table : la clé primaire de l'autre
  entité migre comme **clé étrangère** du côté (1,1).
  - `appartient` → `boisson.id_marque`
  - `est constitué` → `menu.id_focaccia`
- **Association (x,n)–(x,n)** → **table d'association** dont la clé primaire est composée
  des deux clés étrangères (+ ses attributs propres).
  - `comprend(id_focaccia, id_ingredient, quantite)`
  - `contient(id_menu, id_boisson)`
  - `achete(id_client, id_menu, date_achat)` — `date_achat` est ajoutée à la clé primaire
    pour qu'un client puisse acheter le même menu plusieurs fois (à des dates différentes).

## 3. Modèle logique de données (MLD)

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
`#` = clé primaire, `=>` = clé étrangère.

```mermaid
erDiagram
    MARQUE ||--o{ BOISSON : appartient
    FOCACCIA ||--o{ MENU : "est constitue"
    FOCACCIA ||--|{ COMPREND : contient
    INGREDIENT ||--o{ COMPREND : "entre dans"
    MENU ||--|{ CONTIENT : propose
    BOISSON ||--o{ CONTIENT : "fait partie"
    CLIENT ||--o{ ACHETE : effectue
    MENU ||--o{ ACHETE : "est achete"

    INGREDIENT {
        int id_ingredient PK
        varchar nom
    }
    MARQUE {
        int id_marque PK
        varchar nom
    }
    FOCACCIA {
        int id_focaccia PK
        varchar nom
        decimal prix
    }
    BOISSON {
        int id_boisson PK
        varchar nom
        int id_marque FK
    }
    CLIENT {
        int id_client PK
        varchar nom
        varchar email
        int code_postal
    }
    MENU {
        int id_menu PK
        varchar nom
        decimal prix
        int id_focaccia FK
    }
    COMPREND {
        int id_focaccia PK
        int id_ingredient PK
        int quantite
    }
    CONTIENT {
        int id_menu PK
        int id_boisson PK
    }
    ACHETE {
        int id_client PK
        int id_menu PK
        date date_achat PK
    }
```

## 4. Anomalies relevées dans les fichiers Excel fournis

| Fichier | Anomalie | Traitement |
|---|---|---|
| `focaccia.xlsx` | « Chèvre » et « œuf » écrits différemment de `ingredient.xlsx` (« Chevre », « Oeuf ») | rattachés aux ingrédients existants (id 8 et 14) |
| `focaccia.xlsx` | ingrédients en texte libre dans une seule cellule | éclatés en lignes de la table `comprend` |
| `focaccia.xlsx` | quantités spécifiques entre parenthèses (ex. `champignon(80)`) | prioritaires sur les quantités par défaut |
| MCD | l'entité est nommée « foccacia » (faute de frappe) | nom de table normalisé : `focaccia` |
| `boisson.xlsx` | « Eau de source » suivi d'un espace | espace supprimé |
| `boisson.xlsx` | la marque est donnée par son nom | convertie en `id_marque` |
| `ingredient.xlsx` | « Salami » et « Tomate cerise » ne sont utilisés par aucune focaccia | conservés (utile pour la requête 9) |
| tous | pas de données pour `client`, `menu`, `contient`, `achete` | tables créées, laissées vides (non demandé par le brief) |
