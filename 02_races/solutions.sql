-- Задача 1
WITH car_stats AS (
    SELECT
        c.name AS car_name,
        c.class AS car_class,
        AVG(r.position::numeric) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON r.car = c.name
    GROUP BY c.name, c.class
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY car_class
            ORDER BY average_position ASC, car_name ASC
        ) AS rn
    FROM car_stats
)
SELECT
    car_name,
    car_class,
    ROUND(average_position, 4) AS average_position,
    race_count
FROM ranked
WHERE rn = 1
ORDER BY average_position ASC, car_name ASC;


-- Задача 2
WITH car_stats AS (
    SELECT
        c.name AS car_name,
        c.class AS car_class,
        cl.country AS car_country,
        AVG(r.position::numeric) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Classes cl ON cl.class = c.class
    JOIN Results r ON r.car = c.name
    GROUP BY c.name, c.class, cl.country
)
SELECT
    car_name,
    car_class,
    ROUND(average_position, 4) AS average_position,
    race_count,
    car_country
FROM car_stats
ORDER BY average_position ASC, car_name ASC
LIMIT 1;


-- Задача 3
WITH car_stats AS (
    SELECT
        c.name AS car_name,
        c.class AS car_class,
        cl.country AS car_country,
        AVG(r.position::numeric) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Classes cl ON cl.class = c.class
    JOIN Results r ON r.car = c.name
    GROUP BY c.name, c.class, cl.country
),
class_stats AS (
    SELECT
        c.class AS car_class,
        cl.country AS car_country,
        AVG(r.position::numeric) AS class_average_position,
        COUNT(*) AS total_races
    FROM Cars c
    JOIN Classes cl ON cl.class = c.class
    JOIN Results r ON r.car = c.name
    GROUP BY c.class, cl.country
),
best_classes AS (
    SELECT car_class
    FROM class_stats
    WHERE class_average_position = (
        SELECT MIN(class_average_position)
        FROM class_stats
    )
)
SELECT
    cs.car_name,
    cs.car_class,
    ROUND(cs.average_position, 4) AS average_position,
    cs.race_count,
    cs.car_country,
    cls.total_races
FROM car_stats cs
JOIN class_stats cls ON cls.car_class = cs.car_class
JOIN best_classes bc ON bc.car_class = cs.car_class
ORDER BY cs.car_name ASC;


-- Задача 4
WITH car_stats AS (
    SELECT
        c.name AS car_name,
        c.class AS car_class,
        cl.country AS car_country,
        AVG(r.position::numeric) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Classes cl ON cl.class = c.class
    JOIN Results r ON r.car = c.name
    GROUP BY c.name, c.class, cl.country
),
class_avg AS (
    SELECT
        car_class,
        AVG(average_position) AS class_average_position,
        COUNT(*) AS cars_in_class
    FROM car_stats
    GROUP BY car_class
    HAVING COUNT(*) >= 2
)
SELECT
    cs.car_name,
    cs.car_class,
    ROUND(cs.average_position, 4) AS average_position,
    cs.race_count,
    cs.car_country
FROM car_stats cs
JOIN class_avg ca ON ca.car_class = cs.car_class
WHERE cs.average_position < ca.class_average_position
ORDER BY cs.car_class ASC, cs.average_position ASC, cs.car_name ASC;


-- Задача 5
WITH car_stats AS (
    SELECT
        c.name AS car_name,
        c.class AS car_class,
        cl.country AS car_country,
        AVG(r.position::numeric) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Classes cl ON cl.class = c.class
    JOIN Results r ON r.car = c.name
    GROUP BY c.name, c.class, cl.country
),
class_stats AS (
    SELECT
        car_class,
        MIN(car_country) AS car_country,
        SUM(race_count) AS total_races,
        COUNT(*) FILTER (WHERE average_position > 3.0) AS low_position_count
    FROM car_stats
    GROUP BY car_class
    HAVING COUNT(*) FILTER (WHERE average_position > 3.0) > 0
)
SELECT
    cs.car_name,
    cs.car_class,
    ROUND(cs.average_position, 4) AS average_position,
    cs.race_count,
    cls.car_country,
    cls.total_races,
    cls.low_position_count
FROM car_stats cs
JOIN class_stats cls ON cls.car_class = cs.car_class
WHERE cs.average_position > 3.0
ORDER BY cls.low_position_count DESC, cs.car_class ASC, cs.car_name ASC;
