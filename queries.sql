Queries:

1. Which compositions use a give tuning system (join) 

SELECT `title`, `year_created`, `notes` AS tuning_system
FROM composition c 
JOIN composition_tuning ct  ON c.composition_id = ct.composition_id 
JOIN tuning_system ts  ON ct.tuning_id = ts.tuning_id
WHERE ts.tuning_id = 1;

2. Query: Browse compositions by composition type (join)

SELECT c.title, c.year_created, c.notes AS composition_type
FROM composition c 
JOIN composition_compositiontype cct ON c.composition_id = cct.composition_id
JOIN composition_type ct ON cct.composition_type_id = ct.composition_type_id 
WHERE ct.composition_type_id = 2;

3. Query: Which composers have worked with a given tuning system (join)

SELECT DISTINCT c2.first_name, c2.last_name, ts.description AS tuning_system
FROM composer c2 
JOIN composer_composition cc ON c2.composer_id = cc.composer_id
JOIN composition_tuning ct ON cc.composition_id = ct.composition_id 
JOIN tuning_system ts ON ct.tuning_id = ts.tuning_id 
WHERE ts.tuning_id = 4;

4. How many works by a specific composer are held in the archive (join)

SELECT c2.first_name, c2.last_name, COUNT(cc.composition_id) AS 
total_compositions
FROM composer c2
JOIN composer_composition cc ON c2.composer_id = cc.composer_id 
WHERE c2.composer_id = 1
GROUP BY c2.composer_id, c2.first_name, c2.last_name;

5. Retrieve compositions created within a certain date range (where)

SELECT title, year_created, notes
FROM composition
WHERE year_created BETWEEN 2008 AND 2015
ORDER BY year_created ASC;

6. Retrieve composers who have worked with multiple tuning systems (join, subquery)

SELECT c2.first_name, c2.last_name, COUNT(DISTINCT ct.tuning_id) AS 
tuning_systems_used
FROM composer c2
JOIN composer_composition cc ON c2.composer_id = cc.composer_id 
JOIN composition_tuning ct ON cc.composition_id = ct.composition_id
WHERE c2.composer_id IN (
SELECT cc2.composer_id
FROM composer_composition cc2 
JOIN composition_tuning ct2 ON cc2.composition_id = ct2.composition_id 
GROUP BY cc2.composer_id
HAVING COUNT(DISTINCT ct2.tuning_id) > 1
)
GROUP BY c2.composer_id, c2.first_name, c2.last_name;

7. List all recordings associated with a specific composition (left join)

SELECT c2.title, r.format, r.duration, r.recording_date, da.file_name AS 
artifact_file
FROM recording r
JOIN composition c2 ON r.composition_id = c2.composition_id 
LEFT JOIN digital_artifact da ON r.artifact_id = da.artifact_id 
WHERE r.composition_id = 6;

8. Add a new composer to the archive (insert)

INSERT INTO composer (first_name, last_name, nationality, birth_year)
VALUES ('Julius','Eastman','American', 1940);

9. Update current version of software (update)

UPDATE software 
SET current_version = '0.57', newest_release_date = '2025-01-01'
WHERE software_name = 'Pure Data';

10. Remove a recording (delete)

DELETE FROM recording
WHERE recording_id = 10

Note: these last two queries were made with help from Anthropic Claude. Ive included a full write up in my final project implementation submission.

11. Show composers catalog including their tuning systems (view)

CREATE VIEW composer_catalog AS
SELECT 
co.first_name,
co.last_name,
co.nationality,
c.title,
c.year_created,
ts.description AS tuning_system,
tf.family_name AS tuning_family
FROM composer co
JOIN composer_composition cc ON co.composer_id = cc.composer_id
JOIN composition c ON cc.composition_id = c.composition_id
JOIN composition_tuning ct ON c.composition_id = ct.composition_id
JOIN tuning_system ts ON ct.tuning_id = ts.tuning_id
JOIN tuning_family tf ON ts.tuning_family_id = tf.tuning_family_id;

SELECT * FROM composer_catalog WHERE last_name = 'Brinkmann';

12. Add a new composition and its associated digital artifact (transaction)

START TRANSACTION;
INSERT INTO composition (title, year_created, notes)
VALUES ('seq453b', 2021, 'Revised version with extended microtonal support');

INSERT INTO digital_artifact (composition_id, software_id, file_name, date_created, notes)
VALUES (LAST_INSERT_ID(), 1, 'seq453.pd', '2021-03-01', 'Revised sequencer patch');

COMMIT;

13. Automatically log the date when a digital artifact preservation status is updated (trigger)

CREATE TABLE IF NOT EXISTS preservation_log (
log_id INT NOT NULL AUTO_INCREMENT,
artifact_id INT NOT NULL,
changed_on DATETIME NOT NULL,
notes VARCHAR(500),
PRIMARY KEY (log_id)
);

DELIMITER //
CREATE TRIGGER log_preservation_update
AFTER UPDATE ON artifact_preservation 
FOR EACH ROW 
BEGIN 
	INSERT INTO preservation_log (artifact_id, changed_on, notes)
	VALUES (NEW.artifact_id, NOW(), CONCAT('Status updated to preservation_status_id: ', NEW.preservation_status_id));
END;
//

DELIMITER ;

UPDATE artifact_preservation
SET preservation_status_id = 4, status_date = '2025-05-01'
WHERE artifact_id = 6;

SELECT * FROM preservation_log;
