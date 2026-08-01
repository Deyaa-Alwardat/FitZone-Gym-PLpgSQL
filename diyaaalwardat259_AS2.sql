--PL/pgSQL Programming
--FitZone Gym Management System — Follow-up Assignment
--======================================================
--Part A — PL/pgSQL Basics
--Phase 1: Blocks & Variables--
DO $$
DECLARE
    v_members_email members.email%TYPE;
    v_total_bookings INT;

BEGIN
    SELECT email
    INTO v_members_email
    FROM members
    ORDER BY member_id
    LIMIT 1;

    SELECT COUNT(*)
    INTO v_total_bookings
    FROM bookings
    WHERE member_id =
    (
        SELECT MIN(member_id)
        FROM members
    );

    RAISE NOTICE
    'Email: %, Bookings: %',
    v_members_email,
    v_total_bookings;

EXCEPTION

    WHEN OTHERS THEN
        RAISE NOTICE
        'Error occurred: %',
        SQLERRM;

END;

$$;
--3. Write a short note (2–3 sentences) on the difference between running this logic as a plain SQLSELECT versus as a PL/pgSQL block — what procedural capability did you gain?
--Running this logic as a plain SQL SELECT only retrieves data and cannot store values in variables or control the execution flow. 
--Using a PL/pgSQL block provides procedural capabilities such as declaring variables, storing query results using SELECT INTO, 
--handling exceptions, and printing custom messages using RAISE NOTICE.
--===========================================================================================

--======================================================
-- Phase 2: Control Flow & Loops
--======================================================

-- Q4
DO $$

DECLARE
    v_status members.status%TYPE;

BEGIN

    SELECT status
    INTO v_status
    FROM members
    WHERE member_id = 1;

    IF v_status = 'active' THEN
        RAISE NOTICE 'Member is active.';

    ELSIF v_status = 'inactive' THEN
        RAISE NOTICE 'Member is inactive.';

    ELSE
        RAISE NOTICE 'Unknown member status.';

    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Error: %', SQLERRM;

END;

$$;


--======================================================
-- Q5
--======================================================

DO $$

DECLARE
    class_record RECORD;

BEGIN

    FOR class_record IN
        SELECT name
        FROM classes
        WHERE category_id = 1

    LOOP

        RAISE NOTICE 'Class: %', class_record.name;

    END LOOP;

END;

$$;


--======================================================
-- Q6
--======================================================

DO $$

DECLARE
    session_ids INT[];
    i INT := 1;
    total_sessions INT := 0;

BEGIN

    SELECT ARRAY
    (
        SELECT session_id
        FROM sessions
        WHERE trainer_id = 2
    )
    INTO session_ids;

    WHILE i <= COALESCE(array_length(session_ids, 1), 0) LOOP

        total_sessions := total_sessions + 1;

        i := i + 1;

    END LOOP;

    RAISE NOTICE 'Trainer has led % sessions.', total_sessions;

END;

$$;
--==============================================================
--Phase 3: Functions
--Q7
CREATE OR REPLACE FUNCTION get_member_full_name(p_member_id INT)

RETURNS TEXT

LANGUAGE plpgsql

AS $$

DECLARE
    v_full_name TEXT;

BEGIN

    SELECT first_name || ' ' || last_name
    INTO v_full_name
    FROM members
    WHERE member_id = p_member_id;


    RETURN v_full_name;

END;
$$;
SELECT get_member_full_name(1);

--Q8
CREATE OR REPLACE FUNCTION get_average_rating_by_trainer(p_trainer_id INT)

RETURNS NUMERIC

LANGUAGE plpgsql

AS $$

DECLARE
v_average NUMERIC;

BEGIN

    SELECT AVG(b.rating)
    INTO v_average
    FROM bookings b
    JOIN sessions s
    ON b.session_id = s.session_id
    WHERE s.trainer_id = p_trainer_id;
	
    RETURN v_average;

END;
$$;
SELECT get_average_rating_by_trainer(2);
--Q9
CREATE OR REPLACE FUNCTION calculate_loyalty_points(p_member_id INT)

RETURNS INT

LANGUAGE plpgsql

AS $$

DECLARE
    v_points INT;

BEGIN

    SELECT COUNT(*)
    INTO v_points
    FROM bookings
    WHERE member_id = p_member_id
    AND rating = 5;


    RETURN v_points;

END;

$$
SELECT calculate_loyalty_points(2);

--Phase 4: Procedures
--Q10
CREATE OR REPLACE PROCEDURE add_new_booking(
    p_member_id INT,
    p_session_id INT
)

LANGUAGE plpgsql

AS $$

