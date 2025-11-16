CREATE TABLE mountains(
		id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY NOT NULL,
		name VARCHAR(50)
);

CREATE TABLE peaks(
		id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY NOT NULL,
		name VARCHAR(50),
		mountain_id INT,
		CONSTRAINT fk_peaks_mountains
			FOREIGN KEY(mountain_id)
				REFERENCES mountains(id)
);
--- NOT SO CLEAN VARIANT
SELECT
	driver_id,
	vehicle_type,
	CONCAT_WS(' ',first_name, last_name) AS driver_name
FROM vehicles AS v
	JOIN campers AS c
		ON v.driver_id = c.id
;
--- THE SAME BUT WITH ALIASes ON ATTRIBUTES
SELECT
	v.driver_id,
	v.vehicle_type,
	CONCAT_WS(' ',c.first_name, c.last_name) AS driver_name
FROM vehicles AS v
	JOIN campers AS c
		ON v.driver_id = c.id
;


SELECT
	r.start_point,
	r.end_point,
	r.leader_id,
	CONCAT_WS(' ', c.first_name, c.last_name) AS leader_name
FROM routes AS r
	JOIN campers AS c
		ON r.leader_id = c.id
;

ALTER TABLE peaks
DROP CONSTRAINT fk_peaks_mountains;

ALTER TABLE peaks
CONSTRAINT fk_peaks_mountains
			FOREIGN KEY(mountain_id)
				REFERENCES mountains(id) ON DELETE CASCADE;

--- POSLEDNA ZADACHKA 4.

CREATE TABLE mountains(
		id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
		name VARCHAR(50)
);
CREATE TABLE peaks(
		id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
		name VARCHAR(50),
		mountain_id INT,
		CONSTRAINT fk_mountain_id
			FOREIGN KEY(mountain_id)
				REFERENCES mountains(id)
					ON DELETE CASCADE
);