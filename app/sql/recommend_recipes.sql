
WITH selected_ingredients AS (
    SELECT DISTINCT UNNEST(
        CAST(:ingredient_ids AS BIGINT[])
    ) AS ingredient_id
),

-- Step 1: Identify recipes containing selected ingredients
candidate_recipes AS (
    SELECT DISTINCT recipe_id
    FROM recipe_ingredient
    WHERE ingredient_id = ANY(
        CAST(:ingredient_ids AS BIGINT[])
    )
),

-- Step 2: Process ingredients only for candidate recipes
recipe_matches AS (
    SELECT
        r.recipe_id,
        r.recipe_title,
        i.ingredient_id,
        i.canonical_name,
        stats.idf_weight,

        CASE
            WHEN si.ingredient_id IS NOT NULL
            THEN TRUE
            ELSE FALSE
        END AS is_matched

    FROM candidate_recipes cr

    JOIN recipes r
        ON cr.recipe_id = r.recipe_id

    JOIN recipe_ingredient ri
        ON r.recipe_id = ri.recipe_id

    JOIN ingredients i
        ON ri.ingredient_id = i.ingredient_id

    JOIN ingredient_statistics stats
        ON i.ingredient_id = stats.ingredient_id

    LEFT JOIN selected_ingredients si
        ON i.ingredient_id = si.ingredient_id
),

-- Step 3: Calculate recommendation statistics
recipe_summary AS (
    SELECT
        recipe_id,
        recipe_title AS recipe_name,

        COUNT(*) AS total_ingredients,

        COUNT(*) FILTER (
            WHERE is_matched = TRUE
        ) AS matched_count,

        COUNT(*) FILTER (
            WHERE is_matched = FALSE
        ) AS missing_count,

        ROUND(
            100.0 * COUNT(*) FILTER (
                WHERE is_matched = TRUE
            ) / NULLIF(COUNT(*), 0),
            2
        ) AS match_percentage,

        SUM(idf_weight) FILTER (
            WHERE is_matched = TRUE
        ) AS matched_weight,

        SUM(idf_weight) AS total_weight,

        ROUND(
            100.0 *
            COALESCE(
                SUM(idf_weight) FILTER (
                    WHERE is_matched = TRUE
                ),
                0
            )
            / NULLIF(SUM(idf_weight), 0),
            2
        ) AS weighted_match_percentage,

        COALESCE(
            ARRAY_AGG(canonical_name ORDER BY canonical_name)
            FILTER (WHERE is_matched = TRUE),
            ARRAY[]::TEXT[]
        ) AS matched_ingredients,

        COALESCE(
            ARRAY_AGG(canonical_name ORDER BY canonical_name)
            FILTER (WHERE is_matched = FALSE),
            ARRAY[]::TEXT[]
        ) AS missing_ingredients,

        BOOL_AND(is_matched) AS can_make_now

    FROM recipe_matches

    GROUP BY recipe_id, recipe_title

    HAVING COUNT(*) FILTER (
        WHERE is_matched = TRUE
    ) > 0
)

-- Step 4: Rank and paginate
SELECT
    *,
    COUNT(*) OVER() AS total

FROM recipe_summary

ORDER BY
    weighted_match_percentage DESC,
    missing_count ASC,
    recipe_name ASC,
    recipe_id ASC

LIMIT :page_size
OFFSET :offset;