BEGIN

    INSERT INTO bookings
    (
        member_id,
        session_id,
        rating,
        commentt
    )

    VALUES
    (
        p_member_id,
        p_session_id,
        NULL,
        NULL
    );


    RAISE NOTICE 'Booking added successfully.';

END;

$$;
CALL add_new_booking(3,10);

--Q11
CREATE OR REPLACE PROCEDURE update_member_status(
    p_member_id INT,
    p_new_status VARCHAR
)

LANGUAGE plpgsql

AS $$

BEGIN

    UPDATE members

    SET status = p_new_status

    WHERE member_id = p_member_id;


    RAISE NOTICE 'Member status updated successfully.';

END;

$$;
CALL update_member_status(5,'inactive');

--Phase 5: Error Handling & RECORD Variables
--Q12
DO $$
DECLARE
 session_record RECORD;
BEGIN
FOR session_record IN
SELECT session_date, room, trainer_id
        FROM sessions
        WHERE class_id = 1
		LOOP

 RAISE NOTICE 
        'Date: %, Room: %, Trainer: %',
        session_record.session_date,
        session_record.room,
        session_record.trainer_id;

    END LOOP;

END;
$$;

--Q13
CREATE OR REPLACE PROCEDURE add_new_booking_safe(
    p_member_id INT,
    p_session_id INT
)

LANGUAGE plpgsql

AS $$

BEGIN

    BEGIN

        INSERT INTO bookings
        (
            member_id,
            session_id,
            rating,
            commentT
        )

        VALUES
        (
            p_member_id,
            p_session_id,
            NULL,
            NULL
        );


        RAISE NOTICE 'Booking added successfully.';


    EXCEPTION

        WHEN foreign_key_violation THEN

            RAISE NOTICE 
            'Error: Member or Session does not exist.';


        WHEN OTHERS THEN

            RAISE NOTICE
            'Unexpected error: %',
            SQLERRM;

    END;

END;

$$;
CALL add_new_booking_safe(1,5);
CALL add_new_booking_safe(1,9999);

--Phase 6: Practical Applications of PL/pgSQL
--Q14
CREATE OR REPLACE FUNCTION get_member_by_email(p_email VARCHAR)
RETURNS members
LANGUAGE plpgsql
AS $$
DECLARE
    v_member members;

BEGIN
    SELECT *
    INTO v_member
    FROM members
    WHERE email = p_email;
    IF NOT FOUND THEN
        RAISE NOTICE 'Member not found.';
    END IF;
    RETURN v_member;
END;
$$;
--Q15
CREATE OR REPLACE FUNCTION is_valid_rating(p_rating INT)

RETURNS BOOLEAN

LANGUAGE plpgsql

AS $$

BEGIN

    IF p_rating BETWEEN 1 AND 5 THEN

        RETURN TRUE;

    ELSE

        RETURN FALSE;

    END IF;

END;

$$;
SELECT is_valid_rating(4);
SELECT is_valid_rating(10);

--Q16
CREATE OR REPLACE PROCEDURE apply_loyalty_bonus()

LANGUAGE plpgsql

AS $$

DECLARE

    member_record RECORD;

BEGIN

    FOR member_record IN

        SELECT m.member_id
        FROM members m
        JOIN bookings b
        ON m.member_id = b.member_id
        GROUP BY m.member_id
        HAVING COUNT(*) > 3


    LOOP

        UPDATE members
       SET loyalty_points = loyalty_points + 1
        WHERE member_id = member_record.member_id;


    END LOOP;


END;

$$;
--Q17
CREATE OR REPLACE FUNCTION get_available_seats(p_session_id INT)

RETURNS INT

LANGUAGE plpgsql

AS $$

DECLARE

    room_capacity CONSTANT INT := 15;
    booked_seats INT;

BEGIN

    SELECT COUNT(*)
    INTO booked_seats
    FROM bookings
    WHERE session_id = p_session_id;
    RETURN room_capacity - booked_seats;

END;
$$;
SELECT get_available_seats(10);
--============================================================
--Phase 7: Named Exception Handling
--18
DO $$

BEGIN

    BEGIN

        INSERT INTO trainers
        (
            first_name,
            last_name,
            email,
            phone,
            years_experience
        )

        VALUES
        (
            'Test',
            'Trainer',
            'ahmad@gmail.com',  
            '0799999999',
            5
        );

    EXCEPTION

        WHEN unique_violation THEN

            RAISE NOTICE
            'Trainer email already exists.';

    END;

END;

$$;
--19
DO $$

