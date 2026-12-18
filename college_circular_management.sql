CREATE DATABASE IF NOT EXISTS college_circular_db;
USE college_circular_db;
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS student_circular_status;
DROP TABLE IF EXISTS attachment;
DROP TABLE IF EXISTS circular_target;
DROP TABLE IF EXISTS student_contact_number;
DROP TABLE IF EXISTS circular;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS section;
DROP TABLE IF EXISTS academic_year;
DROP TABLE IF EXISTS branch;
DROP TABLE IF EXISTS `user`;
SET FOREIGN_KEY_CHECKS = 1;
CREATE TABLE `user` (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('ADMIN','STUDENT') NOT NULL,
    status ENUM('PENDING','ACTIVE') NOT NULL DEFAULT 'PENDING'
) ENGINE=InnoDB;
CREATE TABLE branch (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;
CREATE TABLE academic_year (
    year_id INT AUTO_INCREMENT PRIMARY KEY,
    year_name VARCHAR(50) NOT NULL,
    branch_id INT NOT NULL,
    CONSTRAINT uq_year_branch UNIQUE (branch_id, year_name),
    CONSTRAINT fk_year_branch FOREIGN KEY (branch_id)
        REFERENCES branch(branch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE section (
    section_id INT AUTO_INCREMENT PRIMARY KEY,
    section_name VARCHAR(20) NOT NULL,
    year_id INT NOT NULL,
    CONSTRAINT uq_section_year UNIQUE (year_id, section_name),
    CONSTRAINT fk_section_year FOREIGN KEY (year_id)
        REFERENCES academic_year(year_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE student (
student_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    roll_no VARCHAR(30) NOT NULL,
    section_id INT NOT NULL,
    -- Phase 2's optional 1:1 User-Student relationship was drawn but its FK
    -- was omitted from the Phase 2 table list. Nullable UNIQUE FK implements it.
    user_id INT NULL UNIQUE,
    CONSTRAINT uq_student_roll_section UNIQUE (roll_no, section_id),
    CONSTRAINT fk_student_section FOREIGN KEY (section_id)
        REFERENCES section(section_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_student_user FOREIGN KEY (user_id)
        REFERENCES `user`(user_id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;
CREATE TABLE student_contact_number (
    contact_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    contact_number VARCHAR(25) NOT NULL,
    CONSTRAINT uq_student_contact UNIQUE (student_id, contact_number),
    CONSTRAINT fk_contact_student FOREIGN KEY (student_id)
        REFERENCES student(student_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE circular (
    circular_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by INT NOT NULL,
    CONSTRAINT fk_circular_creator FOREIGN KEY (created_by)
        REFERENCES `user`(user_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE circular_target (
    target_id INT AUTO_INCREMENT PRIMARY KEY,
    circular_id INT NOT NULL,
    scope_type ENUM('GLOBAL','BRANCH','ACADEMIC_YEAR','SECTION') NOT NULL,
    branch_id INT NULL,
    year_id INT NULL,
    section_id INT NULL,
    CONSTRAINT fk_target_circular FOREIGN KEY (circular_id)
        REFERENCES circular(circular_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_target_branch FOREIGN KEY (branch_id)
        REFERENCES branch(branch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_target_year FOREIGN KEY (year_id)

REFERENCES academic_year(year_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_target_section FOREIGN KEY (section_id)
        REFERENCES section(section_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_target_scope CHECK (
        (scope_type='GLOBAL' AND branch_id IS NULL AND year_id IS NULL AND section_id IS NULL) OR
        (scope_type='BRANCH' AND branch_id IS NOT NULL AND year_id IS NULL AND section_id IS NULL) OR
        (scope_type='ACADEMIC_YEAR' AND branch_id IS NULL AND year_id IS NOT NULL AND section_id IS NULL) OR
        (scope_type='SECTION' AND branch_id IS NULL AND year_id IS NULL AND section_id IS NOT NULL)
    )
) ENGINE=InnoDB;
CREATE TABLE attachment (
    attachment_id INT AUTO_INCREMENT PRIMARY KEY,
    circular_id INT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type ENUM('PDF','PNG','JPG','JPEG') NOT NULL,
    uploaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_attachment_circular FOREIGN KEY (circular_id)
        REFERENCES circular(circular_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE student_circular_status (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    circular_id INT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    read_at TIMESTAMP NULL,
    CONSTRAINT uq_student_circular UNIQUE (student_id, circular_id),
    CONSTRAINT fk_status_student FOREIGN KEY (student_id)
        REFERENCES student(student_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_status_circular FOREIGN KEY (circular_id)
        REFERENCES circular(circular_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_read_timestamp CHECK (
        (is_read = FALSE AND read_at IS NULL) OR
        (is_read = TRUE AND read_at IS NOT NULL)
    )
) ENGINE=InnoDB;
-- Sample data
INSERT INTO `user` (user_id,email,password_hash,role,status) VALUES
(1,'admin@college.edu','demo_hash_admin','ADMIN','ACTIVE'),
(2,'student1@college.edu','demo_hash_student','STUDENT','ACTIVE');
INSERT INTO branch (branch_id,branch_name) VALUES
(1,'Computer Science'),(2,'Electronics');

INSERT INTO academic_year (year_id,year_name,branch_id) VALUES
(1,'Second Year',1),(2,'Second Year',2);
INSERT INTO section (section_id,section_name,year_id) VALUES
(1,'A',1),(2,'B',1),(3,'A',2);
INSERT INTO student (student_id,first_name,last_name,roll_no,section_id,user_id) VALUES
(1,'Aarav','Sharma','CS2025A01',1,2),
(2,'Meera','Kapoor','CS2025A02',2,NULL);
INSERT INTO student_contact_number (contact_id,student_id,contact_number) VALUES
(1,1,'9876500001'),(2,1,'9876500002'),(3,2,'9876500003');
INSERT INTO circular (circular_id,title,content,created_at,created_by) VALUES
(1,'Hackathon Registration','Registration closes on Friday.','2026-11-01 10:00:00',1),
(2,'Holiday Notice','The college will remain closed on Monday.','2026-11-02 09:00:00',1);
INSERT INTO circular_target (target_id,circular_id,scope_type,branch_id,year_id,section_id) VALUES
(1,1,'BRANCH',1,NULL,NULL),
(2,2,'GLOBAL',NULL,NULL,NULL);
INSERT INTO attachment (attachment_id,circular_id,file_name,file_path,file_type) VALUES
(1,1,'hackathon_rules.pdf','uploads/hackathon_rules.pdf','PDF'),
(2,2,'holiday_notice.png','uploads/holiday_notice.png','PNG');
INSERT INTO student_circular_status (status_id,student_id,circular_id,is_read,read_at) VALUES
(1,1,1,TRUE,'2026-11-03 11:30:00'),
(2,1,2,FALSE,NULL),
(3,2,1,FALSE,NULL);
-- Verification queries
SHOW TABLES;
DESCRIBE student;
SELECT * FROM branch;
SELECT s.student_id, s.first_name, s.last_name, s.roll_no,
       sec.section_name, ay.year_name, b.branch_name
FROM student s
JOIN section sec ON s.section_id = sec.section_id
JOIN academic_year ay ON sec.year_id = ay.year_id
JOIN branch b ON ay.branch_id = b.branch_id;
SELECT c.circular_id, c.title, u.email AS created_by,
       ct.scope_type, b.branch_name, ay.year_name, sec.section_name
FROM circular c
JOIN `user` u ON c.created_by = u.user_id
JOIN circular_target ct ON ct.circular_id = c.circular_id
LEFT JOIN branch b ON ct.branch_id = b.branch_id
LEFT JOIN academic_year ay ON ct.year_id = ay.year_id
LEFT JOIN section sec ON ct.section_id = sec.section_id;
SELECT st.first_name, st.last_name, c.title, scs.is_read, scs.read_at
FROM student_circular_status scs

JOIN student st ON scs.student_id = st.student_id
JOIN circular c ON scs.circular_id = c.circular_id;


-- ============================================================
-- PHASE 4: EIGHT STORED PROGRAMS
-- ============================================================


USE college_circular_db;
DROP PROCEDURE IF EXISTS sp_student_circular_status_report;
DELIMITER //
CREATE PROCEDURE sp_student_circular_status_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_student_id INT;
    DECLARE v_first_name VARCHAR(100);
    DECLARE v_last_name VARCHAR(100);
    DECLARE v_read_count INT DEFAULT 0;
    DECLARE v_unread_count INT DEFAULT 0;
    DECLARE cur_students CURSOR FOR
        SELECT student_id, first_name, last_name
        FROM student
        ORDER BY student_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_student_report;
        RESIGNAL;
    END;
    CREATE TEMPORARY TABLE IF NOT EXISTS tmp_student_report (
        student_id INT,
        student_name VARCHAR(201),
        read_count INT,
        unread_count INT
    );
    TRUNCATE TABLE tmp_student_report;
    OPEN cur_students;
    student_loop: LOOP
        FETCH cur_students INTO v_student_id, v_first_name, v_last_name;
        IF v_done THEN
            LEAVE student_loop;
        END IF;
        SELECT
            COALESCE(SUM(is_read = TRUE), 0),
            COALESCE(SUM(is_read = FALSE), 0)
        INTO v_read_count, v_unread_count
        FROM student_circular_status
        WHERE student_id = v_student_id;
        INSERT INTO tmp_student_report
        VALUES (
            v_student_id,
            CONCAT(v_first_name, ' ', v_last_name),
            v_read_count,
            v_unread_count
        );
    END LOOP;
    CLOSE cur_students;
    SELECT student_id, student_name, read_count, unread_count
    FROM tmp_student_report
    ORDER BY student_id;
    DROP TEMPORARY TABLE tmp_student_report;
END //
DELIMITER ;


USE college_circular_db;
DROP PROCEDURE IF EXISTS sp_circular_distribution_report;
DELIMITER //
CREATE PROCEDURE sp_circular_distribution_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_circular_id INT;
    DECLARE v_title VARCHAR(200);
    DECLARE v_target_count INT DEFAULT 0;
    DECLARE v_attachment_count INT DEFAULT 0;
    DECLARE cur_circulars CURSOR FOR
        SELECT circular_id, title
        FROM circular
        ORDER BY circular_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_circular_report;
        RESIGNAL;
    END;
    CREATE TEMPORARY TABLE IF NOT EXISTS tmp_circular_report (
        circular_id INT,
        circular_title VARCHAR(200),
        target_count INT,
        attachment_count INT
    );
    TRUNCATE TABLE tmp_circular_report;
    OPEN cur_circulars;
    circular_loop: LOOP
        FETCH cur_circulars INTO v_circular_id, v_title;
        IF v_done THEN
            LEAVE circular_loop;
        END IF;
        SELECT COUNT(*)
        INTO v_target_count
        FROM circular_target
        WHERE circular_id = v_circular_id;
        SELECT COUNT(*)
        INTO v_attachment_count
        FROM attachment
        WHERE circular_id = v_circular_id;
        INSERT INTO tmp_circular_report
        VALUES (v_circular_id, v_title, v_target_count, v_attachment_count);
    END LOOP;
    CLOSE cur_circulars;
    SELECT circular_id, circular_title, target_count, attachment_count
    FROM tmp_circular_report
    ORDER BY circular_id;
    DROP TEMPORARY TABLE tmp_circular_report;
END //
DELIMITER ;


USE college_circular_db;
DROP PROCEDURE IF EXISTS sp_mark_circular_as_read;
DELIMITER //
CREATE PROCEDURE sp_mark_circular_as_read(
    IN  p_student_id  INT,
    IN  p_circular_id INT,
    OUT p_message     VARCHAR(100)
)
BEGIN
    DECLARE v_student_exists INT DEFAULT 0;
    DECLARE v_circular_exists INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    SELECT COUNT(*) INTO v_student_exists
    FROM student
    WHERE student_id = p_student_id;
    SELECT COUNT(*) INTO v_circular_exists
    FROM circular
    WHERE circular_id = p_circular_id;
    IF v_student_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student does not exist';
    END IF;
    IF v_circular_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Circular does not exist';
    END IF;
    INSERT INTO student_circular_status (student_id, circular_id, is_read, read_at)
    VALUES (p_student_id, p_circular_id, TRUE, CURRENT_TIMESTAMP)
    ON DUPLICATE KEY UPDATE
        is_read = TRUE,
        read_at = CURRENT_TIMESTAMP;
    SET p_message = 'Circular marked as read successfully';
    COMMIT;
END //
DELIMITER ;


USE college_circular_db;
DROP PROCEDURE IF EXISTS sp_create_circular;
DELIMITER //
CREATE PROCEDURE sp_create_circular(
    IN  p_title           VARCHAR(200),
    IN  p_content         TEXT,
    IN  p_created_by      INT,
    OUT p_new_circular_id INT
)
BEGIN
    DECLARE v_creator_exists INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    IF p_title IS NULL OR CHAR_LENGTH(TRIM(p_title)) = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Circular title cannot be empty';
    END IF;
    IF p_content IS NULL OR CHAR_LENGTH(TRIM(p_content)) = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Circular content cannot be empty';
    END IF;
    SELECT COUNT(*) INTO v_creator_exists
    FROM `user`
    WHERE user_id = p_created_by
      AND role = 'ADMIN'
      AND status = 'ACTIVE';
    IF v_creator_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Creator must be an active admin';
    END IF;
    INSERT INTO circular (title, content, created_by)
    VALUES (TRIM(p_title), p_content, p_created_by);
    SET p_new_circular_id = LAST_INSERT_ID();
    COMMIT;
END //
DELIMITER ;


USE college_circular_db;
DROP FUNCTION IF EXISTS fn_unread_circular_count;
DELIMITER //
CREATE FUNCTION fn_unread_circular_count(p_student_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_exists INT DEFAULT 0;
    IF p_student_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student ID cannot be NULL';
    END IF;
    SELECT COUNT(*) INTO v_exists
    FROM student
    WHERE student_id = p_student_id;
    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student does not exist';
    END IF;
    SELECT COUNT(*) INTO v_count
    FROM student_circular_status
    WHERE student_id = p_student_id
      AND is_read = FALSE;
    RETURN v_count;
END //
DELIMITER ;


USE college_circular_db;
DROP FUNCTION IF EXISTS fn_section_student_count;
DELIMITER //
CREATE FUNCTION fn_section_student_count(p_section_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_exists INT DEFAULT 0;
    IF p_section_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Section ID cannot be NULL';
    END IF;
    SELECT COUNT(*) INTO v_exists
    FROM section
    WHERE section_id = p_section_id;
    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Section does not exist';
    END IF;
    SELECT COUNT(*) INTO v_count
    FROM student
    WHERE section_id = p_section_id;
    RETURN v_count;
END //
DELIMITER ;


USE college_circular_db;
DROP TRIGGER IF EXISTS trg_validate_circular_creator;
DELIMITER //
CREATE TRIGGER trg_validate_circular_creator
BEFORE INSERT ON circular
FOR EACH ROW
BEGIN
    DECLARE v_valid_admin INT DEFAULT 0;
    SELECT COUNT(*) INTO v_valid_admin
    FROM `user`
    WHERE user_id = NEW.created_by
      AND role = 'ADMIN'
      AND status = 'ACTIVE';
    IF v_valid_admin = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only an active admin can create a circular';
    END IF;
END //
DELIMITER ;


USE college_circular_db;
DROP TRIGGER IF EXISTS trg_set_read_timestamp;
DELIMITER //
CREATE TRIGGER trg_set_read_timestamp
BEFORE UPDATE ON student_circular_status
FOR EACH ROW
BEGIN
    IF NEW.is_read = TRUE AND OLD.is_read = FALSE THEN
        SET NEW.read_at = CURRENT_TIMESTAMP;
    ELSEIF NEW.is_read = FALSE THEN
        SET NEW.read_at = NULL;
    END IF;
END //
DELIMITER ;


-- ============================================================
-- PHASE 4: VERIFICATION QUERIES 
-- ============================================================
SHOW PROCEDURE STATUS WHERE Db = 'college_circular_db';
SHOW FUNCTION STATUS WHERE Db = 'college_circular_db';
SHOW TRIGGERS FROM college_circular_db;
SELECT student_id, circular_id, is_read, read_at
FROM student_circular_status ORDER BY student_id, circular_id;
SELECT c.circular_id, c.title, u.email, u.role, u.status
FROM circular c JOIN `user` u ON u.user_id = c.created_by ORDER BY c.circular_id;
SELECT sec.section_id, sec.section_name, COUNT(st.student_id) AS student_count
FROM section sec LEFT JOIN student st ON st.section_id = sec.section_id
GROUP BY sec.section_id, sec.section_name ORDER BY sec.section_id;
