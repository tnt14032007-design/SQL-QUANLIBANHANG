CREATE DATABASE QUANLIBANHANG;
GO
USE QUANLIBANHANG;
GO

--- 1. Bảng KHACHHANG
CREATE TABLE KHACHHANG
(
	MAKHACHHANG VARCHAR(10) NOT NULL,
	TENCONGTY NVARCHAR(100) NOT NULL,
	TENGIAODICH NVARCHAR(50) NULL,
	DIACHI NVARCHAR(150) NOT NULL,
	EMAIL VARCHAR(100) NULL,
	DIENTHOAI VARCHAR(20) NOT NULL,
	FAX VARCHAR(20) NULL,
	CONSTRAINT PK_KHACHHANG PRIMARY KEY (MAKHACHHANG),
	CONSTRAINT UQ_KH_EMAIL UNIQUE (EMAIL),
	CONSTRAINT CK_KH_EMAIL CHECK (EMAIL LIKE '%@%'),
	CONSTRAINT CK_KH_DIENTHOAI CHECK (DIENTHOAI LIKE '0%' AND DIENTHOAI NOT LIKE '%[^0-9]%')
);
GO

--- 2. Bảng NHANVIEN
CREATE TABLE NHANVIEN
(
	MANHANVIEN VARCHAR(10) NOT NULL,
	HO NVARCHAR(50) NOT NULL,
	TEN NVARCHAR(20) NOT NULL,
	NGAYSINH DATE NULL,
	NGAYLAMVIEC DATE NOT NULL CONSTRAINT DF_NV_NGAYLAMVIEC DEFAULT GETDATE(),
	DIACHI NVARCHAR(150) NOT NULL,
	DIENTHOAI VARCHAR(20) NOT NULL,
	LUONGCOBAN DECIMAL(12,2) NOT NULL,
	PHUCAP DECIMAL(12,2) NULL CONSTRAINT DF_NV_PHUCAP DEFAULT 0,
	CONSTRAINT PK_NHANVIEN PRIMARY KEY (MANHANVIEN),
	CONSTRAINT CK_NV_NGAYSINH CHECK (NGAYSINH < GETDATE()),
	CONSTRAINT CK_NV_DIENTHOAI CHECK (DIENTHOAI LIKE '0%' AND DIENTHOAI NOT LIKE '%[^0-9]%'),
	CONSTRAINT CK_NV_LUONGCOBAN CHECK (LUONGCOBAN >= 0),
	CONSTRAINT CK_NV_PHUCAP CHECK (PHUCAP >= 0)
);
GO

--- 3. Bảng NHACUNGCAP
CREATE TABLE NHACUNGCAP
(
	MACONGTY VARCHAR(10) NOT NULL,
	TENCONGTY NVARCHAR(100) NOT NULL,
	TENGIAODICH NVARCHAR(50) NULL,
	DIACHI NVARCHAR(150) NOT NULL,
	DIENTHOAI VARCHAR(20) NOT NULL,
	FAX VARCHAR(20) NULL,
	EMAIL VARCHAR(100) NULL,
	CONSTRAINT PK_NHACUNGCAP PRIMARY KEY (MACONGTY),
	CONSTRAINT CK_NCC_DIENTHOAI CHECK (DIENTHOAI LIKE '0%' AND DIENTHOAI NOT LIKE '%[^0-9]%'),
	CONSTRAINT UQ_NCC_EMAIL UNIQUE (EMAIL),
	CONSTRAINT CK_NCC_EMAIL CHECK (EMAIL LIKE '%@%._%')
);
GO

--- 4. Bảng LOAIHANG
CREATE TABLE LOAIHANG
(
	MALOAIHANG VARCHAR(10) NOT NULL,
	TENLOAIHANG NVARCHAR(50) NOT NULL,
	CONSTRAINT PK_LOAIHANG PRIMARY KEY (MALOAIHANG),
	CONSTRAINT UQ_LH_TENLOAIHANG UNIQUE (TENLOAIHANG)
);
GO

--- 5. Bảng MATHANG
CREATE TABLE MATHANG
(
	MAHANG VARCHAR(10) NOT NULL,
	TENHANG NVARCHAR(100) NOT NULL,
	MACONGTY VARCHAR(10) NOT NULL,
	MALOAIHANG VARCHAR(10) NOT NULL,
	SOLUONG DECIMAL(10,2) CONSTRAINT DF_MH_SOLUONG DEFAULT 0,
	DONVITINH NVARCHAR(20) NOT NULL,
	GIAHANG DECIMAL(12,2) NOT NULL,
	CONSTRAINT PK_MATHANG PRIMARY KEY (MAHANG),
	CONSTRAINT FK_MATHANG_NHACUNGCAP FOREIGN KEY (MACONGTY) REFERENCES NHACUNGCAP(MACONGTY),
	CONSTRAINT FK_MATHANG_LOAIHANG FOREIGN KEY (MALOAIHANG) REFERENCES LOAIHANG(MALOAIHANG),
	CONSTRAINT CK_MH_SOLUONG CHECK (SOLUONG >= 0),
	CONSTRAINT CK_MH_GIAHANG CHECK (GIAHANG >= 0)
);
GO

--- 6. Bảng DONDATHANG
CREATE TABLE DONDATHANG
(
	SOHOADON VARCHAR(15) NOT NULL,
	MAKHACHHANG VARCHAR(10) NOT NULL,
	MANHANVIEN VARCHAR(10) NOT NULL,
	NGAYDATHANG DATETIME NOT NULL CONSTRAINT DF_DDH_NGAYDATHANG DEFAULT GETDATE(),
	NGAYGIAOHANG DATETIME NULL,
	NGAYCHUYENHANG DATETIME NULL,
	NOIGIAOHANG NVARCHAR(200) NOT NULL,
	CONSTRAINT PK_DONDATHANG PRIMARY KEY (SOHOADON),
	CONSTRAINT FK_DDH_KHACHHANG FOREIGN KEY (MAKHACHHANG) REFERENCES KHACHHANG(MAKHACHHANG),
	CONSTRAINT FK_DDH_NHANVIEN FOREIGN KEY (MANHANVIEN) REFERENCES NHANVIEN(MANHANVIEN),
	CONSTRAINT CK_DDH_NGAYGIAOHANG CHECK (NGAYGIAOHANG >= NGAYDATHANG),
	CONSTRAINT CK_DDH_NGAYCHUYENHANG CHECK (NGAYCHUYENHANG >= NGAYDATHANG)
);
GO

