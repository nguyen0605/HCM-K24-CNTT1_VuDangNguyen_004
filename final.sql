CREATE DATABASE libary;
USE libary;

-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU
CREATE TABLE Readers(
	reader_id INT auto_increment PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone_number VARCHAR(255) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Membership_Details (
	card_number VARCHAR(255) PRIMARY KEY,
    reader_id INT NOT NULL,
    ranking VARCHAR(255) NOT NULL,
    expiry_date DATE NOT NULL,
    citizen_id VARCHAR(255) UNIQUE NOT NULL,
    
    FOREIGN KEY (reader_id) REFERENCES Readers(reader_id)
);

CREATE TABLE Categories (
	category_id INT auto_increment PRIMARY KEY,
    category_name VARCHAR(255) NOT NULL,
    description TEXT
);

CREATE TABLE Books (
	book_id INT auto_increment PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    category_id INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL,
    
    FOREIGN KEY (category_id) REFERENCES Categories(category_id),
    CHECK (price > 0),
    CHECK (stock_quantity >= 0)
);

CREATE TABLE Loan_Records (
	loan_id VARCHAR(255) PRIMARY KEY,
    reader_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE ,
    
	FOREIGN KEY (reader_id) REFERENCES Readers(reader_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id)
);

--   1. Bảng Độc giả (Readers)
INSERT INTO Readers(full_name, email, phone_number, created_at) VALUES
('Nguyen Van A', 'anv@gmail.com', '901234567', '2022-01-15'),
('Tran Thi B', 'btt@gmail.com', '912345678', '2022-05-20'),
('Le Van C', 'cle@yahoo.com', '922334455', '2023-02-10'),
('Pham Minh D', 'dpham@hotmail.com', '933445566', '2023-11-05'),
('Hoang Anh E', 'ehoang@gmail.com', '944556677', '2024-01-12');

--   2. Bảng Chi tiết thẻ thành viên (Membership_Details)
INSERT INTO Membership_Details (card_number, reader_id, ranking, expiry_date, citizen_id) VALUES
('CARD-001', 1, 'Standard', '2025-01-15', '123456789'),
('CARD-002', 2, 'VIP', '2025-05-20', '234567890'),
('CARD-003', 3, 'Standard', '2024-02-10', '345678901'),
('CARD-004', 4, 'VIP', '2025-05-11', '456789012'),
('CARD-005', 5, 'Standard', '2026-12-01', '567890123');

--   3. Bảng Danh mục sách (Categories)
INSERT INTO Categories (category_name, description) VALUES
('IT', 'Sách về công nghệ thông tin và lập trình'),
('Kinh Te', 'Sách kinh doanh, tài chính, khởi nghiệp'),
('Van Hoc','Tiểu thuyết, truyện ngắn, thơ'),
('Ngoai Ngu','Sách học tiếng Anh, Nhật, Hàn'),
('Lich Su','Sách nghiên cứu lịch sử, văn hóa');

--   4. Bảng Sách (Books)
INSERT INTO Books (title, author, category_id, price, stock_quantity) VALUES
('Clean Code', 'Robert C. Martin',	1,	450000,	10),
('Dac Nhan Tam', 'Dale Carnegie',	2,	150000,	50),
('Harry Potter 1',	'J.K. Rowling',	3,	250000,	5),
('IELTS Reading',	'Cambridge',	4,	180000,	0),
('Dai Viet Su Ky',	'Le Van Huu',	5,	300000,	20);

--   5. Bảng Hồ sơ mượn trả (Loan_Records)
INSERT INTO Loan_Records VALUES
('101',	1,	1,	'2023-11-15',	'2023-11-22',	'2023-11-20'),
('102',	2,	2,	'2023-12-01',	'2023-12-08',	'2023-12-05'),
('103',	1,	3,	'2024-01-10',	'2024-01-17',	NULL),
('104',	3,	4,	'2023-05-20',	'2023-05-27',	NULL),
('105',	4,	1,	'2024-01-18',	'2024-01-25',	NULL);

-- Gia hạn thêm 7 ngày cho due_date (Ngày dự kiến trả) đối với tất cả các phiếu mượn sách thuộc danh mục 'Van Hoc' mà chưa được trả (return_date IS NULL).
UPDATE Loan_Records
SET due_date = DATE_ADD(due_date, INTERVAL 7 DAY)
WHERE book_id IN (SELECT book_id FROM Books WHERE category_id = (SELECT category_id FROM Categories WHERE category_name = 'Van hoc'))
AND return_date IS NULL;

-- Xóa các hồ sơ mượn trả (Loan_Records) đã hoàn tất trả sách (return_date KHÔNG NULL) và có ngày mượn trước tháng 10/2023.
DELETE FROM Loan_Records
WHERE return_date IS NOT NULL AND borrow_date < '2023-10-01';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN 
-- Câu 1 (5đ): Viết câu lệnh lấy ra danh sách các cuốn sách (book_id, title, price) thuộc danh mục 'IT' và có giá bán lớn hơn 200.000 VNĐ.
SELECT book_id, title, price
FROM Books
WHERE category_id = (SELECT category_id FROM Categories WHERE category_name = 'IT')
AND price > 200000;

-- Câu 2 (5đ): Lấy ra thông tin độc giả (reader_id, full_name, email) đã đăng ký tài khoản trong năm 2022 và có địa chỉ Email thuộc tên miền '@gmail.com'.
SELECT reader_id, full_name, email
FROM Readers
WHERE YEAR(created_at) = 2022 AND email LIKE '%@gmail.com';

-- Câu 3 (5đ): Hiển thị danh sách 5 cuốn sách có giá trị cao nhất, sắp xếp theo thứ tự giảm dần. Yêu cầu sử dụng LIMIT và OFFSET để bỏ qua 2 cuốn sách đắt nhất đầu tiên (lấy từ cuốn thứ 3 đến thứ 7).
SELECT book_id, title, price
FROM Books
ORDER BY price DESC
LIMIT 5 OFFSET 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)
-- Câu 1 (6đ): Viết truy vấn để hiển thị các thông tin gồm: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày trả. Chỉ hiển thị các đơn mượn chưa trả sách.
SELECT lr.loan_id, r.full_name, b.title, lr.borrow_date, lr.return_date
FROM Loan_Records lr
JOIN Readers r ON lr.reader_id = r.reader_id
JOIN Books b ON lr.book_id = b.book_id
WHERE lr.return_date IS NULL;