BEGIN

    BEGIN

        INSERT INTO bookings
        (
            member_id,
            session_id,
            rating,
            commentt
        )

        VALUES
        (
            1,
            0,
            NULL,
            NULL
        );

    EXCEPTION

        WHEN foreign_key_violation THEN

            RAISE NOTICE
            'Session does not exist.';

    END;

END;

$$;
--=========================================================
--Phase 8: Additional PL/pgSQL Practice
  DO $$

DECLARE

    v_total_members INT;

BEGIN

    SELECT COUNT(*)
    INTO v_total_members
    FROM members;

    RAISE NOTICE
    'Total Members: %',
    v_total_members;

END;

$$;
-- ============================================================
-- Phase 9: Triggers — Validation & Business Rules
-- ============================================================
-- A) Validation Trigger
-- Step 1: Create Trigger Function

CREATE OR REPLACE FUNCTION validate_booking_rating()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN

    -- Check rating value before insert/update
    IF NEW.rating IS NOT NULL 
       AND (NEW.rating < 1 OR NEW.rating > 5)
    THEN

        RAISE EXCEPTION
        'Rating must be between 1 and 5';

    END IF;
    RETURN NEW;

END;

$$;
-- Step 2: Attach Trigger to bookings table

CREATE TRIGGER trg_validate_booking_rating
BEFORE INSERT OR UPDATE
ON bookings
FOR EACH ROW
EXECUTE FUNCTION validate_booking_rating();



-- Test Validation Trigger
-- This should fail because rating = 9 is invalid
--INSERT INTO bookings
--( member_id, session_id,rating,commentt)
--VALUES(1,3,9, 'Invalid rating test');



-- ============================================================
-- B) Business Rule Trigger
-- Rule:
-- Prevent updating rating after it has already been submitted.
-- A member can rate only once.
-- ============================================================


-- Step 1: Create Trigger Function
CREATE OR REPLACE FUNCTION prevent_rating_update()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$

BEGIN


    -- If the old rating already exists
    -- and the new rating is different,
    -- block the update.

    IF OLD.rating IS NOT NULL
       AND NEW.rating IS DISTINCT FROM OLD.rating
    THEN

        RAISE EXCEPTION
        'Rating cannot be updated after submission.';

    END IF;
    RETURN NEW;
END;
$$;



-- Step 2: Create Trigger
CREATE TRIGGER trg_prevent_rating_update
BEFORE UPDATE
ON bookings
FOR EACH ROW
EXECUTE FUNCTION prevent_rating_update();



-- ============================================================
-- Testing Business Rule Trigger
-- ============================================================
-- Example:
-- Suppose booking_id = 1 already has rating = 4
SELECT booking_id, rating
FROM bookings
WHERE booking_id = 1;



-- This update should fail
-- because rating already exists
UPDATE bookings
SET rating = 5
WHERE booking_id = 1;

--======================================================
--Phase 10: Audit Logging
CREATE TABLE audit_log
(
    audit_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    operation_type VARCHAR(10),
    table_name VARCHAR(50),
    old_data JSONB,
    new_data JSONB,
    changed_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION log_booking_changes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_log
        (operation_type, table_name, new_data)
        VALUES
        ('INSERT', 'bookings', row_to_json(NEW)::JSONB);

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_log
        (operation_type, table_name, old_data, new_data)
        VALUES
        ('UPDATE',
         'bookings',
         row_to_json(OLD)::JSONB,
         row_to_json(NEW)::JSONB);
		 
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_log
        (operation_type, table_name, old_data)
        VALUES
        ('DELETE',
         'bookings',
         row_to_json(OLD)::JSONB);

    END IF;
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;
END;
$$;

CREATE TRIGGER trg_booking_audit
AFTER INSERT OR UPDATE OR DELETE
ON bookings
FOR EACH ROW
EXECUTE FUNCTION log_booking_changes();
--===========================================================
--Phase 11: Business Rules in the Database
CREATE OR REPLACE FUNCTION increase_loyalty_after_rating()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.rating IS NULL
       AND NEW.rating IS NOT NULL
    THEN
        UPDATE members
        SET loyalty_points = loyalty_points + 1
        WHERE member_id = NEW.member_id;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_increase_loyalty_after_rating
AFTER UPDATE OF rating
ON bookings
FOR EACH ROW
EXECUTE FUNCTION increase_loyalty_after_rating();
--Test member
SELECT member_id, loyalty_points
FROM members
WHERE member_id = 1;
--Test booking
SELECT booking_id, rating
FROM bookings
WHERE booking_id = 1;
--UPDATE bookings
UPDATE bookings
SET rating = 5
WHERE booking_id = 1;
--Test 
SELECT member_id, loyalty_points
FROM members
WHERE member_id = 1;