--- 7. Bảng CHITIETDATHANG
CREATE TABLE CHITIETDATHANG
(
	SOHOADON VARCHAR(15) NOT NULL,
	MAHANG VARCHAR(10) NOT NULL,
	GIABAN DECIMAL(12,2) NOT NULL,
	SOLUONG DECIMAL(10,2) CONSTRAINT DF_CTDH_SOLUONG DEFAULT 0,
	MUCGIAMGIA DECIMAL(5,2) NULL CONSTRAINT DF_CTDH_MUCGIAMGIA DEFAULT 0,
	CONSTRAINT PK_CHITIETDATHANG PRIMARY KEY (SOHOADON, MAHANG),
	CONSTRAINT FK_CTDH_DONDATHANG FOREIGN KEY (SOHOADON) REFERENCES DONDATHANG(SOHOADON),
	CONSTRAINT FK_CTDH_MATHANG FOREIGN KEY (MAHANG) REFERENCES MATHANG(MAHANG),
	CONSTRAINT CK_CTDH_GIABAN CHECK (GIABAN >= 0),
	CONSTRAINT CK_CTDH_SOLUONG CHECK (SOLUONG > 0),
	CONSTRAINT CK_CTDH_MUCGIAMGIA CHECK (MUCGIAMGIA >= 0 AND MUCGIAMGIA <= 100)
);
GO
--- a) Đặt DEFAULT SOLUONG = 1, MUCGIAMGIA = 0 (bảng CHITIETDATHANG)
-- Xóa DEFAULT cũ rồi thêm lại
ALTER TABLE CHITIETDATHANG DROP CONSTRAINT DF_CTDH_SOLUONG;
ALTER TABLE CHITIETDATHANG DROP CONSTRAINT DF_CTDH_MUCGIAMGIA;
GO
ALTER TABLE CHITIETDATHANG ADD CONSTRAINT DF_CTDH_SOLUONG DEFAULT 1 FOR SOLUONG;
ALTER TABLE CHITIETDATHANG ADD CONSTRAINT DF_CTDH_MUCGIAMGIA DEFAULT 0 FOR MUCGIAMGIA;
GO

--- b) DONDATHANG: ngày giao hàng, ngày chuyển hàng phải >= ngày đặt hàng
-- Xóa CHECK cũ rồi thêm lại
ALTER TABLE DONDATHANG DROP CONSTRAINT CK_DDH_NGAYGIAOHANG;
ALTER TABLE DONDATHANG DROP CONSTRAINT CK_DDH_NGAYCHUYENHANG;
GO
ALTER TABLE DONDATHANG ADD CONSTRAINT CK_DDH_NGAYGIAOHANG CHECK (NGAYGIAOHANG >= NGAYDATHANG);
ALTER TABLE DONDATHANG ADD CONSTRAINT CK_DDH_NGAYCHUYENHANG CHECK (NGAYCHUYENHANG >= NGAYDATHANG);
GO

--- c) NHANVIEN: vào làm khi đủ 18 tuổi và không quá 60 tuổi
ALTER TABLE NHANVIEN
	ADD CONSTRAINT CK_NV_TUOILAMVIEC
	CHECK (NGAYLAMVIEC >= DATEADD(YEAR, 18, NGAYSINH)
	   AND NGAYLAMVIEC <= DATEADD(YEAR, 60, NGAYSINH));
GO

--- d) Xóa khóa ngoại cũ
ALTER TABLE MATHANG       DROP CONSTRAINT FK_MATHANG_NHACUNGCAP;
ALTER TABLE MATHANG       DROP CONSTRAINT FK_MATHANG_LOAIHANG;
ALTER TABLE DONDATHANG    DROP CONSTRAINT FK_DDH_KHACHHANG;
ALTER TABLE DONDATHANG    DROP CONSTRAINT FK_DDH_NHANVIEN;
ALTER TABLE CHITIETDATHANG DROP CONSTRAINT FK_CTDH_DONDATHANG;
ALTER TABLE CHITIETDATHANG DROP CONSTRAINT FK_CTDH_MATHANG;
GO

--- d) Thêm lại khóa ngoại với ON DELETE CASCADE và ON UPDATE CASCADE
ALTER TABLE MATHANG
	ADD CONSTRAINT FK_MATHANG_NHACUNGCAP FOREIGN KEY (MACONGTY)
	REFERENCES NHACUNGCAP(MACONGTY) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE MATHANG
	ADD CONSTRAINT FK_MATHANG_LOAIHANG FOREIGN KEY (MALOAIHANG)
	REFERENCES LOAIHANG(MALOAIHANG) ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE DONDATHANG
	ADD CONSTRAINT FK_DDH_KHACHHANG FOREIGN KEY (MAKHACHHANG)
	REFERENCES KHACHHANG(MAKHACHHANG) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE DONDATHANG
	ADD CONSTRAINT FK_DDH_NHANVIEN FOREIGN KEY (MANHANVIEN)
	REFERENCES NHANVIEN(MANHANVIEN) ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE CHITIETDATHANG
	ADD CONSTRAINT FK_CTDH_DONDATHANG FOREIGN KEY (SOHOADON)
	REFERENCES DONDATHANG(SOHOADON) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE CHITIETDATHANG
	ADD CONSTRAINT FK_CTDH_MATHANG FOREIGN KEY (MAHANG)
	REFERENCES MATHANG(MAHANG) ON DELETE CASCADE ON UPDATE CASCADE;
GO

---Nhập dữ liệu----

SET DATEFORMAT dmy;
GO