-- Câu 2 (7đ): Tính tổng số lượng sách đang tồn kho (stock_quantity) của từng danh mục (category_name). Chỉ hiển thị những danh mục có tổng tồn kho lớn hơn 10.
SELECT c.category_name, SUM(b.stock_quantity) AS total_stock
FROM Categories c
JOIN Books b ON c.category_id = b.category_id
GROUP BY c.category_name
HAVING SUM(b.stock_quantity) > 10;

-- Câu 3 (7đ): Tìm ra thông tin độc giả (full_name) có hạng thẻ là 'VIP' nhưng chưa từng mượn cuốn sách nào có giá trị lớn hơn 300.000 VNĐ.
SELECT r.full_name
FROM Readers r
JOIN Membership_Details md ON r.reader_id = md.reader_id
WHERE md.ranking = 'VIP'
AND NOT EXISTS (
    SELECT 1
    FROM Loan_Records lr
    JOIN Books b ON lr.book_id = b.book_id
    WHERE lr.reader_id = r.reader_id AND b.price > 300000
);

-- PHẦN 4: INDEX VÀ VIEW 
-- Câu 1 (5đ): Tạo một Composite Index đặt tên là idx_loan_dates trên bảng Loan_Records bao gồm hai cột: borrow_date và return_date để tăng tốc độ truy vấn lịch sử mượn.
CREATE INDEX idx_loan_dates ON Loan_Records (borrow_date, return_date);

