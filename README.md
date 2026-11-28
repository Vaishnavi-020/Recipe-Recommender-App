# Recipe Recommendation System

An ingredient-based recipe recommendation system that recommends relevant recipes based on the ingredients available to a user. Unlike traditional ingredient-matching systems, it uses Inverse Document Frequency (IDF) based weighted scoring to prioritize distinctive ingredients and reduce the influence of commonly occurring ingredients.

Built using FastAPI, PostgreSQL, SQLAlchemy, Pandas and Docker, the project focuses on efficient database-driven recommendations, ingredient normalization, search functionality and backend scalability.

---

## Features

- **Ingredient-Based Recommendations:** Recommends recipes based on ingredients selected by the user.
- **IDF-Based Weighted Ranking:** Assigns higher importance to distinctive ingredients and lower importance to frequently occurring ingredients.
- **Ingredient Normalization:** Maps different ingredient names and aliases to a common canonical ingredient.
- **Intelligent Ingredient Search:** Supports exact canonical name matching, alias matching and partial name matching.
- **Candidate Recipe Filtering:** Restricts recommendation calculations to relevant candidate recipes instead of processing the entire recipe collection.
- **Materialized Views:** Precomputes ingredient statistics and IDF weights to avoid redundant calculations during API requests.
- **Missing Ingredient Identification:** Identifies available and missing ingredients for recommended recipes.
- **Pagination:** Provides paginated recommendation results for efficient data retrieval.
- **Automated Testing:** Uses Pytest and an isolated PostgreSQL test database.
- **Docker Support:** Containerized backend for consistent execution across environments.
- **Interactive API Documentation:** Automatically generated Swagger UI and ReDoc documentation.

---

## Tech Stack

| Technology | Purpose |
|------------|---------|
| Python | Core programming language |
| FastAPI | REST API development |
| PostgreSQL | Relational database |
| SQLAlchemy | ORM and database interaction |
| Pydantic | Request and response validation |
| Pandas | Data cleaning and preprocessing |
| SQL | Recommendation engine and ranking |
| Pytest | Automated testing |
| Docker | Application containerization |
| Uvicorn | ASGI server |
| Git & GitHub | Version control |

---

## Recommendation Workflow

1. The user searches for available ingredients.
2. The ingredient search service resolves ingredient names and aliases into canonical ingredient IDs.
3. The selected ingredient IDs are submitted to the recommendation API.
4. Relevant candidate recipes are retrieved from the database.
5. Available ingredients are matched against the ingredients required by each candidate recipe.
6. Precomputed IDF weights are retrieved from the ingredient statistics materialized view.
7. Recipes are evaluated using ingredient matching and weighted relevance scores.
8. Recipes are ranked and returned with pagination.

---

## Recommendation Algorithm

Traditional ingredient-based recommendation systems assign equal importance to every ingredient.

However, ingredients such as salt, onion and oil occur in many recipes and are less useful for identifying a specific dish. Ingredients such as bread, paneer or mushrooms may provide more meaningful signals.

This system addresses the problem using IDF-based ingredient weighting.

### 1. Document Frequency (DF)

Document Frequency represents the number of recipes containing a particular ingredient.

```text
DF(i) = Number of recipes containing ingredient i
```

### 2. Inverse Document Frequency (IDF)

IDF assigns higher importance to ingredients that occur in fewer recipes.

A common smoothed IDF formulation is:

```text
IDF(i) = ln((N + 1) / (DF(i) + 1)) + 1
```

Where:

- N = Total number of recipes
- DF(i) = Number of recipes containing ingredient i
- IDF(i) = Importance weight of ingredient i

Frequently occurring ingredients receive lower weights, while distinctive ingredients receive higher weights.

### 3. Ingredient Match Percentage

```text
Match Percentage =
    (Matched Ingredients / Total Required Ingredients) × 100
```

### 4. Weighted Match Percentage

```text
Weighted Match Percentage =
    (Sum of Matched Ingredient Weights /
     Sum of Required Ingredient Weights) × 100
```

Weighted matching helps distinguish between recipes that have similar ingredient match counts but different ingredient relevance.

### Example

Consider a user having the following ingredients:

```text
Onion, Tomato, Paneer
```

| Ingredient | Illustrative IDF Weight |
|------------|-------------------------|
| Onion | 1.2 |
| Tomato | 1.4 |
| Paneer | 4.5 |
| Salt | 1.0 |

Matching paneer contributes more to the recommendation score than matching salt or onion.

This allows the system to prioritize recipes that better reflect the distinctive ingredients available to the user.

---

## Database Design

The database follows a normalized relational structure to reduce ingredient duplication and maintain data consistency.

### Core Database Entities

| Entity | Description |
|--------|-------------|
| Recipes | Stores recipe information, instructions and associated metadata |
| Ingredients | Stores unique canonical ingredient names |
| Alias Names | Maps alternative ingredient names to canonical ingredients |
| Recipe Ingredients | Establishes the many-to-many relationship between recipes and ingredients |
| Ingredient Statistics | Materialized view containing precomputed ingredient frequencies and IDF weights |

---

## Ingredient Normalization

Different recipes may refer to the same ingredient using different names, spellings or regional terminology.

For example:

| Alternative Name | Canonical Ingredient |
|------------------|----------------------|
| Besan | Gram Flour |
| Jeera | Cumin Seeds |
| Haldi | Turmeric |
| Elaichi | Cardamom |
| Dhania | Coriander |

The preprocessing pipeline resolves these variations into canonical ingredient representations.

This improves recommendation consistency and prevents equivalent ingredients from being incorrectly treated as unrelated ingredients.

---

## Data Preprocessing Pipeline

The raw recipe dataset is processed before being loaded into PostgreSQL.

The preprocessing workflow includes:

- Exploratory Data Analysis (EDA)
- Handling missing and duplicate values
- Text normalization
- Ingredient extraction
- Ingredient alias identification
- Ingredient attribute identification
- Canonical ingredient mapping
- Duplicate ingredient removal

---

## Database and Query Optimization

The recommendation engine performs ranking and aggregation directly within PostgreSQL rather than retrieving the entire recipe dataset into Python.

The following techniques are used:

- **Common Table Expressions (CTEs):** Organize complex recommendation queries into modular stages.
- **Candidate Filtering:** Reduces unnecessary recipe processing.
- **Materialized Views:** Stores precomputed ingredient statistics and IDF weights.
- **SQL Aggregations:** Calculates matched and missing ingredient counts within the database.
- **Window Functions:** Retrieves total result counts for pagination.
- **Database-Level Sorting:** Ranks recipes before returning the requested page.
- **Normalized Schema:** Reduces redundant ingredient storage.
- **Parameterized Queries:** Safely passes user-selected ingredient IDs to SQL queries.

These techniques reduce redundant computation and support efficient database-driven recommendations.

---