INSERT INTO KHACHHANG (MAKHACHHANG, TENCONGTY, TENGIAODICH, DIACHI, EMAIL, DIENTHOAI, FAX)
VALUES
('KH01', N'Siêu thị Co.op Hải Châu',     N'CoopHaiChau', N'12 Lê Duẩn, Hải Châu, Đà Nẵng',                  'coophaichau@gmail.com', '0905123401', '0236382001'),
('KH02', N'Cửa hàng Tiện lợi An Phú',    N'AnPhu',       N'25 Trần Phú, Hải Châu, Đà Nẵng',                 'anphu@gmail.com',       '0935123402', '0236382002'),
('KH03', N'Nhà hàng Hương Biển',         N'HuongBien',   N'8 Võ Nguyên Giáp, Sơn Trà, Đà Nẵng',             'huongbien@yahoo.com',   '0914123403', NULL),
('KH04', N'Quán cà phê Góc Phố',         N'GocPho',      N'101 Điện Biên Phủ, Thanh Khê, Đà Nẵng',          'gocpho@gmail.com',      '0987123404', NULL),
('KH05', N'Công ty TNHH Minh Phát',      N'MinhPhat',    N'27 Nguyễn Huệ, Quận 1, TP Hồ Chí Minh',          'minhphat@gmail.com',    '0908123405', '0283812005'),
('KH06', N'Siêu thị Mini Bình Minh',     N'BinhMinh',    N'66 Lý Thường Kiệt, Quận 10, TP Hồ Chí Minh',     'binhminh@yahoo.com',    '0976123406', NULL),
('KH07', N'Đại lý Thực phẩm Tam Kỳ',     N'TamKy',       N'15 Hùng Vương, Tam Kỳ, Quảng Nam',               'tamky@gmail.com',       '0369123407', NULL),
('KH08', N'Khách sạn Hội An Xanh',       N'HoiAnXanh',   N'3 Trần Hưng Đạo, Hội An, Quảng Nam',             'hoianxanh@gmail.com',   '0398123408', '0235383008'),
('KH09', N'Trường Mầm non Hoa Sen',      N'HoaSen',      N'210 Tôn Đức Thắng, Liên Chiểu, Đà Nẵng',         'hoasen@gmail.com',      '0845123409', NULL),
('KH10', N'Căn tin Đại học Bách Khoa',   N'CanTinBK',    N'54 Nguyễn Lương Bằng, Liên Chiểu, Đà Nẵng',      'cantinbk@yahoo.com',    '0792123410', NULL);
GO

INSERT INTO NHANVIEN (MANHANVIEN, HO, TEN, NGAYSINH, NGAYLAMVIEC, DIACHI, DIENTHOAI, LUONGCOBAN, PHUCAP)
VALUES
('NV01', N'Nguyễn', N'Văn An',      '15/01/1990', '01/03/2015', N'12 Lê Duẩn, Đà Nẵng',              '0905200001', 8000000,  500000),
('NV02', N'Trần',   N'Thị Bình',    '20/06/1993', '15/04/2018', N'25 Trần Phú, Đà Nẵng',             '0905200002', 7500000,  400000),
('NV03', N'Lê',     N'Hoàng Cường', '10/01/1988', '01/08/2012', N'8 Ông Ích Khiêm, Đà Nẵng',        '0905200003', 9000000,  700000),
('NV04', N'Phạm',   N'Thị Dung',    '25/08/1995', '10/05/2019', N'101 Điện Biên Phủ, Đà Nẵng',      '0905200004', 7000000,  300000),
('NV05', N'Võ',     N'Minh Tuấn',   '05/12/1992', '20/09/2017', N'27 Nguyễn Huệ, Đà Nẵng',          '0905200005', 8200000,  500000),
('NV06', N'Đặng',   N'Thị Hà',      '14/02/1998', '01/03/2020', N'66 Lý Thường Kiệt, Đà Nẵng',      '0905200006', 6800000,  200000),
('NV07', N'Bùi',    N'Văn Long',    '30/07/1987', '15/06/2011', N'15 Hùng Vương, Đà Nẵng',          '0905200007', 9500000,  800000),
('NV08', N'Ngô',    N'Thị Yến',     '11/11/1996', '05/01/2021', N'3 Trần Hưng Đạo, Đà Nẵng',        '0905200008', 6500000,  0),
('NV09', N'Đoàn',   N'Văn Phú',     '02/04/1984', '12/02/2008', N'210 Tôn Đức Thắng, Đà Nẵng',      '0905200009', 10000000, 1000000),
('NV10', N'Lý',     N'Thị Kim',     '18/09/2001', '20/08/2023', N'88 Cách Mạng Tháng Tám, Đà Nẵng', '0905200010', 6000000,  100000);
GO

INSERT INTO NHACUNGCAP (MACONGTY, TENCONGTY, TENGIAODICH, DIACHI, DIENTHOAI, FAX, EMAIL)
VALUES
('NCC01', N'Công ty Sữa Miền Trung',           N'SuaMienTrung',   N'12 Nguyễn Văn Linh, Đà Nẵng',       '0236381001', '0236381101', 'lienhe@suamientrung.vn'),
('NCC02', N'Công ty Thực phẩm Mì Việt',        N'MiViet',         N'45 Lý Thường Kiệt, TP Hồ Chí Minh', '0283811002', '0283811102', 'info@miviet.vn'),
('NCC03', N'Công ty Dầu ăn Tường An',          N'TuongAn',        N'8 Nguyễn Huệ, TP Hồ Chí Minh',      '0283811003', '0283811103', 'sales@tuongan.vn'),
('NCC04', N'Công ty Gạo Quảng Nam',            N'GaoQuangNam',    N'15 Hùng Vương, Quảng Nam',          '0235381004', '0235381104', 'gao@quangnam.vn'),
('NCC05', N'Công ty Gia vị Nam Ngư',           N'NamNgu',         N'27 Trần Hưng Đạo, TP Hồ Chí Minh',  '0283811005', '0283811105', 'cskh@namngu.vn'),
('NCC06', N'Công ty Hóa mỹ phẩm Á Châu',       N'AChau',          N'66 Điện Biên Phủ, TP Hồ Chí Minh',  '0283811006', '0283811106', 'hoamypham@achau.vn'),
('NCC07', N'Công ty Gia dụng Đà Nẵng',         N'GiaDungDN',      N'101 Ông Ích Khiêm, Đà Nẵng',        '0236381007', '0236381107', 'giadung@danang.vn'),
('NCC08', N'Công ty Cà phê Cao Nguyên',        N'CaPheCaoNguyen', N'3 Phan Châu Trinh, Đà Nẵng',        '0236381008', '0236381108', 'caphe@caonguyen.vn'),
('NCC09', N'Công ty Nước giải khát Quảng Nam', N'NuocGiaiKhat',   N'210 Phan Bội Châu, Quảng Nam',      '0235381009', '0235381109', 'ngk@quangnam.vn'),
('NCC10', N'Công ty Bánh kẹo Hải Vân',         N'BanhKeoHaiVan',  N'88 Tôn Đức Thắng, Đà Nẵng',         '0236381010', '0236381110', 'banhkeo@haivan.vn');
GO

