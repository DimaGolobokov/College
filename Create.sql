CREATE TABLE Specialty (
    SpecialtyID INT PRIMARY KEY IDENTITY(1,1),
    Code NVARCHAR(20) NOT NULL UNIQUE,
    Name NVARCHAR(100) NOT NULL,
    Qualification NVARCHAR(50) NOT NULL,
    DurationMonths INT NOT NULL
);

CREATE TABLE Discipline (
    DisciplineID INT PRIMARY KEY IDENTITY(1,1),
    Cipher NVARCHAR(20) NOT NULL,
    Name NVARCHAR(100) NOT NULL
);

CREATE TABLE Classroom (
    ClassroomID INT PRIMARY KEY IDENTITY(1,1),
    Number NVARCHAR(20) NOT NULL UNIQUE,
    Capacity INT NOT NULL,
    Type NVARCHAR(50) NOT NULL CHECK (Type IN (N'Лекционная', N'Лабораторная', N'Компьютерный класс')),
    HasEquipment BIT NOT NULL DEFAULT 0
);

CREATE TABLE Teacher (
    TeacherID INT PRIMARY KEY IDENTITY(1,1),
    FullName NVARCHAR(150) NOT NULL
);

CREATE TABLE Curriculum (
    CurriculumID INT PRIMARY KEY IDENTITY(1,1),
    SpecialtyID INT NOT NULL,
    DisciplineID INT NOT NULL,
    Semester INT NOT NULL,
    HoursFGOS INT NOT NULL,
    FOREIGN KEY (SpecialtyID) REFERENCES Specialty(SpecialtyID),
    FOREIGN KEY (DisciplineID) REFERENCES Discipline(DisciplineID)
);

CREATE TABLE Equipment (
    EquipmentID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL,
    ClassroomID INT NOT NULL,
    FOREIGN KEY (ClassroomID) REFERENCES Classroom(ClassroomID)
);

CREATE TABLE StudyGroup (
    StudyGroupID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(20) NOT NULL UNIQUE,
    YearOfAdmission INT NOT NULL,
    SpecialtyID INT NOT NULL,
    FOREIGN KEY (SpecialtyID) REFERENCES Specialty(SpecialtyID)
);

CREATE TABLE Student (
    StudentID INT PRIMARY KEY IDENTITY(1,1),
    FullName NVARCHAR(150) NOT NULL,
    BirthDate DATE NOT NULL,
    StudyForm NVARCHAR(50) NOT NULL CHECK (StudyForm IN (N'Очная', N'Заочная', N'Очно-заочная')), 
    StudyGroupID INT NOT NULL,
    Status NVARCHAR(20) NOT NULL DEFAULT N'Обучается' CHECK (Status IN (N'Обучается', N'Отчислен', N'Выпускник', N'Академ. отпуск')),
    FOREIGN KEY (StudyGroupID) REFERENCES StudyGroup(StudyGroupID)
);

CREATE TABLE StudentTransferHistory (
    HistoryID INT PRIMARY KEY IDENTITY(1,1),
    StudentID INT NOT NULL,
    FromGroupID INT NULL,
    ToGroupID INT NULL,
    TransferDate DATE NOT NULL DEFAULT GETDATE(),
    Reason NVARCHAR(200),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (FromGroupID) REFERENCES StudyGroup(StudyGroupID),
    FOREIGN KEY (ToGroupID) REFERENCES StudyGroup(StudyGroupID)
);

CREATE TABLE Schedule (
    ScheduleID INT PRIMARY KEY IDENTITY(1,1),
    StudyGroupID INT NOT NULL,
    DisciplineID INT NOT NULL,
    TeacherID INT NOT NULL,
    ClassroomID INT NOT NULL,
    DayOfWeek TINYINT NOT NULL CHECK (DayOfWeek BETWEEN 1 AND 7),
    TimeStart TIME NOT NULL,
    TimeEnd TIME NOT NULL,
    FOREIGN KEY (StudyGroupID) REFERENCES StudyGroup(StudyGroupID),
    FOREIGN KEY (DisciplineID) REFERENCES Discipline(DisciplineID),
    FOREIGN KEY (TeacherID) REFERENCES Teacher(TeacherID),
    FOREIGN KEY (ClassroomID) REFERENCES Classroom(ClassroomID)
);

CREATE TABLE Grade (
    GradeID INT PRIMARY KEY IDENTITY(1,1),
    StudentID INT NOT NULL,
    DisciplineID INT NOT NULL,
    ScheduleID INT NULL,                     
    Score INT NOT NULL,
    DateGiven DATE NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (DisciplineID) REFERENCES Discipline(DisciplineID),
    FOREIGN KEY (ScheduleID) REFERENCES Schedule(ScheduleID)
);

CREATE TABLE LibraryItem (
    LibraryItemID INT PRIMARY KEY IDENTITY(1,1),
    Title NVARCHAR(200) NOT NULL,
    Author NVARCHAR(150),
    TotalCount INT NOT NULL DEFAULT 0,
    AvailableCount INT NOT NULL DEFAULT 0
);

CREATE TABLE LibraryLoan (
    LoanID INT PRIMARY KEY IDENTITY(1,1),
    StudentID INT NOT NULL,
    LibraryItemID INT NOT NULL,
    IssueDate DATE NOT NULL DEFAULT GETDATE(),
    ReturnDate DATE NULL,
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (LibraryItemID) REFERENCES LibraryItem(LibraryItemID)
);