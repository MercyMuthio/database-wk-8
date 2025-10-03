-- Library Management System Database
-- Created by: Mercy 

-- Create Database
CREATE DATABASE IF NOT EXISTS LibraryManagementSystem;
USE LibraryManagementSystem;

-- 1. Publishers Table
CREATE TABLE Publishers (
    publisher_id INT PRIMARY KEY AUTO_INCREMENT,
    publisher_name VARCHAR(100) NOT NULL UNIQUE,
    address VARCHAR(255),
    phone VARCHAR(20),
    email VARCHAR(100),
    established_year YEAR,
    CONSTRAINT chk_phone_format CHECK (phone REGEXP '^[0-9()+-]+$'),
    CONSTRAINT chk_email_format CHECK (email LIKE '%@%.%')
);

-- 2. Authors Table
CREATE TABLE Authors (
    author_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    nationality VARCHAR(50),
    biography TEXT,
    CONSTRAINT uk_author_name UNIQUE (first_name, last_name)
);

-- 3. Books Table
CREATE TABLE Books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    isbn VARCHAR(13) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    publisher_id INT NOT NULL,
    publication_year YEAR,
    edition INT DEFAULT 1,
    language VARCHAR(30) DEFAULT 'English',
    page_count INT,
    description TEXT,
    price DECIMAL(8,2),
    category ENUM('Fiction', 'Non-Fiction', 'Academic', 'Reference', 'Children') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (publisher_id) REFERENCES Publishers(publisher_id) ON DELETE RESTRICT,
    CONSTRAINT chk_isbn_length CHECK (LENGTH(isbn) = 10 OR LENGTH(isbn) = 13),
    CONSTRAINT chk_publication_year CHECK (publication_year BETWEEN 1500 AND YEAR(CURDATE())),
    CONSTRAINT chk_page_count CHECK (page_count > 0)
);

-- 4. Book-Authors Junction Table (Many-to-Many Relationship)
CREATE TABLE Book_Authors (
    book_id INT,
    author_id INT,
    contribution_type ENUM('Primary', 'Co-Author', 'Editor', 'Translator') DEFAULT 'Primary',
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id) ON DELETE CASCADE
);

-- 5. Library Branches Table
CREATE TABLE Library_Branches (
    branch_id INT PRIMARY KEY AUTO_INCREMENT,
    branch_name VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    opening_hours VARCHAR(100),
    manager_name VARCHAR(100),
    established_date DATE,
    CONSTRAINT uk_branch_name UNIQUE (branch_name)
);

-- 6. Members Table
CREATE TABLE Members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    library_card_number VARCHAR(20) UNIQUE NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    address VARCHAR(255),
    date_of_birth DATE,
    membership_type ENUM('Student', 'Faculty', 'Staff', 'Public') NOT NULL,
    membership_status ENUM('Active', 'Suspended', 'Expired') DEFAULT 'Active',
    registration_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    total_fines DECIMAL(8,2) DEFAULT 0.00,
    CONSTRAINT chk_member_age CHECK (TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) >= 5),
    CONSTRAINT chk_expiry_date CHECK (expiry_date > registration_date)
);

-- 7. Book Copies Table
CREATE TABLE Book_Copies (
    copy_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT NOT NULL,
    branch_id INT NOT NULL,
    barcode VARCHAR(50) UNIQUE NOT NULL,
    acquisition_date DATE,
    book_condition ENUM('New', 'Good', 'Fair', 'Poor', 'Withdrawn') DEFAULT 'Good',
    available_status ENUM('Available', 'Checked Out', 'Reserved', 'Under Repair') DEFAULT 'Available',
    last_maintenance_date DATE,
    notes TEXT,
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (branch_id) REFERENCES Library_Branches(branch_id) ON DELETE CASCADE,
    CONSTRAINT uk_book_copy UNIQUE (book_id, barcode)
);

-- 8. Loans Table
CREATE TABLE Loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    copy_id INT NOT NULL,
    member_id INT NOT NULL,
    branch_id INT NOT NULL,
    checkout_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    renewed_count INT DEFAULT 0,
    fine_amount DECIMAL(8,2) DEFAULT 0.00,
    fine_paid BOOLEAN DEFAULT FALSE,
    loan_status ENUM('Active', 'Returned', 'Overdue') DEFAULT 'Active',
    FOREIGN KEY (copy_id) REFERENCES Book_Copies(copy_id),
    FOREIGN KEY (member_id) REFERENCES Members(member_id),
    FOREIGN KEY (branch_id) REFERENCES Library_Branches(branch_id),
    CONSTRAINT chk_due_date CHECK (due_date > checkout_date),
    CONSTRAINT chk_return_date CHECK (return_date IS NULL OR return_date >= checkout_date)
);