INSERT INTO LOAIHANG (MALOAIHANG, TENLOAIHANG)
VALUES
('LH01', N'Sữa và chế phẩm từ sữa'),
('LH02', N'Mì và thực phẩm khô'),
('LH03', N'Dầu ăn và gia vị'),
('LH04', N'Gạo và ngũ cốc'),
('LH05', N'Đồ uống'),
('LH06', N'Bánh kẹo'),
('LH07', N'Hóa phẩm giặt tẩy'),
('LH08', N'Đồ dùng nhà bếp'),
('LH09', N'Chăm sóc cá nhân'),
('LH10', N'Văn phòng phẩm');
GO

INSERT INTO MATHANG (MAHANG, TENHANG, MACONGTY, MALOAIHANG, SOLUONG, DONVITINH, GIAHANG)
VALUES
('MH01', N'Sữa tươi Vinamilk 1L',          'NCC01', 'LH01', 500,  N'Hộp',  32000),
('MH02', N'Mì Hảo Hảo tôm chua cay',       'NCC02', 'LH02', 2000, N'Gói',  4500),
('MH03', N'Dầu ăn Simply 1L',              'NCC03', 'LH03', 300,  N'Chai', 58000),
('MH04', N'Gạo ST25 túi 5kg',              'NCC04', 'LH04', 49,   N'Túi',  135000),
('MH05', N'Nước mắm Nam Ngư 500ml',        'NCC05', 'LH03', 350,  N'Chai', 38000),
('MH06', N'Bột giặt OMO 3kg',              'NCC06', 'LH07', 150,  N'Túi',  165000),
('MH07', N'Nước rửa chén Sunlight 750g',   'NCC06', 'LH07', 270,  N'Chai', 42000),
('MH08', N'Cà phê G7 hộp 21 gói',          'NCC08', 'LH05', 230,  N'Hộp',  62000),
('MH09', N'Trà xanh Không Độ 455ml',       'NCC09', 'LH05', 760,  N'Chai', 10000),
('MH10', N'Bánh Oreo 137g',                'NCC10', 'LH06', 480,  N'Gói',  18000);
GO

INSERT INTO DONDATHANG (SOHOADON, MAKHACHHANG, MANHANVIEN, NGAYDATHANG, NGAYGIAOHANG, NGAYCHUYENHANG, NOIGIAOHANG)
VALUES
('HD001', 'KH01', 'NV01', '01/09/2026', '05/09/2026', '02/09/2026', N'12 Lê Duẩn, Hải Châu, Đà Nẵng'),
('HD002', 'KH02', 'NV02', '03/09/2026', '08/09/2026', '04/09/2026', N'25 Trần Phú, Hải Châu, Đà Nẵng'),
('HD003', 'KH03', 'NV03', '05/09/2026', '10/09/2026', '06/09/2026', N'99 Nguyễn Văn Linh, Hải Châu, Đà Nẵng'),
('HD004', 'KH04', 'NV04', '10/09/2026', '14/09/2026', '11/09/2026', N'101 Điện Biên Phủ, Thanh Khê, Đà Nẵng'),
('HD005', 'KH05', 'NV05', '15/09/2026', '20/09/2026', '16/09/2026', N'27 Nguyễn Huệ, Quận 1, TP Hồ Chí Minh'),
('HD006', 'KH06', 'NV06', '20/09/2026', '25/09/2026', '21/09/2026', N'99 Nguyễn Văn Linh, Hải Châu, Đà Nẵng'),
('HD007', 'KH07', 'NV07', '25/09/2026', NULL,         '26/09/2026', N'15 Hùng Vương, Tam Kỳ, Quảng Nam'),
('HD008', 'KH08', 'NV08', '30/09/2026', NULL,         NULL,         N'3 Trần Hưng Đạo, Hội An, Quảng Nam'),
('HD009', 'KH09', 'NV09', '05/10/2026', NULL,         NULL,         N'99 Nguyễn Văn Linh, Hải Châu, Đà Nẵng'),
('HD010', 'KH10', 'NV10', '08/10/2026', NULL,         NULL,         N'54 Nguyễn Lương Bằng, Liên Chiểu, Đà Nẵng');
GO

INSERT INTO CHITIETDATHANG (SOHOADON, MAHANG, GIABAN, SOLUONG, MUCGIAMGIA)
VALUES
('HD001', 'MH01', 38400,  10, 0),
('HD002', 'MH04', 162000, 2,  10),
('HD003', 'MH06', 198000, 1,  0),
('HD004', 'MH02', 5400,   30, 0),
('HD005', 'MH08', 74400,  3,  5),
('HD006', 'MH03', 69600,  4,  0),
('HD007', 'MH05', 45600,  5,  0),
('HD008', 'MH10', 21600,  12, 10),
('HD009', 'MH09', 12000,  24, 0),
('HD010', 'MH07', 50400,  6,  5);
GO

--- I. UPDATE ---

--- Câu 1
UPDATE DONDATHANG
SET NGAYCHUYENHANG = NGAYDATHANG
WHERE NGAYCHUYENHANG IS NULL;
GO

--- Câu 2
UPDATE MATHANG
SET SOLUONG = SOLUONG * 2
WHERE MACONGTY IN (SELECT MACONGTY
                   FROM NHACUNGCAP
                   WHERE TENCONGTY = N'Công ty Sữa Miền Trung');
GO

--- Câu 3
UPDATE d
SET d.NOIGIAOHANG = k.DIACHI
FROM DONDATHANG d
     INNER JOIN KHACHHANG k ON d.MAKHACHHANG = k.MAKHACHHANG
WHERE d.NOIGIAOHANG IS NULL;
GO

