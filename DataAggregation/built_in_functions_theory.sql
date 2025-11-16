SELECT
	title
FROM
	books
WHERE
	title LIKE '%The%'
ORDER BY id ASC;

SELECT
	title
FROM
	books
WHERE substring(title, 1, 3) = 'The';

SELECT
	replace(title, 'The', '***')
FROM
	books
WHERE
	title LIKE '%The%';

SELECT
	id,
	side * height / 2 AS area
FROM triangles
ORDER BY id ASC;


SELECT
	title,
	TRUNC(cost, 3) AS modified_price
FROM
	books
ORDER BY id ASC;

SELECT
	first_name,
	last_name,
	EXTRACT('year' FROM born) AS "year"
FROM
	authors;

SELECT
	CONCAT(first_name,' ', last_name) as full_name,
	AGE(died, born) as life_span
FROM
	authors;

SELECT
	last_name AS "Last Name",
	TO_CHAR(born, 'DD (Dy) Mon YYYY') AS "Date of Birth"
FROM
	authors;

SELECT
	title
FROM
	books
WHERE
	title LIKE '%Harry Potter%'
ORDER BY id ASC;

