# 🍽️ Yalla Eats — Base de données PostgreSQL

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![CLI](https://img.shields.io/badge/Client-psql-336791)
![Statut](https://img.shields.io/badge/Statut-Termin%C3%A9-success)

## 📌 Présentation du projet

**Yalla Eats** est une jeune start-up de livraison de repas fonctionnant par sélection de restaurant : l'utilisateur choisit d'abord un restaurant, puis compose sa commande parmi les plats proposés (*Tajine, Pizza, Street food, Healthy, Dessert, etc.*).

Dans ce projet Back-End, l'objectif est de **modéliser, créer, peupler et interroger** la base de données relationnelle des restaurants et de leurs plats à l'aide de **PostgreSQL 16** exécuté dans **Docker**, en utilisant exclusivement le terminal (`psql`) pour toute manipulation.

---

## 🛠️ Stack & Contraintes techniques

- **SGBD** : PostgreSQL 16 (conteneur Docker `postgres` via `docker-compose.yml`)
- **Interface CLI** : `psql` depuis le terminal (aucune GUI utilisée pour créer/modifier les données)
- **Visualisation (optionnelle)** : pgAdmin uniquement en lecture/visualisation
- **Conventions SQL** :
  - Mots-clés SQL en `MAJUSCULES`
  - Noms de tables et de colonnes en `snake_case`
  - Commentaire SQL explicatif avant chaque requête
  - Vérification par `SELECT` avant chaque `UPDATE` et `DELETE`

---

## 📂 Structure du dépôt

```text
yalla-eats/
├── docker-compose.yml      # Configuration du conteneur PostgreSQL 16
├── schema.sql              # Création de la base yalla_eats et des tables (DDL)
├── seed.sql                # Jeu de données de test (5+ restaurants, 20+ plats)
├── crud.sql                # Opérations INSERT, UPDATE, DELETE (avec SELECT de vérification)
├── queries.sql             # Requêtes d'exploration (Niveaux 1 à 5)
├── bonus_jointures.sql     # Requêtes bonus avec jointures (INNER / LEFT JOIN)
├── screenshots/            # Captures d'écran (ERD, \d, résultats psql)
└── README.md               # Documentation complète du projet
```

---

## 🗄️ Modélisation des données (MCD / MLD / ERD)

### Règles de gestion
- Un **restaurant** propose **plusieurs plats** (`0,N`).
- Un **plat** appartient à **un seul restaurant** (`1,1`).
- La relation entre `restaurants` et `plats` est donc de type **1:N** (One-to-Many).
- La suppression d'un restaurant entraîne la suppression automatique de ses plats (`ON DELETE CASCADE`).

### Diagramme ERD (Modèle principal 1:N)

```mermaid
erDiagram
    RESTAURANTS ||--o{ PLATS : propose

    RESTAURANTS {
        int id PK "Auto-généré"
        varchar nom "NOT NULL"
        varchar pseudo_gerant "NOT NULL"
        varchar type_cuisine "CHECK (marocaine, italienne, streetfood, healthy, dessert)"
        boolean ouvert "DEFAULT true"
        date date_inscription "DEFAULT CURRENT_DATE"
    }

    PLATS {
        int id PK "Auto-généré"
        varchar nom "NOT NULL"
        varchar categorie "NOT NULL"
        numeric prix "NOT NULL, CHECK (prix > 0)"
        int temps_preparation "NOT NULL, CHECK (temps_preparation > 0)"
        int calories "NULL (facultatif)"
        int nombre_commandes "DEFAULT 0, CHECK (>= 0)"
        date date_ajout "DEFAULT CURRENT_DATE"
        int restaurant_id FK "NOT NULL, ON DELETE CASCADE"
    }
```

### Description des tables & choix techniques

#### Table `restaurants`
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | `SERIAL` / `INTEGER` | `PRIMARY KEY` | Identifiant unique auto-généré |
| `nom` | `VARCHAR(100)` | `NOT NULL` | Nom du restaurant |
| `pseudo_gerant` | `VARCHAR(60)` | `NOT NULL` | Pseudonyme du gérant |
| `type_cuisine` | `VARCHAR(30)` | `NOT NULL`, `CHECK` | `marocaine`, `italienne`, `streetfood`, `healthy` ou `dessert` |
| `ouvert` | `BOOLEAN` | `NOT NULL DEFAULT true` | Statut d'ouverture du restaurant |
| `date_inscription` | `DATE` | `NOT NULL DEFAULT CURRENT_DATE` | Date d'inscription |

#### Table `plats`
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | `SERIAL` / `INTEGER` | `PRIMARY KEY` | Identifiant unique auto-généré |
| `nom` | `VARCHAR(100)` | `NOT NULL` | Nom du plat |
| `categorie` | `VARCHAR(50)` | `NOT NULL` | Ex. Tajine, Couscous, Pastilla, Pizza, Burger, Salade, Dessert, Boisson… |
| `prix` | `NUMERIC(8,2)` | `NOT NULL`, `CHECK (prix > 0)` | Prix en DH (exactitude décimale garantie, contrairement à `FLOAT`) |
| `temps_preparation` | `INTEGER` | `NOT NULL`, `CHECK (temps_preparation > 0)` | Temps estimé en minutes |
| `calories` | `INTEGER` | `NULL`, `CHECK (calories > 0)` | Apport calorique facultatif |
| `nombre_commandes` | `INTEGER` | `NOT NULL DEFAULT 0`, `CHECK (nombre_commandes >= 0)` | Nombre total de commandes (jamais négatif) |
| `date_ajout` | `DATE` | `NOT NULL DEFAULT CURRENT_DATE` | Date d'ajout au catalogue |
| `restaurant_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY ... ON DELETE CASCADE` | Référence vers `restaurants(id)` |

> **Note sur les choix de conception** :
> - `NUMERIC(8,2)` est utilisé pour `prix` afin d'éviter les erreurs d'arrondi des types flottants sur les valeurs monétaires.
> - Les contraintes `CHECK` protègent l'intégrité métier directement au niveau du SGBD (prix et temps strictement positifs, compteur de commandes positif ou nul, types de cuisine autorisés).
> - `ON DELETE CASCADE` évite la présence de plats orphelins si un restaurant est supprimé.

---

## ⭐ Bonus : Modélisation avancée (Relation N:M)

Dans le modèle initial (`1:N`), si deux restaurants proposent exactement le même plat (ex. *Tajine Poulet Citron*), il faut dupliquer la ligne dans `plats`.

Pour permettre à **un plat d'être proposé par plusieurs restaurants** (et à un restaurant de proposer plusieurs plats), on fait évoluer la relation vers du **N:M** (Many-to-Many) en introduisant une **table d'association (pivot)** `restaurant_plats` :

```mermaid
erDiagram
    RESTAURANTS ||--o{ RESTAURANT_PLATS : propose
    PLATS ||--o{ RESTAURANT_PLATS : figure_dans

    RESTAURANTS {
        int id PK
        varchar nom
        varchar pseudo_gerant
        varchar type_cuisine
        boolean ouvert
        date date_inscription
    }

    PLATS {
        int id PK
        varchar nom
        varchar categorie
        int calories
    }

    RESTAURANT_PLATS {
        int restaurant_id PK, FK
        int plat_id PK, FK
        numeric prix "Prix spécifique au restaurant"
        int temps_preparation "Temps propre au restaurant"
        int nombre_commandes "DEFAULT 0"
        date date_ajout "DEFAULT CURRENT_DATE"
        boolean disponible "DEFAULT true"
    }
```

### Explication de cette modélisation
- **Suppression de `restaurant_id` dans `plats`** : la table `plats` devient un catalogue générique et normalisé (sans doublons de noms ou de catégories).
- **Création de la table pivot `restaurant_plats`** : sa clé primaire composite `(restaurant_id, plat_id)` garantit qu'un même plat ne soit pas ajouté deux fois au même restaurant.
- **Portage des attributs propres à la relation** : le `prix`, le `temps_preparation`, le `nombre_commandes`, la `date_ajout` et la disponibilité peuvent varier d'un restaurant à l'autre pour un même plat — ils appartiennent donc logiquement à `restaurant_plats`, ce qui respecte la **3e forme normale (3FN)** et limite la redondance.

---

## 🚀 Installation & Commandes Docker / PostgreSQL

### 1. Cloner le dépôt
```bash
git clone [https://github.com/](https://github.com/)<votre-utilisateur>/yalla-eats.git
cd yalla-eats
```

### 2. Lancer PostgreSQL avec Docker Compose
```bash
# Démarrer le conteneur en arrière-plan
docker compose up -d

# Vérifier l'état du conteneur
docker compose ps
```

### 3. Se connecter à PostgreSQL via `psql`
```bash
# Remplacer "postgres" par l'utilisateur défini dans votre docker-compose.yml si besoin
docker compose exec postgres psql -U postgres
```

> Une fois la base `yalla_eats` créée, vous pouvez vous y connecter directement :
> ```bash
> docker compose exec postgres psql -U postgres -d yalla_eats
> ```

### 4. Commandes `psql` utiles
```sql
\l                  -- Lister toutes les bases de données
\c yalla_eats       -- Se connecter à la base yalla_eats
\dt                 -- Lister les tables de la base courante
\d restaurants      -- Afficher la structure de la table restaurants
\d plats            -- Afficher la structure de la table plats
\i chemin/fichier   -- Exécuter un script SQL depuis psql
\q                  -- Quitter psql
```

---

## ▶️ Ordre d'exécution des scripts SQL

Les scripts doivent être exécutés strictement dans cet ordre :

| Ordre | Fichier | Rôle |
| :---: | :--- | :--- |
| 1 | `schema.sql` | Création de la base `yalla_eats` et des tables avec leurs contraintes |
| 2 | `seed.sql` | Insertion des données (≥ 5 restaurants dont 1 fermé et 1 sans plat, ≥ 20 plats) |
| 3 | `crud.sql` | Opérations `INSERT`, `UPDATE` et `DELETE` avec `SELECT` de vérification |
| 4 | `queries.sql` | Requêtes d'exploration (Niveaux 1 à 5) |
| 5 | `bonus_jointures.sql` | Requêtes avancées avec jointures (`INNER JOIN`, `LEFT JOIN`) |

### Exécution depuis le terminal (Windows PowerShell / Git Bash / Linux)

```bash
# 1. Créer la base et le schéma
docker compose exec -T postgres psql -U postgres < schema.sql

# 2. Insérer les données initiales
docker compose exec -T postgres psql -U postgres -d yalla_eats < seed.sql

# 3. Exécuter les opérations CRUD
docker compose exec -T postgres psql -U postgres -d yalla_eats < crud.sql

# 4. Lancer les requêtes d'exploration (Niveaux 1 à 5)
docker compose exec -T postgres psql -U postgres -d yalla_eats < queries.sql

# 5. Lancer les jointures bonus
docker compose exec -T postgres psql -U postgres -d yalla_eats < bonus_jointures.sql
```

### 🔄 Test final de réinitialisation complète
Pour vérifier que l'ensemble du projet fonctionne de zéro sans aucune erreur :

```bash
# Supprimer la base existante (en terminant les connexions actives si besoin)
docker compose exec postgres psql -U postgres -c "DROP DATABASE IF EXISTS yalla_eats;"

# Relancer tous les scripts dans l'ordre
docker compose exec -T postgres psql -U postgres < schema.sql
docker compose exec -T postgres psql -U postgres -d yalla_eats < seed.sql
docker compose exec -T postgres psql -U postgres -d yalla_eats < crud.sql
docker compose exec -T postgres psql -U postgres -d yalla_eats < queries.sql
docker compose exec -T postgres psql -U postgres -d yalla_eats < bonus_jointures.sql
```

> Pour arrêter proprement l'environnement Docker :
> ```bash
> docker compose down
> ```

---

## 🔍 Contenu des scripts de requêtes

### `seed.sql` — Jeu de données
- Au moins **5 restaurants** répartis sur **3+ types de cuisine**, incluant :
  - un restaurant fermé (`ouvert = false`),
  - un restaurant sans aucun plat.
- Au moins **20 plats** couvrant **5+ catégories**, avec des prix variés et des dates d'ajout réparties sur plusieurs mois.

### `crud.sql` — Manipulation des données
- `INSERT` : ajout d'un nouveau plat à un restaurant existant.
- `SELECT` puis `UPDATE` : incrémentation de `+1` sur `nombre_commandes` d'un plat ciblé.
- `SELECT` puis `DELETE` : suppression d'un plat de la carte.

### `queries.sql` — Exploration de la carte
- **Niveau 1 — Lire** : lecture complète, projection de colonnes, catégories uniques (`DISTINCT`).
- **Niveau 2 — Filtrer** : conditions `WHERE`, plages (`BETWEEN`), recherche partielle (`ILIKE`/`LIKE`), listes (`IN`), filtres combinés (`AND`).
- **Niveau 3 — Trier et limiter** : `ORDER BY` (ASC/DESC, multi-colonnes) et `LIMIT`.
- **Niveau 4 — Calculer** : fonctions d'agrégation (`COUNT`, `AVG` + `ROUND`, `MIN`, `MAX`, `SUM`) et conversion du temps en heures.
- **Niveau 5 — Regrouper** : `GROUP BY` et filtrage de groupes avec `HAVING`.

### `bonus_jointures.sql` — Jointures
- Plats associés au nom et type de cuisine de leur restaurant (`INNER JOIN`).
- Prix moyen des plats par restaurant.
- Restaurants ne proposant aucun plat (`LEFT JOIN` + `IS NULL`).
- Nombre de plats par type de cuisine.

---

## 📸 Captures d'écran

| Étape | Capture |
| :--- | :--- |
| Modèle ERD (1:N) | `![ERD principal](screenshots/erd_1n.png)` |
| Structure des tables (`\d restaurants` et `\d plats`) | `![Structure des tables](screenshots/describe_tables.png)` |
| Insertion des données (`seed.sql`) | `![Données seed](screenshots/seed_results.png)` |
| Opérations CRUD (`crud.sql`) | `![Opérations CRUD](screenshots/crud_results.png)` |
| Requêtes SQL (`queries.sql`) | `![Requêtes d'exploration](screenshots/queries_results.png)` |
| Jointures bonus (`bonus_jointures.sql`) | `![Bonus jointures](screenshots/bonus_jointures.png)` |

---

## 👤 Auteur & Contexte

- **Développeur** : `<Votre Nom>`
- **Formation** : Brief individuel Back-End SQL / PostgreSQL (`14/12/2026` – `18/12/2026`)
- **Dépôt GitHub** : `https://github.com/<votre-utilisateur>/yalla-eats`
