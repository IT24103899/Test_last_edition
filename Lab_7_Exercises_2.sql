-- 1. Fix column sizes
ALTER TABLE MovieStar MODIFY name VARCHAR(30);
ALTER TABLE StarsIn MODIFY starname VARCHAR(30);

-- 2. Add rank column (safely)
SET @exist := (SELECT COUNT(*)
               FROM INFORMATION_SCHEMA.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE()
                 AND TABLE_NAME = 'MovieStar'
                 AND COLUMN_NAME = 'rank');
SET @sql := IF(@exist = 0,
               'ALTER TABLE MovieStar ADD COLUMN `rank` INT DEFAULT 0',
               'SELECT ''rank exists''');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 3. Drop and recreate procedure with correct size
DROP PROCEDURE IF EXISTS UpdateMovieStarRanks;

DELIMITER $$

CREATE PROCEDURE UpdateMovieStarRanks()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE star_name VARCHAR(30);  -- ✅ Now 30 chars
    DECLARE lead_count INT DEFAULT 0;

    DECLARE star_cursor CURSOR FOR SELECT name FROM MovieStar;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN star_cursor;
    read_loop: LOOP
        FETCH star_cursor INTO star_name;
        IF done THEN LEAVE read_loop; END IF;

        SELECT COUNT(*) INTO lead_count
        FROM StarsIn
        WHERE starname = star_name AND role = 'lead';

        UPDATE MovieStar SET `rank` = lead_count WHERE name = star_name;
    END LOOP;
    CLOSE star_cursor;
END$$

DELIMITER ;

-- 4. Trigger (no change needed if columns are fixed)
DROP TRIGGER IF EXISTS UpdateRankAfterNewRole;

DELIMITER $$

CREATE TRIGGER UpdateRankAfterNewRole
AFTER INSERT ON StarsIn
FOR EACH ROW
BEGIN
    IF NEW.role = 'lead' THEN
        UPDATE MovieStar
        SET `rank` = (SELECT COUNT(*) FROM StarsIn
                      WHERE starname = NEW.starname AND role = 'lead')
        WHERE name = NEW.starname;
    END IF;
END$$

DELIMITER ;


-- Initialize ranks
CALL UpdateMovieStarRanks();

-- Check ranks
SELECT name, `rank` FROM MovieStar;

-- Add a new lead role
INSERT INTO StarsIn VALUES ('Avengers', 2018, 'Tom Holland', 'lead');

-- Verify Tom Holland's rank increased
SELECT name, `rank` FROM MovieStar WHERE name = 'Tom Holland';