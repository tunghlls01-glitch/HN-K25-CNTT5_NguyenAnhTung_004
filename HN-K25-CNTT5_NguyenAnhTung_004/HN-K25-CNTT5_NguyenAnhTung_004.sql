CREATE DATABASE miniproject_csdl;
USE miniproject_csdl;

-- phần 1: thiết kế
-- bảng readers 
CREATE TABLE Readers (
	reader_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL, 
    email VARCHAR(50) NOT NULL UNIQUE,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
-- bảng membership_details (chi tiết thẻ thành viên)
CREATE TABLE Membership_Details (
	card_id VARCHAR(8) PRIMARY KEY,
    reader_id INT NOT NULL UNIQUE,
    card_rank VARCHAR(50) CHECK(card_rank IN ('Standard', 'VIP')),
    expiry_date DATE NOT NULL,
    citizen_id VARCHAR(12) UNIQUE NOT NULL,
    FOREIGN KEY (reader_id) REFERENCES Readers(reader_id)
);
-- Bảng 3: Categories (Danh mục sách)
CREATE TABLE Categories (
	category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT NOT NULL
);
-- Bảng 4: Books (Sách) - Sản phẩm
CREATE TABLE Books (
	book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL UNIQUE,
    author VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    price DECIMAL(18,2) NOT NULL CHECK (price > 0),
    stock_quantity INT NOT NULL CHECK (stock_quantity >= 0),
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);
-- Bảng 5: Loan_Records (Hồ sơ mượn trả)
CREATE TABLE Loan_Records (
	loan_id INT PRIMARY KEY,
    reader_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    UNIQUE(reader_id,book_id),
    FOREIGN KEY (reader_id) REFERENCES Readers(reader_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id)
);
-- check ngày trả phải lớn hơn ngày mượn
DELIMITER $$
CREATE TRIGGER check_due_date
BEFORE INSERT 
ON Loan_Records 
FOR EACH ROW 
BEGIN 
	IF due_date < borrow_date THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Ngày trả phải lớn hơn ngày mượn';
	END IF;
END $$
DELIMITER ;
-- 1.2 Thao tác dữ liệu DML (15 điểm): Viết Script chèn dữ liệu:
-- Bảng Độc giả (Readers)
INSERT INTO Readers(full_name, email, phone_number, created_at)
VALUES 
('Nguyen Van A', 'anv@gmail.com', '901234567', '2022-01-15'),
('Tran Thi B', 'btt@gmail.com', '912345678', '2022-05-20'),
('Le Van C', 'cle@yahoo.com', '922334455', '2023-02-10'),
('Pham Minh D', 'dpham@hotmail.com', '933445566', '2023-11-05'),
('Hoang Anh E', 'ehoang@gmail.com', '944556677', '2023-01-12');
-- Bảng Chi tiết thẻ thành viên (Membership_Details)
INSERT INTO Membership_Details(card_id, reader_id, card_rank, expiry_date, citizen_id)
VALUES 
('CARD-001', 1,'Standard','2025-01-15','123456789'),
('CARD-002', 2,'VIP','2025-05-20','234567890'),
('CARD-003', 3,'Standard','2024-02-10','345678901'),
('CARD-004', 4,'VIP','2025-11-05','456789012'),
('CARD-005', 5,'Standard','2026-01-12','567890123');
-- Bảng Danh mục sách (Categories)
INSERT INTO Categories (category_name, description)
VALUES 
('IT','Sách về công nghệ thông tin và lập trình'),
('Kinh Te','Sách kinh doanh, tài chính, khởi nghiệp'),
('Van Hoc','Tiểu thuyết, truyện ngắn, thơ'),
('Ngoai Ngu','Sách học tiếng Anh, Nhật, Hàn'),
('Lich Su','Sách nghiên cứu lịch sử, văn hóa');
-- Bảng Sách (Books)
INSERT INTO Books (title,author,category_id,price,stock_quantity)
VALUES 
('Clean Code','Robert C. Martin',1,450000,10),
('Dac Nhan Tam','Dale Carnegie',2,150000,50),
('Harry Potter 1','J.K. Rowling',3,250000,5),
('IELTS Reading','Cambridge',4,180000,0),
('Dai Viet Su Ky','Le Van Huu',5,300000,20);
-- Bảng Hồ sơ mượn trả (Loan_Records)
INSERT INTO Loan_Records (loan_id, reader_id, book_id, borrow_date, due_date, return_date)
VALUES 
(101,1,1,'2023-11-15','2023-11-22','2023-11-20'),
(102,2,2,'2023-12-01','2023-12-08','2023-12-05'),
(103,1,3,'2024-01-10','2024-01-17',NULL),
(104,3,4,'2023-05-20','2023-05-27',NULL),
(105,4,1,'2023-01-18','2024-01-25',NULL);
-- Gia hạn thêm 7 ngày cho due_date (Ngày dự kiến trả) đối với tất cả các phiếu mượn sách thuộc danh mục 'Van Hoc' mà chưa được trả (return_date IS NULL).
UPDATE Loan_Records
SET due_date = due_date + 7
WHERE book_id IN (
	SELECT book_id 
	FROM Books 
    WHERE category_id = 3
) AND book_id IN (SELECT book_id FROM Loan_Records WHERE return_date IS NULL);
SELECT * FROM Loan_Records;
-- Xóa các hồ sơ mượn trả (Loan_Records) đã hoàn tất trả sách (return_date KHÔNG NULL) và có ngày mượn trước tháng 10/2023.
SET SQL_SAFE_UPDATES = 0;
DELETE FROM Loan_Records
WHERE return_date IS NOT NULL AND borrow_date < '2023-10-01';
SELECT * FROM Loan_Records;

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- Câu 1 (5đ): Viết câu lệnh lấy ra danh sách các cuốn sách (book_id, title, price) thuộc danh mục 'IT' và có giá bán lớn hơn 200.000 VNĐ.
SELECT b.book_id, b.title, b.price
FROM Books b
JOIN Categories c
ON b.category_id = c.category_id
WHERE c.category_name = 'IT' AND b.price > 200000;
-- Câu 2 (5đ): Lấy ra thông tin độc giả (reader_id, full_name, email) đã đăng ký tài khoản trong năm 2022 và có địa chỉ Email thuộc tên miền '@gmail.com'.
SELECT reader_id, full_name, email 
FROM Readers
WHERE created_at >= '2022-01-01' AND created_at <= '2022-12-31' AND email LIKE '%@gmail.com%';
-- Câu 3 (5đ): Hiển thị danh sách 5 cuốn sách có giá trị cao nhất, sắp xếp theo thứ tự giảm dần. Yêu cầu sử dụng LIMIT và OFFSET để bỏ qua 2 cuốn sách đắt nhất đầu tiên (lấy từ cuốn thứ 3 đến thứ 7).
SELECT * 
FROM Books
ORDER BY price DESC 
LIMIT 5
OFFSET 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)
-- Câu 1 (6đ): Viết truy vấn để hiển thị các thông tin gồm: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày trả. Chỉ hiển thị các đơn mượn chưa trả sách.
SELECT lr.loan_id, r.full_name, b.title, lr.borrow_date, lr.due_date
FROM Readers r
JOIN Loan_Records lr
ON r.reader_id = lr.reader_id
JOIN Books b
ON lr.book_id = b.book_id
WHERE return_date IS NULL;
-- Câu 2 (7đ): Tính tổng số lượng sách đang tồn kho (stock_quantity) của từng danh mục (category_name). Chỉ hiển thị những danh mục có tổng tồn kho lớn hơn 10.
SELECT c.category_name, SUM(stock_quantity) AS total_Categories
FROM Categories c 
JOIN Books b
ON c.category_id = b.category_id
GROUP BY  c.category_name 
HAVING total_Categories > 10;
-- Câu 3 (7đ): Tìm ra thông tin độc giả (full_name) có hạng thẻ là 'VIP' nhưng chưa từng mượn cuốn sách nào có giá trị lớn hơn 300.000 VNĐ.
SELECT full_name
FROM Readers 
JOIN Loan_Records 
ON Readers.reader_id = Loan_Records.reader_id
WHERE Readers.reader_id IN (SELECT reader_id FROM Membership_Details WHERE card_rank = 'VIP')
AND Loan_Records.book_id IN (SELECT book_id 
				FROM Books 
				WHERE price > 300000 
				AND book_id NOT IN (SELECT book_id 
									FROM Loan_Records)
);

-- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)
-- Câu 1 (5đ): Tạo một Composite Index đặt tên là idx_loan_dates trên bảng Loan_Records bao gồm hai cột: borrow_date và return_date để tăng tốc độ truy vấn lịch sử mượn.
CREATE INDEX idx_loan_dates  
ON Loan_Records(borrow_date,return_date );
-- Câu 2 (5đ): Tạo một View tên là vw_overdue_loans hiển thị: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày dự kiến trả. View này chỉ chứa các bản ghi mà ngày hiện tại (CURDATE) đã vượt quá ngày dự kiến trả và sách chưa được trả.
CREATE VIEW vw_overdue_loans 
AS
SELECT lr.loan_id, r.full_name, title, borrow_date
FROM Loan_Records lr
JOIN Readers r
ON lr.reader_id = r.reader_id
JOIN Books b
ON b.book_id = lr.book_id
WHERE due_date < NOW() AND return_date IS NULL;
SELECT * FROM vw_overdue_loans;

-- PHẦN 5: TRIGGER (15 ĐIỂM)
-- Câu 1 (10đ): Viết Trigger trg_after_loan_insert. Khi một phiếu mượn mới được thêm vào bảng Loan_Records, hãy tự động trừ số lượng tồn kho (stock_quantity) của cuốn sách tương ứng trong bảng Books đi 1 đơn vị.
DELIMITER $$
CREATE TRIGGER trg_after_loan_insert
AFTER INSERT 
ON Loan_Records
FOR EACH ROW
BEGIN
    UPDATE Books
    SET stock_quantity = stock_quantity - 1
    WHERE book_id = NEW.book_id;
END $$
DELIMITER ;

-- PHẦN 6: STORED PROCEDURE 
-- Câu 1 (7đ): Viết Procedure sp_check_availability nhận vào Mã sách (p_book_id). Procedure trả về thông báo qua tham số OUT p_message:
-- 'Hết hàng' nếu tồn kho = 0.
-- 'Sắp hết' nếu 0 < tồn kho <= 5.
-- 'Còn hàng' nếu tồn kho > 5.
DELIMITER $$
CREATE PROCEDURE sp_check_availability (IN p_book_id INT, OUT p_message TEXT)
BEGIN
	DECLARE save_stock_quantity INT;
    SELECT stock_quantity INTO save_stock_quantity
    FROM Books
    WHERE book_id = p_book_id;
    IF save_stock_quantity = 0 THEN 
		SET p_message = 'Hết hàng';
	ELSEIF save_stock_quantity > 0 AND save_stock_quantity <=5 THEN
		SET p_message = 'Sắp hết';
	ELSEIF save_stock_quantity > 5 THEN
		SET  p_message = 'Còn hàng';
	ELSE 
		SET p_message = 'Lỗi';
	END IF;
END $$
DELIMITER ; 





