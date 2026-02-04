
--------------------------------------------------
-- Q1: Top 3 relevant locations per energy type
--------------------------------------------------
SELECT
    energy_type,
    location,
    total_mwh
FROM (
    SELECT
        energy_type.name       AS energy_type,
        location.site_name     AS location,
        SUM(plant_generation.mwh_generated) AS total_mwh,
        ROW_NUMBER() OVER (
            PARTITION BY energy_type.energy_type_id
            ORDER BY SUM(plant_generation.mwh_generated) DESC
        ) AS rn
    FROM plant_generation
    JOIN plant       ON plant_generation.plant_id = plant.plant_id
    JOIN energy_type ON plant.energy_type_id = energy_type.energy_type_id
    JOIN location    ON plant.location_id = location.location_id
    GROUP BY
        energy_type.energy_type_id,
        energy_type.name,
        location.location_id,
        location.site_name
) t
WHERE rn <= 3
ORDER BY energy_type, total_mwh DESC;


--------------------------------------------------
-- Q2: Percentage of energy generated per energy type
--------------------------------------------------
SELECT
    energy_type,
    total_mwh,
    ROUND(total_mwh * 100.0 / total_all, 2) AS percentage_share
FROM (
    SELECT
        energy_type.name AS energy_type,
        SUM(plant_generation.mwh_generated) AS total_mwh,
        SUM(SUM(plant_generation.mwh_generated)) OVER () AS total_all
    FROM plant_generation
    JOIN plant       ON plant_generation.plant_id = plant.plant_id
    JOIN energy_type ON plant.energy_type_id = energy_type.energy_type_id
    GROUP BY energy_type.name
) x
ORDER BY total_mwh DESC;


--------------------------------------------------
-- Q3: Plant with the least human maintenance
--------------------------------------------------
SELECT
    plant,
    total_maintenance_hours
FROM (
    SELECT
        plant.name AS plant,
        SUM(plant_generation.maintenance_hours) AS total_maintenance_hours,
        ROW_NUMBER() OVER (
            ORDER BY SUM(plant_generation.maintenance_hours) ASC
        ) AS rn
    FROM plant_generation
    JOIN plant ON plant_generation.plant_id = plant.plant_id
    GROUP BY plant.plant_id, plant.name
) t
WHERE rn = 1;


--------------------------------------------------
-- Q4: Monthly energy generated in 2024 (for the graph)
--------------------------------------------------
SELECT
    year,
    month,
    total_mwh
FROM (
    SELECT
        YEAR(reading_date)  AS year,
        MONTH(reading_date) AS month,
        SUM(mwh_generated)  AS total_mwh
    FROM plant_generation
    WHERE YEAR(reading_date) = 2024
    GROUP BY YEAR(reading_date), MONTH(reading_date)
) t
ORDER BY month;


--------------------------------------------------
-- Q5 (extra): Customer who bought the most MWh in 2024 ( to add average price and the total amount)
--------------------------------------------------
SELECT
    customer,
    total_mwh_sold,
    average_price,
    total_amount
FROM (
    SELECT
        customer.name AS customer, 
        SUM(invoice_line.mwh_sold) AS total_mwh_sold,
        AVG(invoice_line.price) AS average_price ,
        SUM(invoice.total_amount) AS total_amount,
        ROW_NUMBER() OVER (
            ORDER BY SUM(invoice_line.mwh_sold) DESC
        ) AS rn
    FROM invoice_line
    JOIN invoice   ON invoice_line.invoice_id = invoice.invoice_id
    JOIN customer  ON invoice.customer_id = customer.customer_id
    WHERE invoice.invoice_year = 2024
    GROUP BY customer.customer_id, customer.name 
) t
WHERE rn = 1;

