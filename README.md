# 🍲 Recipe Recommendation System

![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![SQLAlchemy](https://img.shields.io/badge/SQLAlchemy-D71F00?style=for-the-badge&logo=sqlalchemy&logoColor=white)

An ingredient-based recipe recommendation system that helps users discover recipes based on the ingredients available to them.

The system uses IDF-weighted ingredient matching, ingredient alias normalization, candidate recipe filtering, and precomputed ingredient statistics to provide relevant and explainable recipe recommendations.

The application is containerized using Docker and can be launched using Docker Compose without manually configuring the backend dependencies or PostgreSQL database.

---

## 📌 Project Overview

People often struggle to decide what to cook with the ingredients already available in their kitchens.

Traditional ingredient-based recommendation systems assign equal importance to every ingredient, which can result in irrelevant recommendations based on commonly available ingredients such as salt, onions, and tomatoes.

This project addresses these limitations through:

- Weighted ingredient matching instead of simple ingredient counting.
- Ingredient normalization to handle different names for the same ingredient.
- Candidate recipe filtering to narrow down the recommendation search space.
- Explainable recommendations showing matched and missing ingredients.
- Database-level computation for efficient recommendation retrieval.

The objective is to help users make better cooking decisions, utilize available ingredients, and potentially reduce food waste.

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


### Recommendation Pipeline

```mermaid
flowchart TD
    A[User Selects Ingredients]
    B[Ingredient Normalization]
    C[Canonical Ingredient IDs]
    D[Candidate Recipe Filtering]
    E[Retrieve Precomputed IDF Weights]
    F[Calculate Weighted Match Scores]
    G[Identify Matched and Missing Ingredients]
    H[Rank Recipes]
    I[Apply Pagination]
    J[Return Recommendations]

    A --> B --> C --> D --> E
    E --> F --> G --> H --> I --> J
```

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

## 🏗️ System Architecture

The application follows a client-server architecture with separate backend and database services.

```mermaid
flowchart TD
    A[Frontend - HTML CSS JavaScript]
    B[Swagger UI / API Client]

    subgraph Docker Compose
        C[FastAPI Backend Container]
        D[Ingredient Search Service]
        E[Recommendation Service]
        F[SQLAlchemy]
        G[PostgreSQL Container]
        H[(Persistent Database Volume)]

        C --> D
        C --> E
        D --> F
        E --> F
        F <-->|SQL Queries| G
        G --- H
    end

    A <-->|HTTP Requests / JSON| C
    B <-->|REST API| C
```

### Request Flow

1. The user searches and selects available ingredients.
2. The frontend sends selected ingredient IDs to the FastAPI backend.
3. The recommendation service executes SQL queries against PostgreSQL.
4. Precomputed ingredient weights are retrieved.
5. Candidate recipes are scored and ranked.
6. Paginated recommendations are returned as JSON.
7. The frontend displays recipe compatibility and missing ingredients.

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


## 🐳 Run Using Docker (Recommended)

The application is available as pre-built Docker images on Docker Hub.

Docker Compose manages the backend and database services, allowing users to run the application without manually installing Python dependencies or configuring PostgreSQL.

### Prerequisites

- Docker Desktop or Docker Engine.
- Docker Compose.
- Git.

### Docker Hub Images

| Service | Docker Hub Repository | Version |
|---------|-----------------------|---------|
| FastAPI Backend | [recipe-recommendation](https://hub.docker.com/repository/docker/vaishnavi0020/recipe-recommendation) | 1.0 |
| PostgreSQL Database | [recipe_data](https://hub.docker.com/repository/docker/vaishnavi0020/recipe_data) | 1.0 |

### Step 1: Clone the Repository

```bash
git clone https://github.com/Vaishnavi-020/Recipe-Recommender-App.git
```

```bash
cd Recipe-Recommender-App
```

### Step 2: Pull the Docker Images

```bash
docker compose -f docker_compose.yaml pull
```

### Step 3: Start the Application

```bash
docker compose -f docker_compose.yaml up -d
```

Docker Compose manages:

- Backend and database container creation.
- Container networking.
- Database environment configuration.
- Persistent database storage.
- Database initialization.
- Service startup dependencies.

### Step 4: Verify Running Containers

```bash
docker ps
```

### Step 5: Access the Application

| Service | URL |
|---------|-----|
| Backend API | http://localhost:8000 |
| Swagger UI | http://localhost:8000/docs |
| ReDoc | http://localhost:8000/redoc |

Swagger UI can be used to interact with and test the available API endpoints.

### Docker Architecture

```mermaid
flowchart TD
    A[Docker Hub]
    A -->|Pull Backend Image| B[FastAPI Container]
    A -->|Pull Database Image| C[PostgreSQL Container]

    subgraph Docker Compose
        B <-->|Internal Docker Network| C
        C --- D[(Persistent Volume)]
    end

    E[Browser / API Client] <-->|Port 8000| B
```

### Useful Docker Commands

View running services:

```bash
docker compose ps
```

View application logs:

```bash
docker compose logs -f
```

Restart services:

```bash
docker compose restart
```

Stop the application:

```bash
docker compose down
```

Reset the application database:

```bash
docker compose down -v
docker compose up -d
```

> Warning: The `-v` option removes Compose-managed named volumes and permanently deletes the database data stored in those volumes.

---


## 💻 Manual Installation

Alternatively, the application can be configured and executed without Docker.

### Prerequisites

- Python
- PostgreSQL
- Git
- pip

### Step 1: Clone the Repository

```bash
git clone https://github.com/Vaishnavi-020/Recipe-Recommender-App.git
cd Recipe-Recommender-App
```

### Step 2: Create a Virtual Environment

```bash
python -m venv venv
```

Activate the virtual environment.

Windows PowerShell:

```powershell
.\venv\Scripts\Activate.ps1
```

Linux/macOS:

```bash
source venv/bin/activate
```

### Step 3: Install Dependencies

```bash
pip install -r requirements.txt
```

### Step 4: Create a PostgreSQL Database

```sql
CREATE DATABASE recipe_demo;
```

### Step 5: Configure Environment Variables

Create a `.env` file in the project root directory.

```env
DATABASE_URL=postgresql+psycopg://postgres:YOUR_PASSWORD@localhost:5432/recipe_demo
```

Replace `YOUR_PASSWORD` with your local PostgreSQL password.

Do not commit the `.env` file or database credentials to GitHub.

### Step 6: Initialize the Database

Restore the provided demo SQL dump using PostgreSQL's command-line utility.

```bash
psql -U postgres -h localhost -d recipe_demo -f path/to/recipe_demo.sql
```

Replace the SQL file path with the actual location of the demo SQL dump in the repository.

Ensure that the database contains the required tables, demo records, and the `ingredient_statistics` materialized view before starting the backend.

### Step 7: Start the Backend

```bash
uvicorn app.main:app --reload
```

### Step 8: Access API Documentation

Open:

```text
http://127.0.0.1:8000/docs
```

---

## 🔌 API Endpoints

The application provides REST APIs for ingredient searching and recipe recommendations.

### Ingredient Search API

Search ingredients using canonical names and alternative ingredient names.

Features:

- Exact canonical name matching.
- Exact alias matching.
- Partial ingredient name matching.
- Limited search results.

Example search terms:

```text
tomato
potato
onion
besan
```

### Recipe Recommendation API

Returns ranked recipe recommendations based on selected ingredient IDs.

**Method:** POST

**Request Body:**

```json
{
    "ingredient_ids": [1, 2, 3]
}
```

**Pagination Parameters:**

| Parameter | Description | Default |
|-----------|-------------|---------|
| page | Current page number | 1 |
| page_size | Number of recipes per page | 10 |

**Illustrative Recipe Result:**

```json
{
    "recipe_id": 1,
    "recipe_name": "Tomato Onion Curry",
    "match_percentage": 78.50,
    "matched_ingredients": [
        "Tomato",
        "Onion"
    ],
    "missing_ingredients": [
        "Turmeric",
        "Salt"
    ],
    "matched_count": 2,
    "missing_count": 2,
    "total_ingredients": 4,
    "can_make_now": false
}
```

The example above demonstrates the response structure. Actual recipe names, ingredient IDs, and match scores depend on the dataset and selected ingredients.

### Interactive API Documentation

FastAPI automatically generates interactive API documentation.

- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

Refer to Swagger UI for the complete endpoint paths, request schemas, response schemas, and available parameters.

---

## 📊 Dataset and Licensing

### Original Dataset

The original dataset used during development and experimentation was obtained from Kaggle.

Dataset: [Cleaned Indian Recipes Dataset](https://www.kaggle.com/datasets/sooryaprakash12/cleaned-indian-recipes-dataset)

The dataset was processed to prepare it for ingredient-based recipe recommendation.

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

### Demo Dataset

Due to unclear licensing information associated with the original third-party dataset, the distributable version of the application uses a separate demo dataset.

The demo dataset follows the same database structure and supports the same recommendation workflow.

This allows users to evaluate the application's functionality without redistributing the original dataset.

Recommendation diversity and dataset coverage may be limited in the demo version.

---


## 🚀 Future Improvements

- Signup and Login with JWT
- Like/dislike and saved recipes, stored per user
- protected endpoints and tests for auth
- Keep per user preference score
- RAG chatbot
- Implement Redis-based caching.
- Expand automated test coverage.
- Add CI/CD pipelines using GitHub Actions.
- Deploy the application to a cloud platform.
- Improve frontend responsiveness and user experience.

---

## 👩‍💻 Author

**Vaishnavi**

- GitHub: [Vaishnavi-020](## 🚀 Future Improvements

- Introduce ingredient substitution recommendations.
- Add ingredient category-based matching.
- Implement configurable weights for essential and optional ingredients.
- Add dietary preference and allergy-based filtering.
- Introduce recipe recommendation quality evaluation metrics.
- Compare weighted recommendations against baseline ingredient-count matching.
- Benchmark database query performance.
- Implement Redis-based caching.
- Expand automated test coverage.
- Add CI/CD pipelines using GitHub Actions.
- Deploy the application to a cloud platform.
- Improve frontend responsiveness and user experience.

---

## 👩‍💻 Author

**Vaishnavi**

- GitHub: [Vaishnavi-020](https://github.com/Vaishnavi-020)
- Docker Hub: [vaishnavi0020](https://hub.docker.com/u/vaishnavi0020)
- Linkedin: [Vaishnavi-Sinha] (https://www.linkedin.com/in/vaishnavi-sinha-v2005/)

---

If you find this project useful, consider giving the repository a ⭐.