-- Câu 2 (5đ): Tạo một View tên là vw_overdue_loans hiển thị: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày dự kiến trả. View này chỉ chứa các bản ghi mà ngày hiện tại (CURDATE) đã vượt quá ngày dự kiến trả và sách chưa được trả.
CREATE VIEW vw_overdue_loans AS
SELECT lr.loan_id, r.full_name, b.title, lr.borrow_date, lr.due_date
FROM Loan_Records lr
JOIN Readers r ON lr.reader_id = r.reader_id
JOIN Books b ON lr.book_id = b.book_id
WHERE CURDATE() > lr.due_date AND lr.return_date IS NULL;

-- PHẦN 5: TRIGGER 
-- Câu 1 (5đ): Viết Trigger trg_after_loan_insert. Khi một phiếu mượn mới được thêm vào bảng Loan_Records, hãy tự động trừ số lượng tồn kho (stock_quantity) của cuốn sách tương ứng trong bảng Books đi 1 đơn vị.
DELIMITER $$
CREATE TRIGGER trg_after_loan_insert
AFTER INSERT ON Loan_Records
FOR EACH ROW
BEGIN
	UPDATE Books
	SET stock_quantity = stock_quantity - 1
	WHERE book_id = NEW.book_id;
END $$
DELIMITER ;

-- Câu 2 (5đ): Viết Trigger trg_prevent_delete_active_reader. Ngăn chặn việc xóa thông tin độc giả trong bảng Readers nếu độc giả đó vẫn còn sách đang mượn (tức là tồn tại bản ghi trong Loan_Records mà return_date là NULL). Gợi ý: Sử dụng SIGNAL SQLSTATE.
DELIMITER $$
CREATE TRIGGER trg_prevent_delete_active_reader
BEFORE DELETE ON Readers
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM Loan_Records WHERE reader_id = OLD.reader_id AND return_date IS NULL) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete reader with active loans.';
    END IF;
END $$
DELIMITER ;

-- PHẦN 6: STORED PROCEDURE 
-- Câu 1 (10đ): Viết Procedure sp_check_availability nhận vào Mã sách (p_book_id). Procedure trả về thông báo qua tham số OUT p_message:
-- 'Hết hàng' nếu tồn kho = 0.
-- 'Sắp hết' nếu 0 < tồn kho <= 5.
-- 'Còn hàng' nếu tồn kho > 5.
DELIMITER $$
CREATE PROCEDURE sp_check_availability(IN p_book_id INT, OUT p_message VARCHAR(255))
BEGIN
    DECLARE v_stock INT;
    SELECT stock_quantity INTO v_stock FROM Books WHERE book_id = p_book_id;

    IF v_stock = 0 THEN
        SET p_message = 'Hết hàng';
    ELSEIF v_stock <= 5 THEN
        SET p_message = 'Sắp hết';
    ELSE
        SET p_message = 'Còn hàng';
    END IF;
END $$
DELIMITER ;

-- Câu 2 (10đ): Viết Procedure sp_return_book_transaction để xử lý trả sách an toàn với Transaction:
-- Input: p_loan_id.
-- B1: Bắt đầu giao dịch (START TRANSACTION).
-- B2: Kiểm tra xem phiếu mượn này đã được trả chưa. Nếu return_date không NULL, Rollback và báo lỗi "Sách đã trả rồi".
-- B3: Cập nhật ngày trả (return_date) là ngày hiện tại trong bảng Loan_Records.
-- B4: Cộng lại số lượng tồn kho (stock_quantity) lên 1 trong bảng Books (dựa vào book_id lấy từ phiếu mượn).
-- B5: COMMIT nếu thành công. ROLLBACK nếu có lỗi xảy ra.
DELIMITER $$
CREATE PROCEDURE sp_return_book_transaction(IN p_loan_id INT)
BEGIN
    DECLARE book_id_var INT;

    START TRANSACTION;

    SELECT book_id INTO book_id_var FROM Loan_Records WHERE loan_id = p_loan_id;

    IF (SELECT return_date FROM Loan_Records WHERE loan_id = p_loan_id) IS NOT NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sách đã trả rồi';
    ELSE
        UPDATE Loan_Records
        SET return_date = CURDATE()
        WHERE loan_id = p_loan_id;

        UPDATE Books
        SET stock_quantity = stock_quantity + 1
        WHERE book_id = book_id_var;

        COMMIT;
    END IF;

END $$
DELIMITER ;