CREATE TABLE STUDENTS (
    student_id   NUMBER PRIMARY KEY,
    student_name VARCHAR2(50) NOT NULL,
    branch       VARCHAR2(20)
);

CREATE TABLE SUBJECTS (
    subject_id   NUMBER PRIMARY KEY,
    subject_name VARCHAR2(50) NOT NULL
);

CREATE TABLE MARKS (
    mark_id    NUMBER PRIMARY KEY,
    student_id NUMBER,
    subject_id NUMBER,
    marks      NUMBER(5, 2),
    CONSTRAINT fk_student FOREIGN KEY (student_id) REFERENCES STUDENTS(student_id),
    CONSTRAINT fk_subject FOREIGN KEY (subject_id) REFERENCES SUBJECTS(subject_id)
);

CREATE TABLE RESULTS (
    result_id   NUMBER PRIMARY KEY,
    student_id  NUMBER,
    total_marks NUMBER(6, 2),
    percentage  NUMBER(5, 2),
    grade       VARCHAR2(5),
    status      VARCHAR2(10),
    CONSTRAINT fk_result_student FOREIGN KEY (student_id) REFERENCES STUDENTS(student_id)
);

CREATE SEQUENCE res_seq START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER trg_check_marks_range
BEFORE INSERT OR UPDATE ON MARKS
FOR EACH ROW
BEGIN
    IF :NEW.marks < 0 OR :NEW.marks > 100 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Invalid Marks: Marks must be between 0 and 100!');
    END IF;
END;
/

INSERT INTO STUDENTS VALUES (1, 'Aman Gupta',  'CSE');
INSERT INTO STUDENTS VALUES (2, 'Sneha Joshi', 'CSE');
INSERT INTO STUDENTS VALUES (3, 'Kunal Roy',   'IT');

INSERT INTO SUBJECTS VALUES (101, 'Database Management Systems');
INSERT INTO SUBJECTS VALUES (102, 'Operating Systems');
INSERT INTO SUBJECTS VALUES (103, 'Computer Networks');

INSERT INTO MARKS VALUES (1, 1, 101, 95);
INSERT INTO MARKS VALUES (2, 1, 102, 92);
INSERT INTO MARKS VALUES (3, 1, 103, 90);

INSERT INTO MARKS VALUES (4, 2, 101, 75);
INSERT INTO MARKS VALUES (5, 2, 102, 70);
INSERT INTO MARKS VALUES (6, 2, 103, 72);

INSERT INTO MARKS VALUES (7, 3, 101, 45);
INSERT INTO MARKS VALUES (8, 3, 102, 40);
INSERT INTO MARKS VALUES (9, 3, 103, 42);

COMMIT;

SELECT * FROM STUDENTS;

SELECT * FROM SUBJECTS;

SELECT m.mark_id, s.student_name, sub.subject_name, m.marks
FROM MARKS m
JOIN STUDENTS s ON m.student_id = s.student_id
JOIN SUBJECTS sub ON m.subject_id = sub.subject_id
ORDER BY m.mark_id;

CREATE OR REPLACE FUNCTION calculate_grade (
    p_percentage IN NUMBER
) RETURN VARCHAR2
IS
BEGIN
    IF p_percentage >= 90 THEN
        RETURN 'A+';
    ELSIF p_percentage >= 80 THEN
        RETURN 'A';
    ELSIF p_percentage >= 70 THEN
        RETURN 'B';
    ELSIF p_percentage >= 60 THEN
        RETURN 'C';
    ELSIF p_percentage >= 50 THEN
        RETURN 'D';
    ELSE
        RETURN 'F';
    END IF;
END;
/

CREATE OR REPLACE PROCEDURE generate_result (
    p_student_id IN NUMBER
)
IS
    v_total  NUMBER(6, 2);
    v_pct    NUMBER(5, 2);
    v_grade  VARCHAR2(5);
    v_status VARCHAR2(10);
BEGIN
    SELECT SUM(marks), ROUND(AVG(marks), 2)
    INTO v_total, v_pct
    FROM MARKS
    WHERE student_id = p_student_id;

    v_grade := calculate_grade(v_pct);

    IF v_pct >= 50 AND v_grade != 'F' THEN
        v_status := 'PASS';
    ELSE
        v_status := 'FAIL';
    END IF;

    INSERT INTO RESULTS (result_id, student_id, total_marks, percentage, grade, status)
    VALUES (res_seq.NEXTVAL, p_student_id, v_total, v_pct, v_grade, v_status);

    COMMIT;
END;
/

BEGIN
    generate_result(1);
    generate_result(2);
    generate_result(3);
END;
/

SELECT * FROM RESULTS;

SELECT calculate_grade(85) AS sample_grade FROM DUAL;

INSERT INTO MARKS VALUES (10, 1, 101, 120);

SELECT s.student_id, s.student_name, s.branch, r.total_marks, r.percentage, r.grade, r.status
FROM STUDENTS s
JOIN RESULTS r ON s.student_id = r.student_id
ORDER BY s.student_id;
