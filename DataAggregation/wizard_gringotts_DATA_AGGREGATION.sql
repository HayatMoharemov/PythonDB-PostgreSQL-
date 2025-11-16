SELECT
	COUNT(*)
FROM
	wizard_deposits;

SELECT
	SUM(deposit_amount)
FROM
	wizard_deposits;

SELECT
	TRUNC(AVG(magic_wand_size), 3)
FROM
	wizard_deposits;

SELECT
	MIN(deposit_charge)
FROM
	wizard_deposits;

SELECT
	MAX(age)
FROM
	wizard_deposits;

SELECT
	deposit_group,
	SUM(deposit_interest) AS deposit_interest
FROM
	wizard_deposits
GROUP BY
	deposit_group
ORDER BY
	SUM(deposit_interest) DESC;

SELECT
	magic_wand_creator,
	MIN(magic_wand_size) AS minimum_wand_size
FROM
	wizard_deposits
GROUP BY
	magic_wand_creator
ORDER BY
	minimum_wand_size ASC
LIMIT 5;

SELECT
	deposit_group,
	is_deposit_expired,
	FLOOR(AVG(deposit_interest)) AS deposit_interest
FROM
	wizard_deposits
WHERE
	deposit_start_date > '1985-01-01'
GROUP BY
	deposit_group,
	is_deposit_expired
ORDER BY
	deposit_group DESC,
	is_deposit_expired ASC;

SELECT
	last_name,
	COUNT(notes) AS notes_with_dumbledore
FROM
	wizard_deposits
WHERE
	notes LIKE '%Dumbledore%'
GROUP BY
	last_name;

CREATE VIEW
	view_wizard_deposits_with_expiration_date_before_1983_08_17
AS
SELECT
	CONCAT_WS(' ',first_name,last_name) AS wizard_name,
	deposit_start_date AS start_date,
	deposit_expiration_date AS expiration_date,
	deposit_amount AS amount
FROM
	wizard_deposits
WHERE
	deposit_expiration_date <= '1983-08-17'
GROUP BY
	wizard_name,
	start_date,
	expiration_date,
	amount
ORDER BY
	expiration_date ASC;

SELECT
	magic_wand_creator,
	MAX(deposit_amount) AS max_deposit_amount
FROM
	wizard_deposits
GROUP BY
	magic_wand_creator
HAVING
	MAX(deposit_amount) < 20000
		OR
	MAX(deposit_amount) > 40000
ORDER BY
	max_deposit_amount DESC
LIMIT 3;

SELECT
	CASE
		WHEN age BETWEEN 0 and 10 THEN '[0-10]'
		WHEN age BETWEEN 11 and 20 THEN '[11-20]'
		WHEN age BETWEEN 21 and 30 THEN '[21-30]'
		WHEN age BETWEEN 31 and 40 THEN '[31-40]'
		WHEN age BETWEEN 41 and 50 THEN '[41-50]'
		WHEN age BETWEEN 51 and 60 THEN '[51-60]'
		ELSE '[61+]'
	END AS age_group,
	COUNT(*)
FROM
	wizard_deposits
GROUP BY
	age_group
ORDER BY
	age_group ASC;


	