--- Câu 4
UPDATE k
SET k.DIACHI    = n.DIACHI,
    k.DIENTHOAI = n.DIENTHOAI,
    k.FAX       = n.FAX,
    k.EMAIL     = n.EMAIL
FROM KHACHHANG k
     INNER JOIN NHACUNGCAP n
        ON k.TENCONGTY = n.TENCONGTY
       AND k.TENGIAODICH = n.TENGIAODICH;
GO

--- Câu 5
UPDATE NHANVIEN
SET LUONGCOBAN = LUONGCOBAN * 1.5
WHERE MANHANVIEN IN (SELECT d.MANHANVIEN
                     FROM DONDATHANG d
                          INNER JOIN CHITIETDATHANG c ON d.SOHOADON = c.SOHOADON
                     WHERE YEAR(d.NGAYDATHANG) = 2022
                     GROUP BY d.MANHANVIEN
                     HAVING SUM(c.SOLUONG) > 100);
GO

--- Câu 6
UPDATE NHANVIEN
SET PHUCAP = LUONGCOBAN * 0.5
WHERE MANHANVIEN IN (SELECT TOP 1 WITH TIES d.MANHANVIEN
                     FROM DONDATHANG d
                          INNER JOIN CHITIETDATHANG c ON d.SOHOADON = c.SOHOADON
                     GROUP BY d.MANHANVIEN
                     ORDER BY SUM(c.SOLUONG) DESC);
GO

--- Câu 7
UPDATE nv
SET nv.LUONGCOBAN = nv.LUONGCOBAN * 0.75
FROM NHANVIEN nv
WHERE YEAR(nv.NGAYLAMVIEC) <= 2023
  AND NOT EXISTS (SELECT 1
                  FROM DONDATHANG d
                  WHERE d.MANHANVIEN = nv.MANHANVIEN
                    AND YEAR(d.NGAYDATHANG) = 2023);
GO
--- II. DELETE ---

--- Câu 1
DELETE FROM NHANVIEN
WHERE NGAYLAMVIEC < DATEADD(YEAR, -40, GETDATE());
GO
--- Câu 2
DELETE FROM DONDATHANG
WHERE YEAR(NGAYDATHANG) < 2010;
GO

--- Câu 3
DELETE FROM LOAIHANG
WHERE MALOAIHANG NOT IN (SELECT MALOAIHANG FROM MATHANG);
GO

--- Câu 4
DELETE FROM KHACHHANG
WHERE MAKHACHHANG NOT IN (SELECT MAKHACHHANG FROM DONDATHANG);
GO

--- Câu 5
DELETE FROM MATHANG
WHERE SOLUONG = 0
  AND MAHANG NOT IN (SELECT MAHANG FROM CHITIETDATHANG);
GO

--- TUẦN 8

---a.Cho biết danh sách các đối tác cung cấp hàng cho công ty
SELECT *
FROM NHACUNGCAP;
GO

---b.Mã hàng,tên hàng và số lượng của các mặt hàng hiện có trong công ty
SELECT MAHANG,TENHANG,SOLUONG
FROM MATHANG;
GO
---c.Họ tên và địa chỉ và năm bắt đầu làm việc của các nhân viên trong công ty
SELECT HO,TEN,DIACHI,YEAR(NGAYLAMVIEC) AS "Năm bắt đầu làm việc"
FROM NHANVIEN;
GO
---d.địa chỉ và điện thoại của nhà cung cấp có tên giao dịch VINAMILK là gì?(vì dữ liệu không có nhà cung cấp là vinamilk nên em dùng nhà cung cấp công ty sữa miền trung để thay thế)
SELECT DIACHI,DIENTHOAI
FROM NHACUNGCAP
WHERE TENCONGTY=N'Công ty sữa Miền Trung';
GO
---e.cho biết mã và tên của các mặt hàng có giá trị lớn hơn 100000 và số lượng hiện có ít hơn 50
SELECT MAHANG,TENHANG
FROM MATHANG
WHERE GIAHANG>100000 AND SOLUONG<50;
GO
---f.cho biết mỗi mặt hàng trong công ty do ai cung cấp
SELECT MAHANG, TENHANG,TENCONGTY
FROM MATHANG m,NHACUNGCAP n
WHERE n.MACONGTY=m.MACONGTY
GO
---g.công ty việt tiến đã cung cấp những mặt hàng nào(vì trong dữ liệu không có công ty việt tiến nêm em dùng công ty bánh kẹo hải vân để thay thế)
SELECT MAHANG,TENHANG
FROM MATHANG
WHERE MACONGTY IN (SELECT MACONGTY
						  FROM NHACUNGCAP
						  WHERE TENCONGTY=N'Công ty Bánh kẹo Hải Vân');
GO
---h.loại hàng thực phẩm do những công ty nào cung cấp và địa chỉ của các công ty đó là gì(vì không có dữ liệu thực phẩm nên em dùng dầu ăn và gia vị để thay thế)
SELECT DISTINCT lh.TENLOAIHANG,mh.TENHANG,ncc.TENCONGTY,ncc.DIACHI
FROM NHACUNGCAP ncc,MATHANG mh,LOAIHANG lh
WHERE ncc.MACONGTY=mh.MACONGTY AND mh.MALOAIHANG=lh.MALOAIHANG AND lh.TENLOAIHANG=N'dầu ăn và gia vị'
GO
---i.những khách hàng nào(tên giao dịch)đã đặt mua mặt hàng sữa hộp xyz của công ty
SELECT K.TENGIAODICH,m.TENHANG
FROM KHACHHANG k,CHITIETDATHANG c,MATHANG m,DONDATHANG d
WHERE k.MAKHACHHANG=d.MAKHACHHANG AND d.SOHOADON=c.SOHOADON AND c.MAHANG=m.MAHANG AND TENHANG=N'Sữa tươi Vinamilk 1L';
GO

---TUẦN 9

---j.Đơn đặt hàng số 1 do ai đặt và do nhân viên nào lập,thời gian và địa điểm
SELECT d.SOHOADON, k.TENCONGTY AS KhachHangDat, nv.HO + ' ' + nv.TEN AS NhanVienLap,
       d.NGAYGIAOHANG, d.NOIGIAOHANG