-- 9. Reservations Table
CREATE TABLE Reservations (
    reservation_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    branch_id INT NOT NULL,
    reservation_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    expiry_date DATETIME,
    reservation_status ENUM('Active', 'Fulfilled', 'Cancelled', 'Expired') DEFAULT 'Active',
    priority INT DEFAULT 1,
    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    FOREIGN KEY (member_id) REFERENCES Members(member_id),
    FOREIGN KEY (branch_id) REFERENCES Library_Branches(branch_id),
    CONSTRAINT uk_active_reservation UNIQUE (book_id, member_id, reservation_status),
    CONSTRAINT chk_reservation_expiry CHECK (expiry_date > reservation_date)
);

-- 10. Fines Table
CREATE TABLE Fines (
    fine_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    loan_id INT,
    fine_date DATE NOT NULL,
    amount DECIMAL(8,2) NOT NULL,
    reason VARCHAR(255) NOT NULL,
    paid_date DATE,
    payment_method ENUM('Cash', 'Card', 'Online', 'Waived') DEFAULT NULL,
    fine_status ENUM('Pending', 'Paid', 'Waived') DEFAULT 'Pending',
    FOREIGN KEY (member_id) REFERENCES Members(member_id),
    FOREIGN KEY (loan_id) REFERENCES Loans(loan_id),
    CONSTRAINT chk_fine_amount CHECK (amount >= 0)
);

-- 11. Staff Table
CREATE TABLE Staff (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    branch_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    position ENUM('Librarian', 'Assistant', 'Manager', 'Clerk') NOT NULL,
    hire_date DATE NOT NULL,
    salary DECIMAL(10,2),
    employment_status ENUM('Active', 'On Leave', 'Terminated') DEFAULT 'Active',
    FOREIGN KEY (branch_id) REFERENCES Library_Branches(branch_id),
    CONSTRAINT chk_salary CHECK (salary > 0)
);

-- 12. Genres Table
CREATE TABLE Genres (
    genre_id INT PRIMARY KEY AUTO_INCREMENT,
    genre_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT
);

-- 13. Book-Genres Junction Table (Many-to-Many Relationship)
CREATE TABLE Book_Genres (
    book_id INT,
    genre_id INT,
    PRIMARY KEY (book_id, genre_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (genre_id) REFERENCES Genres(genre_id) ON DELETE CASCADE
);

-- Create Indexes for Better Performance
CREATE INDEX idx_books_title ON Books(title);
CREATE INDEX idx_books_isbn ON Books(isbn);
CREATE INDEX idx_members_card ON Members(library_card_number);
CREATE INDEX idx_members_email ON Members(email);
CREATE INDEX idx_loans_due_date ON Loans(due_date);
CREATE INDEX idx_loans_member ON Loans(member_id);
CREATE INDEX idx_copies_barcode ON Book_Copies(barcode);
CREATE INDEX idx_copies_status ON Book_Copies(available_status);
CREATE INDEX idx_reservations_status ON Reservations(reservation_status);
CREATE INDEX idx_fines_status ON Fines(fine_status);

-- Insert Sample Data
INSERT INTO Publishers (publisher_name, address, phone, email, established_year) VALUES
('Penguin Random House', '1745 Broadway, New York, NY', '+1-212-782-9000', 'info@penguinrandomhouse.com', 2013),
('HarperCollins', '195 Broadway, New York, NY', '+1-212-207-7000', 'contact@harpercollins.com', 1989),
('Macmillan Publishers', '120 Broadway, New York, NY', '+1-646-307-5151', 'support@macmillan.com', 1843);

INSERT INTO Authors (first_name, last_name, birth_date, nationality) VALUES
('George', 'Orwell', '1903-06-25', 'British'),
('J.K.', 'Rowling', '1965-07-31', 'British'),
('Stephen', 'King', '1947-09-21', 'American');

INSERT INTO Library_Branches (branch_name, address, phone, email, manager_name) VALUES
('Central Library', '123 Main Street, City Center', '+1-555-0101', 'central@library.org', 'Alice Johnson'),
('North Branch', '456 Oak Avenue, North District', '+1-555-0102', 'north@library.org', 'Bob Smith');

INSERT INTO Genres (genre_name, description) VALUES
('Science Fiction', 'Fiction based on imagined future scientific or technological advances'),
('Fantasy', 'Fiction involving magical elements and imaginary worlds'),
('Horror', 'Fiction intended to scare, shock, and thrill readers'),
('Mystery', 'Fiction involving solving a crime or puzzling event');

-- Display table creation confirmation
SELECT 'Database and tables created successfully!' AS Status;
