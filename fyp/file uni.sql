CREATE DATABASE IF NOT EXISTS FYP_Management_System;
USE FYP_Management_System;

-- -------------------
-- TABLES
-- -------------------

CREATE TABLE Roles (
    RoleID INT AUTO_INCREMENT PRIMARY KEY,
    RoleName VARCHAR(30) UNIQUE NOT NULL
);

CREATE TABLE Users (
    UserID INT AUTO_INCREMENT PRIMARY KEY,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Password VARCHAR(100) NOT NULL,
    RoleID INT NOT NULL,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT FK_User_Role FOREIGN KEY (RoleID) REFERENCES Roles(RoleID)
);

CREATE TABLE Departments (
    DepartmentID INT AUTO_INCREMENT PRIMARY KEY,
    DepartmentName VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Sessions (
    SessionID INT AUTO_INCREMENT PRIMARY KEY,
    SessionYear VARCHAR(20) UNIQUE NOT NULL,
    Status VARCHAR(20) DEFAULT 'Active'
);

CREATE TABLE Students (
    StudentID INT AUTO_INCREMENT PRIMARY KEY,
    RegNo VARCHAR(20) UNIQUE NOT NULL,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    GPA FLOAT NOT NULL,
    DepartmentID INT,
    UserID INT UNIQUE,
    CONSTRAINT chk_gpa CHECK (GPA >= 2.0),
    CONSTRAINT fk_student_department FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID),
    CONSTRAINT fk_student_user FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

CREATE TABLE Supervisors (
    SupervisorID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    MaxSlots INT NOT NULL,
    AvailableSlots INT NOT NULL,
    DepartmentID INT,
    UserID INT UNIQUE,
    CONSTRAINT chk_maxslots CHECK (MaxSlots > 0),
    CONSTRAINT chk_availableslots CHECK (AvailableSlots >= 0),
    CONSTRAINT fk_supervisor_department FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID),
    CONSTRAINT fk_supervisor_user FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

CREATE TABLE FYPGroups (
    GroupID INT AUTO_INCREMENT PRIMARY KEY,
    GroupName VARCHAR(50) UNIQUE,
    SupervisorID INT NOT NULL,
    SessionID INT NOT NULL,
    Status VARCHAR(30) DEFAULT 'Pending',
    CONSTRAINT fk_fypgroup_supervisor FOREIGN KEY (SupervisorID) REFERENCES Supervisors(SupervisorID),
    CONSTRAINT fk_fypgroup_session FOREIGN KEY (SessionID) REFERENCES Sessions(SessionID)
);

CREATE TABLE GroupMembers (
    MemberID INT AUTO_INCREMENT PRIMARY KEY,
    GroupID INT,
    StudentID INT,
    CONSTRAINT UQ_GroupMember UNIQUE (GroupID, StudentID),
    CONSTRAINT fk_groupmember_group FOREIGN KEY (GroupID) REFERENCES FYPGroups(GroupID),
    CONSTRAINT fk_groupmember_student FOREIGN KEY (StudentID) REFERENCES Students(StudentID)
);

CREATE TABLE Projects (
    ProjectID INT AUTO_INCREMENT PRIMARY KEY,
    Title VARCHAR(200) NOT NULL,
    Description TEXT,
    GroupID INT UNIQUE,
    Status VARCHAR(30) DEFAULT 'Proposed',
    CONSTRAINT fk_project_group FOREIGN KEY (GroupID) REFERENCES FYPGroups(GroupID)
);

CREATE TABLE Proposals (
    ProposalID INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID INT UNIQUE,
    FilePath VARCHAR(200),
    SubmissionDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    ApprovalStatus VARCHAR(30) DEFAULT 'Pending',
    CONSTRAINT fk_proposal_project FOREIGN KEY (ProjectID) REFERENCES Projects(ProjectID)
);

CREATE TABLE PanelMembers (
    PanelMemberID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100),
    DepartmentID INT,
    CONSTRAINT fk_panelmember_department FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

CREATE TABLE Evaluations (
    EvaluationID INT AUTO_INCREMENT PRIMARY KEY,
    GroupID INT,
    PanelMemberID INT,
    Marks INT,
    Remarks TEXT,
    CONSTRAINT chk_marks CHECK (Marks BETWEEN 0 AND 100),
    CONSTRAINT fk_evaluation_group FOREIGN KEY (GroupID) REFERENCES FYPGroups(GroupID),
    CONSTRAINT fk_evaluation_panelmember FOREIGN KEY (PanelMemberID) REFERENCES PanelMembers(PanelMemberID)
);

CREATE TABLE Marks (
    MarksID INT AUTO_INCREMENT PRIMARY KEY,
    EvaluationID INT UNIQUE,
    TotalMarks INT,
    Grade CHAR(2),
    CONSTRAINT chk_totalmarks CHECK (TotalMarks <= 100),
    CONSTRAINT fk_marks_evaluation FOREIGN KEY (EvaluationID) REFERENCES Evaluations(EvaluationID)
);

-- -------------------
-- DATA INSERTION
-- -------------------

INSERT INTO Roles (RoleName)
VALUES ('Admin'), ('Student'), ('Supervisor');

INSERT INTO Departments (DepartmentName)
VALUES
('Computer Engineering'),
('Software Engineering'),
('Electrical Engineering'),
('Mechanical Engineering');

INSERT INTO Sessions (SessionYear, Status)
VALUES
('2021-2025','Inactive'),
('2022-2026','Active');

-- -------------------
-- PROCEDURES
-- -------------------

DELIMITER $$

CREATE PROCEDURE InsertUsers()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 1000 DO
        INSERT INTO Users (Email, Password, RoleID)
        VALUES (
            CONCAT('user', i, '@uet.edu.pk'),
            '123456',
            CASE
                WHEN i % 3 = 0 THEN 1
                WHEN i % 3 = 1 THEN 2
                ELSE 3
            END
        );
        SET i = i + 1;
    END WHILE;
END$$
DELIMITER ;

CALL InsertUsers();

DELIMITER $$

CREATE PROCEDURE InsertStudents()
BEGIN
    DECLARE s INT DEFAULT 1;
    WHILE s <= 600 DO
        INSERT INTO Students
        VALUES (
            NULL,
            CONCAT('2020-CE-', s),
            CONCAT('Student ', s),
            CONCAT('student', s, '@uet.edu.pk'),
            2.5 + (s % 2),
            (s % 4) + 1,
            s
        );
        SET s = s + 1;
    END WHILE;
END$$
DELIMITER ;

CALL InsertStudents();

DELIMITER $$

CREATE PROCEDURE InsertSupervisors()
BEGIN
    DECLARE t INT DEFAULT 601;
    WHILE t <= 800 DO
        INSERT INTO Supervisors
        VALUES (
            NULL,
            CONCAT('Supervisor ', t),
            CONCAT('sup', t, '@uet.edu.pk'),
            10,
            10,
            ((t - 601) % 4) + 1,
            t
        );
        SET t = t + 1;
    END WHILE;
END$$
DELIMITER ;

CALL InsertSupervisors();

DELIMITER $$

CREATE PROCEDURE InsertFYPGroups()
BEGIN
    DECLARE g INT DEFAULT 1;
    WHILE g <= 200 DO
        INSERT INTO FYPGroups
        VALUES (
            NULL,
            CONCAT('FYP-GROUP-', g),
            ((g - 1) % 200) + 1,
            2,
            'Pending'
        );
        SET g = g + 1;
    END WHILE;
END$$
DELIMITER ;

CALL InsertFYPGroups();