FROM DONDATHANG d, KHACHHANG k, NHANVIEN nv
WHERE d.MAKHACHHANG = k.MAKHACHHANG
  AND d.MANHANVIEN = nv.MANHANVIEN
  AND d.SOHOADON = 'HD001';
GO
---k.hãy cho biết số tiền lương mà công ty phải trả cho mỗi nhân viên là bao nhiêu(lương=lương cơ bản+phụ cấp)
SELECT MANHANVIEN, HO + ' ' + TEN AS HoTen,
       LUONGCOBAN + ISNULL(PHUCAP, 0) AS LUONG
FROM NHANVIEN;
GO
---l.Trong đơn đặt hàng số 3 đặt mua những mặt hàng nào và số tiền mà khách hàng cần phải trả cho mỗi mặt hàng là bao nhiêu
--- số tiền phải trả được tính theo công thức SOLUONG*GIABAN-SOLUONG*GIABAN*MUCGIAGIAM/100
SELECT c.SOHOADON, m.MAHANG, m.TENHANG,
       c.SOLUONG * c.GIABAN - c.SOLUONG * c.GIABAN * c.MUCGIAMGIA / 100 AS SOTIENPHAITRA
FROM CHITIETDATHANG c, MATHANG m
WHERE c.MAHANG = m.MAHANG
  AND c.SOHOADON = 'HD003';
GO
---m.Hãy cho biết những khách hàng nào lại là chính đối tác cung cấp hàng của công ty(tức là có cùng tên giao dịch)
SELECT DISTINCT k.MAKHACHHANG, k.TENCONGTY, k.TENGIAODICH
FROM KHACHHANG k
WHERE k.TENGIAODICH IN (SELECT TENGIAODICH 
						FROM NHACUNGCAP);
GO
---n.Trong công ty có những nhân viên nào cùng ngày sinh
SELECT MANHANVIEN, HO + ' ' + TEN AS HoTen, NGAYSINH
FROM NHANVIEN
WHERE NGAYSINH IN (SELECT NGAYSINH
                   FROM NHANVIEN
                   GROUP BY NGAYSINH
                   HAVING COUNT(*) > 1);
GO
---o.Những đơn hàng nào yêu cầu giao hàng ngay tại công ty đặt hàng và những đơn hàng đó của công ty nào
SELECT d.SOHOADON, k.TENCONGTY, d.NOIGIAOHANG
FROM DONDATHANG d, KHACHHANG k
WHERE d.MAKHACHHANG = k.MAKHACHHANG
  AND d.NOIGIAOHANG = k.DIACHI;
GO
---p.cho biết tên công ty , tên giao dịch,địa chỉ và điện thoại của các khách hàng và các nhà cung cấp hàng cho công ty
SELECT TENCONGTY, TENGIAODICH, DIACHI, DIENTHOAI
FROM KHACHHANG
UNION
SELECT TENCONGTY, TENGIAODICH, DIACHI, DIENTHOAI
FROM NHACUNGCAP;
GO
---q.Những mặt hàng nào chưa từng được khách hàng đặt mua
SELECT MAHANG, TENHANG
FROM MATHANG
WHERE MAHANG NOT IN (SELECT MAHANG
					 FROM CHITIETDATHANG);
GO
---r.Những nhân viên nào của công ty chưa từng lập bất kỳ một hóa đơn đặt hàng nào
SELECT MANHANVIEN, HO + ' ' + TEN AS HoTen
FROM NHANVIEN
WHERE MANHANVIEN NOT IN (SELECT MANHANVIEN 
						 FROM DONDATHANG);
GO

---TUẦN 10
---s.Những nhân viên nào của công ty có lương cơ bản cao nhất
SELECT *
FROM NHANVIEN
WHERE LUONGCOBAN =(SELECT MAX(LUONGCOBAN)
					FROM NHANVIEN);
GO
---t.Tổng số tiền mà khách hàng phải trả cho mỗi đơn đặt hàng là bao nhiêu? 
SELECT SOHOADON,SUM(SOLUONG * GIABAN - SOLUONG * GIABAN * MUCGIAMGIA / 100) AS TONGTIEN
FROM CHITIETDATHANG
GROUP BY SOHOADON;
GO

---u.Trong năm 2003, những mặt hàng nào chỉ được đặt mua đúng một lần
SELECT m.MAHANG, m.TENHANG
FROM MATHANG m, CHITIETDATHANG c, DONDATHANG d
WHERE m.MAHANG = c.MAHANG
  AND c.SOHOADON = d.SOHOADON
  AND YEAR(d.NGAYDATHANG) = 2026 ---Dùng năm 2026 thay cho năm 2003
GROUP BY m.MAHANG, m.TENHANG
HAVING COUNT(*) = 1;
GO

---v.Hãy cho biết mỗi một khách hàng đã phải bỏ ra bao nhiêu tiền để đặt mua hàng của công ty?
SELECT k.MAKHACHHANG, k.TENCONGTY,SUM(c.SOLUONG * c.GIABAN - c.SOLUONG * c.GIABAN * c.MUCGIAMGIA / 100) AS TONGTIEN
FROM KHACHHANG k, DONDATHANG d, CHITIETDATHANG c
WHERE k.MAKHACHHANG = d.MAKHACHHANG
  AND d.SOHOADON = c.SOHOADON
GROUP BY k.MAKHACHHANG, k.TENCONGTY;
GO

---w.Mỗi một nhân viên của công ty đã lập  bao nhiêu đơn đặt hàng (nếu nhân viên chưa hề lập một hoá đơn nào thì cho kết quả là 0) 
SELECT nv.MANHANVIEN, nv.HO + ' ' + nv.TEN AS HoTen,COUNT(d.SOHOADON) AS SODONDATHANG
FROM NHANVIEN nv LEFT JOIN DONDATHANG d ON nv.MANHANVIEN = d.MANHANVIEN
GROUP BY nv.MANHANVIEN, nv.HO, nv.TEN;
GO

