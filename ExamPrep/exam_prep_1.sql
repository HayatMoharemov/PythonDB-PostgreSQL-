CREATE TABLE countries(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	name VARCHAR(40) NOT NULL,
	continent VARCHAR(40) NOT NULL,
	currency VARCHAR(5),
	UNIQUE(name)
);

CREATE TABLE categories(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	name VARCHAR(50) NOT NULL,
	UNIQUE(name)
);

CREATE TABLE actors(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	first_name VARCHAR(50) NOT NULL,
	last_name VARCHAR(50) NOT NULL,
	birthdate DATE NOT NULL,
	height INT,
	awards INT NOT NULL DEFAULT 0,
	country_id INT NOT NULL REFERENCES countries(id) ON DELETE CASCADE ON UPDATE CASCADE,

	CONSTRAINT chk_awards_is_positive
	CHECK (awards >= 0)
);

CREATE TABLE productions_info(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	rating DECIMAL(4,2) NOT NULL,
	duration INT NOT NULL,
	budget DECIMAL(10,2),
	release_date DATE NOT NULL,
	has_subtitles BOOLEAN DEFAULT FALSE NOT NULL,
	synopsis TEXT,

	CONSTRAINT chk_duration_is_positive
	CHECK (duration > 0)
);

CREATE TABLE productions(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	title VARCHAR(70) NOT NULL,
	country_id INT NOT NULL REFERENCES countries(id) ON DELETE CASCADE ON UPDATE CASCADE,
	production_info_id INT NOT NULL REFERENCES productions_info(id) ON DELETE CASCADE ON UPDATE CASCADE,
	UNIQUE(title, production_info_id)
);

CREATE TABLE productions_actors(
	production_id INT NOT NULL REFERENCES productions(id) ON DELETE CASCADE ON UPDATE CASCADE,
	actor_id INT NOT NULL REFERENCES actors(id) ON DELETE CASCADE ON UPDATE CASCADE,
	PRIMARY KEY (production_id, actor_id)
);

CREATE TABLE categories_productions(
	category_id INT NOT NULL REFERENCES categories(id) ON DELETE CASCADE ON UPDATE CASCADE,
	production_id INT NOT NULL REFERENCES productions(id) ON DELETE CASCADE ON UPDATE CASCADE,
	PRIMARY KEY (category_id, production_id)
);


__________________________________________________________________________________________________


---Increase the production's duration for productions with no synopsis and the following ids (productions_info table):
---•	If the id is less than 15 - increase the productions' duration by 15 minutes.
---•	If the id is equal to or greater than 20 - increase the productions' duration by 20 minutes.
---•	Otherwise, do not change it.

UPDATE
	productions_info
SET
	duration = CASE
		WHEN id < 15 THEN duration + 15
		WHEN id >=20 THEN duration + 20
		ELSE duration
	END
WHERE
	synopsis IS NULL;

__________________________________________________________________________________________________

---As you may recall, during our initial work, data was inserted and updated. Now, there is a need to remove certain records from the database.
---Delete all countries that don't have associated actors or productions.

DELETE FROM countries
WHERE
	id NOT IN (SELECT country_id FROM actors)
		AND
	id NOT IN (SELECT country_id FROM productions)
;

__________________________________________________________________________________________________
---Extract from the database info about the countries in South America with currencies that start with the letter 'P' or the letter 'U'.
---Sort the results by currency in descending order and then by id ascending.
---Required Columns
---•	id
---•	name
---•	continent
---•	currency

SELECT
	id,
	name,
	continent,
	currency
FROM
	countries
WHERE
	continent = 'South America'
		AND
	(currency LIKE 'P%' OR currency LIKE 'U%')
ORDER BY
	currency DESC,
	id ASC;

__________________________________________________________________________________________________
---Extract information about productions (id, title, duration, budget, and release_date).
---Filter productions that have been released in 2023 and 2024 year and have a budget greater than 1500000.00.
---Format the release date as 'MM-YY' and round the budget value to the first decimal place.
---Order the results by budget ascending, then by duration descending, and finally by production id ascending.
---Display the first 3 results.

SELECT
	p.id,
	p.title,
	pi.duration,
	ROUND(pi.budget, 1) AS budget,
	TO_CHAR(pi.release_date, 'MM-YY') AS release_date
FROM
	productions AS p
JOIN
	productions_info AS pi
ON
	 p.production_info_id = pi.id
WHERE
	EXTRACT(YEAR FROM pi.release_date) IN (2023, 2024)
		AND
	pi.budget > 1500000.00
ORDER BY
	pi.budget ASC,
	pi.duration DESC,
	p.id ASC
LIMIT 3;

__________________________________________________________________________________________________
---Some actors can apply for the casting of a new production. You must search for them and prepare their application data.
---Write a query that returns the full name, email, and awards of all actors not participating in any productions.
---Construct their email using the first letter of their first name (lower case), the last two letters of their last name followed by the number of characters of the last name, and the domain "@sm-cast.com".
---Order by awards in descending order then by id ascending.

SELECT
	CONCAT(first_name, ' ', last_name) AS full_name,
	CONCAT(LOWER(SUBSTRING(first_name, 1, 1)), RIGHT(last_name, 2),LENGTH(last_name),'@sm-cast.com'),
	awards
FROM
	actors
WHERE
	id NOT IN (SELECT actor_id FROM productions_actors)
ORDER BY
	awards DESC,
	id ASC;
__________________________________________________________________________________________________
---The international festival is coming soon. You need to help the jury nominate the countries suitable to host the event.
---Extract from the database the name of a country, the number of productions associated with it, and the average production budget per country.
---Display zeros when there are no related data for average budgets.
---Filter only those countries that have at least one production.
---Order the results by number of productions descending and then by country name ascending.

SELECT
	c.name AS country_name,
	COUNT(p.title) AS productions_count,
	COALESCE(AVG(budget), 0) AS avg_budget
FROM
	countries AS c
JOIN
	productions AS p
ON
	c.id = p.country_id
JOIN
	productions_info AS pi
ON
	p.production_info_id = pi.id
GROUP BY
	c.name
HAVING
	COUNT(p.title) > 0
ORDER BY
	productions_count DESC,
	c.name ASC;

__________________________________________________________________________________________________
---Extract production information from the database, including the title, rating, subtitles, and the count of participating actors for each production.
--- the rating as follows:
---•	If the rating is equal to or less than 3.50, display "poor"
---•	If the rating is above 3.50 and less than or equal to 8.00, display "good"
---•	If the rating is above 8.00, display "excellent"
---If the production has subtitles, display "Bulgarian", otherwise "N/A".
---Order the results by rating ascending (classified value), then by the count of participating actors descending, and finally by title ascending.

SELECT
    p.title,
    CASE
        WHEN pi.rating <= 3.5 THEN 'poor'
        WHEN pi.rating > 3.5 AND pi.rating <= 8.0 THEN 'good'
        ELSE 'excellent'
    END AS rating_category,
    CASE
        WHEN pi.has_subtitles THEN 'Bulgarian'
        ELSE 'N/A'
    END AS subtitles,
    COUNT(pa.actor_id) AS actors_count
FROM
	productions_info AS pi
JOIN
    productions AS p
ON
	pi.id = p.production_info_id
LEFT JOIN
    productions_actors AS pa
ON
	p.id = pa.production_id
GROUP BY
    p.title,
    rating_category,
    subtitles
ORDER BY
    rating_category ASC,
    actors_count DESC,
    p.title ASC;

__________________________________________________________________________________________________