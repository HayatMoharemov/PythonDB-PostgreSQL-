CREATE OR REPLACE FUNCTION fn_full_name(
	first_name VARCHAR(50),
	last_name VARCHAR(50)
) RETURNS VARCHAR(101)
AS
$$
BEGIN
	RETURN INITCAP(LOWER(first_name)) || ' ' || INITCAP(LOWER(last_name));
END;
$$
LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_calculate_future_value(
	initial_sum DECIMAL,
	yearly_interest_rate DECIMAL,
	number_of_years INT
) RETURNS DECIMAL
AS
$$
BEGIN
	RETURN TRUNC(
	initial_sum * POWER((1 + yearly_interest_rate), number_of_years), 4
	);
END;
$$
LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_is_word_comprised(
	set_of_letters VARCHAR(50),
	word VARCHAR(50)

) RETURNS BOOLEAN
AS
$$
DECLARE
	i INT;
	letter CHAR(1);
BEGIN
	FOR i IN 1..LENGTH(word) LOOP
		letter := SUBSTRING(LOWER(word),i, 1);

		IF POSITION(letter IN LOWER(set_of_letters)) = 0 THEN
			RETURN FALSE;
		END IF;

	END LOOP;

	RETURN TRUE;
END;
$$
LANGUAGE plpgsql;

SELECT fn_is_word_comprised('ois tmiah%f', 'Sofia')

CREATE OR REPLACE FUNCTION fn_is_game_over(
	is_game_over BOOLEAN
) RETURNS TABLE(
	name VARCHAR(50),
	game_type_id INT,
	is_finished BOOLEAN
)
AS
$$
BEGIN
	RETURN QUERY
	SELECT
		g.name,
		g.game_type_id,
		g.is_finished
	FROM
		games AS g
	WHERE
		g.is_finished = is_game_over;
END;
$$
LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION fn_difficulty_level(
	level INT
) RETURNS VARCHAR
AS
$$
DECLARE
	difficulty_level VARCHAR;
BEGIN
	IF (level <= 40) THEN
		difficulty_level := 'Normal Difficulty';
	ELSIF (level > 60) THEN
		difficulty_level := 'Hell Difficulty';
	ELSE
		difficulty_level := 'Nightmare Difficulty';
	END IF;

	RETURN difficulty_level;
END;
$$
LANGUAGE plpgsql;

SELECT
	user_id,
	level,
	cash,
	fn_difficulty_level(level)
FROM
	users_games
ORDER BY
	user_id ASC;


CREATE OR REPLACE FUNCTION fn_cash_in_users_games(
	game_name VARCHAR(50)
)
RETURNS TABLE (
	total_cash NUMERIC
)
AS
$$
BEGIN
	RETURN QUERY
	WITH
		ranked_game_rows
	AS (
		SELECT
			cash,
			ROW_NUMBER() OVER (ORDER BY cash DESC)
		FROM
			games AS g
		JOIN
			users_games AS u
		ON
			u.game_id = g.id
		WHERE
			g.name = game_name
	)

	SELECT
		ROUND(SUM(cash), 2) AS total_cash
	FROM
		ranked_game_rows
	WHERE
		row_number % 2 <> 0;
END;
$$
LANGUAGE plpgsql;


SELECT * FROM fn_cash_in_users_games('Love in a mist');


CREATE OR REPLACE PROCEDURE sp_retrieving_holders_with_balance_higher_than(
	searched_balance NUMERIC
)
AS
$$
DECLARE
	holder_info RECORD;
BEGIN
	FOR holder_info IN
		SELECT
			first_name || ' ' || last_name AS full_name,
			SUM(balance) AS total_balance
		FROM
			account_holders AS ah
		JOIN
			accounts AS a
		ON
			a.account_holder_id = ah.id
		GROUP BY
			full_name
		HAVING
			SUM(a.balance) > searched_balance
		ORDER BY
			full_name
	LOOP
		RAISE NOTICE '% - %', holder_info.full_name, holder_info.total_balance;
	END LOOP;
END;
$$
LANGUAGE plpgsql;

CALL sp_retrieving_holders_with_balance_higher_than(200000);


CREATE OR REPLACE PROCEDURE sp_deposit_money(
	account_id INT,
	money_amount NUMERIC(4)
)
AS
$$
BEGIN
	UPDATE
		accounts
	SET
		balance = balance + money_amount
	WHERE
		id = account_id;
END;
$$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE sp_deposit_money(
	account_id INT,
	money_amount NUMERIC(4)
)
AS
$$
BEGIN
	UPDATE
		accounts
	SET
		balance = balance + money_amount
	WHERE
		id = account_id;
END;
$$
LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE sp_withdraw_money(
	account_id INT,
	money_amount NUMERIC(4)
)
AS
$$
DECLARE
	current_balance NUMERIC;
BEGIN
	current_balance := (SELECT balance FROM accounts WHERE id = account_id);
	IF current_balance - money_amount < 0 THEN
		RAISE NOTICE 'Insufficient balance to withdraw %', money_amount;
	ELSE
		UPDATE
		accounts
	SET
		balance = balance - money_amount
	WHERE
		id = account_id;
	END IF;
END;
$$
LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE sp_transfer_money(
	sender_id INT,
	receiver_id INT,
	amount NUMERIC(4)
)
AS
$$
DECLARE
	current_balance NUMERIC;
BEGIN
	SELECT balance INTO current_balance FROM accounts WHERE id = sender_id;

	IF current_balance - amount >= 0 THEN
		CALL sp_withdraw_money(sender_id, amount);
		CALL sp_deposit_money(receiver_id, amount);
	END IF;
END;
$$
LANGUAGE plpgsql;

CALL sp_transfer_money(1,2,200);
SELECT  * FROM accounts WHERE id = 1 OR id = 2;

DROP PROCEDURE sp_retrieving_holders_with_balance_higher_than;


CREATE TABLE IF NOT EXISTS logs(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	account_id INT,
	old_sum NUMERIC,
	new_sum NUMERIC
);

CREATE OR REPLACE FUNCTION trigger_fn_insert_new_entry_into_logs(
)
RETURNS TRIGGER AS
$$
BEGIN
	INSERT INTO
		logs(account_id, old_sum, new_sum)
	VALUES
		(OLD.id, OLD.balance, NEW.balance);
	RETURN NEW;
END;
$$
LANGUAGE plpgsql;

CREATE TRIGGER
	tr_account_balance_change
AFTER UPDATE OF balance ON accounts
FOR EACH ROW
WHEN
	(NEW.balance <> OLD.balance)
EXECUTE FUNCTION trigger_fn_insert_new_entry_into_logs();

CREATE TABLE notification_emails(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	recipient_id INT,
	subject VARCHAR,
	body TEXT
);

CREATE OR REPLACE FUNCTION trigger_fn_send_email_on_balance_change()
RETURNS TRIGGER AS
$$
BEGIN
	INSERT INTO
		notification_emails(recipient_id, subject, body)
	VALUES
		(
			NEW.account_id,
			'Balance change for account: ' || NEW.account_id,
			'On' || DATE(NOW) || 'your balance was changed from ' || NEW.old_sum || ' to ' || NEW.new_sum ||'.'
		);
	RETURN NEW;
END;
$$
LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER
	tr_send_email_on_balance_change
AFTER UPDATE ON
	logs
FOR EACH ROW
EXECUTE FUNCTION trigger_fn_send_email_on_balance_change();

UPDATE
	logs
SET
	old_sum = old_sum - 10;

SELECT * from notification_emails