---x.Cho biết tổng số tiền hàng mà cửa hàng thu được trong mỗi tháng của năm 2003 (thời được gian tính theo ngày đặt hàng). 
SELECT MONTH(d.NGAYDATHANG) AS THANG,SUM(c.SOLUONG * c.GIABAN - c.SOLUONG * c.GIABAN * c.MUCGIAMGIA / 100) AS TONGTIEN
FROM DONDATHANG d, CHITIETDATHANG c
WHERE d.SOHOADON = c.SOHOADON
  AND YEAR(d.NGAYDATHANG) = 2026 --- dùng 2026 để thay thế
GROUP BY MONTH(d.NGAYDATHANG)
GO

---y.Hãy cho biết tổng số tiền lời mà công ty thu  được từ mỗi mặt hàng trong năm 2003. 
SELECT m.MAHANG, m.TENHANG,SUM(c.SOLUONG * c.GIABAN - c.SOLUONG * c.GIABAN * c.MUCGIAMGIA / 100 - c.SOLUONG * m.GIAHANG) AS TIENLOI
FROM MATHANG m, CHITIETDATHANG c, DONDATHANG d
WHERE m.MAHANG = c.MAHANG
  AND c.SOHOADON = d.SOHOADON
  AND YEAR(d.NGAYDATHANG) = 2026 --- dùng năm 2026 để thay thế
GROUP BY m.MAHANG, m.TENHANG;
GO

---z.Hãy cho biết tổng số lượng hàng của mỗi mặt hàng mà công ty đã có (tổng số lượng hàng hiện có và đã bán).
SELECT m.MAHANG, m.TENHANG,m.SOLUONG + ISNULL(SUM(c.SOLUONG), 0)AS TONGSOLUONG
FROM MATHANG m LEFT JOIN CHITIETDATHANG c
     ON m.MAHANG = c.MAHANG
GROUP BY m.MAHANG, m.TENHANG, m.SOLUONG;
GO 
------- TUẦN 11 --------
---1)Tạo thủ tục lưu trữ để thông qua thủ tục này có thể bổ sung thêm một bản ghi mới cho bảng MATHANG
---(thủ tục phải thực hiện kiểm tra tính hợp lệ của dữ liệu cần bổ sung: không trùng khoá chính và đảm bảo toàn vẹn tham chiếu)
CREATE PROC prTHEMMATHANG
	@mahang VARCHAR(10) ,
	@tenhang NVARCHAR(100) ,
	@macongty VARCHAR(10) ,
	@maloaihang VARCHAR(10) ,
	@soluong DECIMAL(10,2) ,
	@donvitinh NVARCHAR(20) ,
	@giahang DECIMAL(12,2)
AS
BEGIN
	if (select count(*) from MATHANG where MAHANG = @mahang) > 0
    print N'Lỗi: mã hàng ' + @mahang + N' đã tồn tại (trùng khóa chính)'
else if (select count(*) from NHACUNGCAP where MACONGTY = @macongty) = 0
    print N'Lỗi: mã công ty ' + @macongty + N' không tồn tại trong bảng NHACUNGCAP'
else if (select count(*) from LOAIHANG where MALOAIHANG = @maloaihang) = 0
    print N'Lỗi: mã loại hàng ' + @maloaihang + N' không tồn tại trong bảng LOAIHANG'
else
begin
    insert into MATHANG (MAHANG, TENHANG, MACONGTY, MALOAIHANG, SOLUONG, DONVITINH, GIAHANG)
    values (@mahang, @tenhang, @macongty, @maloaihang, @soluong, @donvitinh, @giahang)
    print N'Đã thêm mặt hàng ' + @mahang + N' thành công'
end
END
GO
exec prTHEMMATHANG'MH11', N'Sữa chua Vinamilk', 'NCC01', 'LH01', 100, N'Hộp', 6000
exec prTHEMMATHANG 'MH01', N'Sữa chua Vinamilk', 'NCC01', 'LH01', 100, N'Hộp', 6000
exec prTHEMMATHANG 'MH12', N'Sữa tươi TH', 'NCC99', 'LH01', 50, N'Hộp', 8000
exec prTHEMMATHANG 'MH13', N'Nước ngọt Coca', 'NCC01', 'LH99', 80, N'Chai', 10000

---2)Tạo thủ tục lưu trữ có chức năng thống kê tổng số lượng hàng bán được của một mặt hàng có mã bất kỳ 
---(mã mặt hàng cần thống kê là tham số của thủ tục). 
create proc tktongsoluongban
    @mahang varchar(10)
as
BEGIN
    if  (select count(*) from MATHANG where MAHANG = @mahang)=0
        print N'Lỗi: mã hàng ' + @mahang + N' không tồn tại trong bảng MATHANG'
    else
       select mh.MAHANG, mh.TENHANG,
       isnull(sum(ct.SOLUONG), 0) as TONGSOLUONGBAN
        from MATHANG mh left join CHITIETDATHANG ct on mh.MAHANG = ct.MAHANG
        where mh.MAHANG = @mahang
        group by mh.MAHANG, mh.TENHANG
END
GO
exec tktongsoluongban 'MH01'
exec tktongsoluongban 'MH11'
exec tktongsoluongban 'MH99'

---Viết hàm trả về một bảng trong đó cho biết tổng số lượng hàng bán được của mỗi mặt hàng.
---Sử dụng hàm này để thống kê xem tổng số lượng hàng (hiện có và đã bán) của mỗi mặt hàng là bao nhiêu.
create function fnTongSoLuongBan()
returns table
as
return
(
    select mh.MAHANG,
           mh.SOLUONG as soluonghienco,
           isnull(sum(ct.SOLUONG), 0) as TONGSOLUONGBAN,
           mh.SOLUONG + isnull(sum(ct.SOLUONG), 0) as TONGSOLUONG
    from MATHANG mh left join CHITIETDATHANG ct on mh.MAHANG = ct.MAHANG
    group by mh.MAHANG, mh.SOLUONG
)
GO
select * from dbo.fnTongSoLuongBan()
GO

----TUẦN 12,13----
--- 1. TRIGGER cho bảng CHITIETDATHANG
--- 1a. Khi INSERT: đủ hàng thì cho thêm và giảm tồn kho, ngược lại hủy thao tác
--- (gom tổng số lượng bán theo từng mặt hàng để lệnh insert nhiều dòng cùng mặt hàng vẫn đúng)
create or alter trigger trg_CTDH_Insert
on CHITIETDATHANG
after insert
as
begin
    --- có mặt hàng nào tổng số lượng bán vượt quá tồn kho không?
    if exists (select *
               from MATHANG m
                    join (select MAHANG, sum(SOLUONG) as tongBan
                          from inserted
                          group by MAHANG) t on m.MAHANG = t.MAHANG
               where m.SOLUONG < t.tongBan)
    begin
        raiserror(N'Lỗi: số lượng tồn kho không đủ để bán', 16, 1)
        rollback transaction
    end
    else
        --- đủ hàng: giảm tồn kho
        update MATHANG
        set SOLUONG = SOLUONG - (select sum(i.SOLUONG) from inserted i where i.MAHANG = MATHANG.MAHANG)
        where MAHANG in (select MAHANG from inserted)
end
GO

--- 1b. Khi UPDATE số lượng bán:
---     số lượng mới phải >= 1 và không vượt quá số lượng có thể bán
---     (số có thể bán = tồn kho hiện tại + số lượng cũ đã bán, vì số cũ đã bị trừ khỏi kho)
---     deleted = dữ liệu cũ, inserted = dữ liệu mới
---     phần tăng thêm = số mới - số cũ; phần tăng thêm không được vượt quá tồn kho hiện tại
create or alter trigger trg_CTDH_Update
on CHITIETDATHANG
after update
as
begin
    if exists (select * from inserted where SOLUONG < 1)
       or exists (select *
                  from MATHANG m
                       join (select i.MAHANG, sum(i.SOLUONG - d.SOLUONG) as phanTang
                             from inserted i
                                  join deleted d on i.SOHOADON = d.SOHOADON and i.MAHANG = d.MAHANG
                             group by i.MAHANG) t on m.MAHANG = t.MAHANG
                  where t.phanTang > m.SOLUONG)
    begin
        raiserror(N'Lỗi: số lượng bán phải >= 1 và không vượt quá số lượng có thể bán', 16, 1)
        rollback transaction
    end
    else
        --- hợp lệ: tồn kho mới = tồn cũ + số bán cũ - số bán mới (tăng hoặc giảm tương ứng)
        update MATHANG
        set SOLUONG = SOLUONG - isnull((select sum(i.SOLUONG - d.SOLUONG)
                                        from inserted i
                                             join deleted d on i.SOHOADON = d.SOHOADON and i.MAHANG = d.MAHANG
                                        where i.MAHANG = MATHANG.MAHANG), 0)
        where MAHANG in (select MAHANG from inserted)
end
GO

--- 1c. Khi DELETE: cộng trả số lượng đã bán vào tồn kho của MATHANG
---- Đảm bảo số lượng hàng tồn kho được cập nhật chính xác sau khi xóa chi tiết đặt hàng. 
create or alter trigger trg_CTDH_Delete
on CHITIETDATHANG
after delete
as
begin
    update MATHANG
    set SOLUONG = SOLUONG + (select sum(d.SOLUONG) from deleted d where d.MAHANG = MATHANG.MAHANG)
    where MAHANG in (select MAHANG from deleted)
end
GO

--- 2. TRIGGER chỉ chấp nhận giá bán <= giá gốc (GIAHANG trong MATHANG)
create or alter trigger trg_CTDH_GiaBan
on CHITIETDATHANG
after insert, update
as
begin
    if exists (select *
               from inserted i join MATHANG m on i.MAHANG = m.MAHANG
               where i.GIABAN > m.GIAHANG)
    begin
        raiserror(N'Lỗi: giá bán không được lớn hơn giá gốc của mặt hàng', 16, 1)
        rollback transaction
    end
end
GO

--- 3. TRANSACTION thêm một đơn đặt hàng gồm DONDATHANG và nhiều dòng CHITIETDATHANG
--- Thành công hết thì COMMIT, bất kỳ bước nào lỗi (trigger báo lỗi, vi phạm khóa/ràng buộc...) thì ROLLBACK toàn bộ

--- Trường hợp 1: tất cả thao tác thành công, trigger chấp nhận -> COMMIT
--- Đơn HD011: hợp lệ
begin try
    begin transaction
        insert into DONDATHANG (SOHOADON, MAKHACHHANG, MANHANVIEN, NOIGIAOHANG)
        values ('HD011', 'KH01', 'NV01', N'12 Lê Duẩn, Hải Châu, Đà Nẵng')

        insert into CHITIETDATHANG (SOHOADON, MAHANG, GIABAN, SOLUONG, MUCGIAMGIA)
        values ('HD011', 'MH01', 30000, 10, 0)

        insert into CHITIETDATHANG (SOHOADON, MAHANG, GIABAN, SOLUONG, MUCGIAMGIA)
        values ('HD011', 'MH02', 4000, 50, 0)
    commit transaction
    print N'Thêm đơn HD011 thành công (COMMIT)'
end try
begin catch
    if @@trancount > 0
        rollback transaction
    print N'Thêm đơn HD011 thất bại, đã ROLLBACK: ' + error_message()
end catch
GO

--- Trường hợp 2: có lỗi ở một bước -> ROLLBACK toàn bộ (cả đơn hàng và các chi tiết đã thêm)
--- Đơn HD012: dòng thứ 2 bán 100 gạo nhưng tồn kho chỉ có 49 -> trigger báo lỗi -> ROLLBACK cả đơn và dòng MH01 đã thêm trước đó
begin try
    begin transaction
        insert into DONDATHANG (SOHOADON, MAKHACHHANG, MANHANVIEN, NOIGIAOHANG)
        values ('HD012', 'KH02', 'NV02', N'25 Trần Phú, Hải Châu, Đà Nẵng')

        insert into CHITIETDATHANG (SOHOADON, MAHANG, GIABAN, SOLUONG, MUCGIAMGIA)
        values ('HD012', 'MH01', 30000, 5, 0)

        insert into CHITIETDATHANG (SOHOADON, MAHANG, GIABAN, SOLUONG, MUCGIAMGIA)
        values ('HD012', 'MH04', 130000, 100, 0)
    commit transaction
    print N'Thêm đơn HD012 thành công (COMMIT)'
end try
begin catch
    if @@trancount > 0
        rollback transaction
    print N'Thêm đơn HD012 thất bại, đã ROLLBACK: ' + error_message()
end catch
GO