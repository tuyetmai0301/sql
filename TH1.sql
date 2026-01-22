-- Bảng KhachHang
create TABLE KhachHang (
    IDKhachHang INT IDENTITY(1, 1) PRIMARY KEY, -- Khóa chính, tự tăng trưởng (start=1, step=1)
    HoTen NVARCHAR(100) NOT NULL,
    GioiTinh NVARCHAR(10),
    DiaChi NVARCHAR(255),
    Email VARCHAR(100) UNIQUE NOT NULL, -- UNIQUE cho Email
    SoDienThoai VARCHAR(15),
    -- Ràng buộc CHECK cho GioiTinh
    CONSTRAINT CK_GioiTinh CHECK (GioiTinh IN (N'Nam', N'Nữ')),
    -- Ràng buộc CHECK cho Email (phải có dấu @)
    CONSTRAINT CK_Email_AtSign CHECK (Email LIKE '%@%')
);

-- Bảng SanPham
CREATE TABLE SanPham (
    IDSanPham INT PRIMARY KEY, -- Khóa chính
    TenSP NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(MAX),
    DonGia DECIMAL(18, 2) CHECK (DonGia >= 0) -- Giá phải >= 0
);

-- Bảng DonHang
CREATE TABLE DonHang (
    IDDonHang INT PRIMARY KEY, -- Khóa chính
    IDKhachHang INT NOT NULL,
    NgayDatHang DATE NOT NULL,
    TongTien DECIMAL(18, 2) DEFAULT 0,
    -- Khóa ngoại liên kết với KhachHang
    FOREIGN KEY (IDKhachHang) REFERENCES KhachHang(IDKhachHang)
);

-- Bảng SP_DonHang (Chi tiết Đơn hàng)
CREATE TABLE SP_DonHang (
    IDDonHang INT NOT NULL,
    IDSanPham INT NOT NULL,
    SoLuong INT CHECK (SoLuong > 0), -- Số lượng phải > 0
    ThanhTien DECIMAL(18, 2) DEFAULT 0,
    -- Khóa chính kép
    PRIMARY KEY (IDDonHang, IDSanPham),
    -- Khóa ngoại liên kết với DonHang
    FOREIGN KEY (IDDonHang) REFERENCES DonHang(IDDonHang),
    -- Khóa ngoại liên kết với SanPham
    FOREIGN KEY (IDSanPham) REFERENCES SanPham(IdSanPham)
);

SET IDENTITY_INSERT KhachHang OFF -- Cho phép IDKhachHang tự tăng

INSERT INTO KhachHang (HoTen, GioiTinh, DiaChi, Email, SoDienThoai) VALUES
(N'Nguyễn Văn A', N'Nam', N'123 Đường ABC, Hà Nội', 'nguyenvana@gmail.com', '0912345678'),
(N'Trần Thị B', N'Nữ', N'456 Phố XYZ, TP.HCM', 'tranb@yahoo.com', '0987654321'),
(N'Lê Văn C', N'Nam', N'789 Làng DEF, Đà Nẵng', 'levanc@hotmail.com', '0901122334'),
(N'Phạm Thị D', N'Nữ', N'101 Hẻm GHI, Cần Thơ', 'phamd@vnn.vn', '0975432109'),
(N'Hoàng Văn E', N'Nam', N'202 Đại lộ JKL, Hải Phòng', 'hoange@fpt.vn', '0933445566');

INSERT INTO DonHang (IDDonHang, IDKhachHang, NgayDatHang) VALUES
(1, 1, '2025-10-15'), -- KH Nguyễn Văn A
(2, 2, '2025-10-16'), -- KH Trần Thị B
(3, 1, '2025-10-17'), -- KH Nguyễn Văn A
(4, 3, '2025-10-17'), -- KH Lê Văn C
(5, 4, '2025-10-18'); -- KH Phạm Thị D

INSERT INTO SanPham (IdSanPham, TenSP, MoTa, DonGia) VALUES
(101, N'Laptop Dell XPS', N'Laptop cao cấp, mỏng nhẹ', 25000000.00),
(102, N'Điện thoại Samsung S21', N'Điện thoại Android đời mới', 18000000.00),
(103, N'Chuột không dây Logitech', N'Phụ kiện máy tính', 350000.00),
(104, N'Bàn phím cơ AKKO', N'Bàn phím cho game thủ', 1500000.00),
(105, N'Màn hình LG 27inch', N'Màn hình 4K', 8000000.00);

INSERT INTO SP_DonHang (IDDonHang, IDSanPham, SoLuong) VALUES
-- Đơn hàng 1 (KH A)
(1, 101, 1), -- Laptop Dell
(1, 103, 2), -- Chuột
-- Đơn hàng 2 (KH B)
(2, 102, 1), -- Điện thoại
(2, 105, 1), -- Màn hình
-- Đơn hàng 3 (KH A)
(3, 104, 1), -- Bàn phím
(3, 103, 1), -- Chuột
(3, 105, 2), -- Màn hình
-- Đơn hàng 4 (KH C)
(4, 101, 2), -- Laptop
(4, 102, 1), -- Điện thoại
-- Đơn hàng 5 (KH D)
(5, 104, 3); -- Bàn phím

update x
set x.ThanhTien = x.SoLuong*y.DonGia
from SP_DonHang x
join SanPham y on x.IDSanPham = y.IDSanPham;

update dh
set dh.TongTien = SubQuery.TotalThanhTien from DonHang dh
join(
	select IDDonHang, sum(ThanhTien) as TotalThanhTien from SP_DonHang
	group by IDDonHang) as SubQuery on dh.IDDonHang = SubQuery.IDDonHang;














declare @IDDonHang int, @NgayDatHang date, @TongTien decimal(18,2);
declare @HoTen nvarchar(100) = N'Nguyễn Văn A';
declare @IDKhachHang int;
select @IDKhachHang = IDKhachHang from KhachHang 
where HoTen = @HoTen;
if (@IDKhachHang is null)
begin
    print N'Không tìm thấy họ tên khách hàng';
    return;
end;
declare DHCUR cursor for
select IDDonHang, NgayDatHang, TongTien 
from DonHang
where IDKhachHang = @IDKhachHang;
open DHCUR;
fetch next from DHCUR into @IDDonHang, @NgayDatHang, @TongTien;
print N'Thông tin đơn hàng của khách hàng: ' + @HoTen;
while(@@FETCH_STATUS = 0)
begin
    print 
        N'ID đơn: ' + cast(@IDDonHang as nvarchar(50)) + 
        N' | Ngày: ' + convert(varchar(10), @NgayDatHang, 103) +
        N' | Tổng tiền: ' + format(@TongTien, 'N0', 'vi-VN');
    fetch next from DHCUR into @IDDonHang, @NgayDatHang, @TongTien;
end;
close DHCUR;
deallocate DHCUR;


declare @TongChiTieu decimal(18,2) =0, @TienDonHang decimal(18,2); @HoTen nvarchar(100) = N'Nguyễn Văn A', @IDKhachHang int;
select @IDKhachHang = IDKhachHang from KhachHang 
where HoTen = @HoTen;
if (@IDKhachHang is null)
begin
    print N'Không tìm thấy khách hàng';
    return;
end;
declare TTCUR cursor for
select TongTien from DonHang
where IDKhachHang = @IDKhachHang;
open TTCUR;
fetch next from TTCUR into @TienDonHang;
while(@@FETCH_STATUS = 0)
begin
	set @TongChiTieu = @TongChiTieu + @TienDonHang;
	fetch next from TTCUR into @TienDonHang;
end
close TTCUR;
deallocate TTCUR;
print N'Tổng tiền của khách hàng ' + @HoTen +
	  N'đã chi tiêu: ' + format(@TongChiTieu, 'N0', 'vi_VN') + N'VND';



CREATE PROCEDURE sp_DoanhThuMoiNgay
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        NgayDatHang AS Ngay,
        SUM(TongTien) AS TongDoanhThu
    FROM DonHang
    GROUP BY NgayDatHang
    ORDER BY NgayDatHang;
END
GO

-- Thực thi thủ tục
EXEC sp_DoanhThuMoiNgay;


----
CREATE PROCEDURE sp_DoanhThuTheoNgay
    @NgayCanXem DATE
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        @NgayCanXem AS Ngay,
        ISNULL(SUM(TongTien), 0) AS TongDoanhThu
    FROM DonHang
    WHERE NgayDatHang = @NgayCanXem;
END
GO

-- Thực thi thủ tục (Ví dụ xem doanh thu ngày 2025-10-17)
EXEC sp_DoanhThuTheoNgay '2025-10-17';


-----
CREATE PROCEDURE sp_TongChiTieuKhachHang
    @IDKhachHang INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        KH.HoTen AS TenKhachHang,
        ISNULL(SUM(DH.TongTien), 0) AS TongChiTieu
    FROM KhachHang KH
    LEFT JOIN DonHang DH ON KH.IDKhachHang = DH.IDKhachHang
    WHERE KH.IDKhachHang = @IDKhachHang
    GROUP BY KH.HoTen;
END
GO

-- Thực thi thủ tục (Ví dụ xem tổng chi tiêu của KH có ID là 1 - Nguyễn Văn A)
EXEC sp_TongChiTieuKhachHang 1;


----
CREATE PROCEDURE sp_TongTienDonHang
    @IDDonHang INT,
    @TongTien DECIMAL(18, 2) OUTPUT -- Tham số đầu ra
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Lấy TongTien từ bảng DonHang
    SELECT @TongTien = TongTien
    FROM DonHang
    WHERE IDDonHang = @IDDonHang;
    
    -- Nếu không tìm thấy đơn hàng, trả về 0 hoặc NULL tùy thuộc vào yêu cầu
    IF @TongTien IS NULL
    BEGIN
        SET @TongTien = 0; 
    END
END
GO

-- Thực thi thủ tục và in kết quả
DECLARE @OutputTongTien DECIMAL(18, 2);
DECLARE @InputIDDonHang INT = 3; -- Ví dụ với IDDonHang = 3

EXEC sp_TongTienDonHang 
    @IDDonHang = @InputIDDonHang, 
    @TongTien = @OutputTongTien OUTPUT;

PRINT N'Tổng tiền của Đơn hàng ID = ' + CAST(@InputIDDonHang AS NVARCHAR(10)) + N' là: ' + FORMAT(@OutputTongTien, 'N0', 'vi-VN');

declare @Ngay date;
declare @TongDoanhThu decimal(18,2);
declare DT cursor for
select NgayDatHang, sum(TongTien) as TongDoanhThu from DonHang
group by NgayDatHang
open DT
fetch next from DT into @Ngay, @TongDoanhThu;
print N'Báo cáo doanh thu hằng ngày'
while (@@FETCH_STATUS = 0)
begin
	print N' Ngày: ' +convert(varchar(10), @Ngay,103)+
		 N' | Doanh thu: ' + format(@TongDoanhThu, 'N0', 'vi_VN') + N'VND';
	fetch next from DT into @Ngay, @TongDoanhThu;
end
close DT;
deallocate DT;

--viet 1 con tro cho biet so don hang cua moi khach hang, in ra ten cua nhung khach hang co so don hang nhieu nhat
DECLARE @HoTen NVARCHAR(100);
DECLARE @SoDonHang INT;
DECLARE @MaxDonHang INT = 0;
DECLARE @KhachMax NVARCHAR(100);

DECLARE SDH CURSOR FOR
SELECT 
    KH.HoTen,
    COUNT(DH.IDDonHang) AS SoDonHang
FROM KhachHang KH
JOIN DonHang DH ON KH.IDKhachHang = DH.IDKhachHang
GROUP BY KH.HoTen
ORDER BY KH.HoTen;

OPEN SDH;

FETCH NEXT FROM SDH INTO @HoTen, @SoDonHang;

PRINT N' BÁO CÁO SỐ ĐƠN HÀNG CỦA MỖI KHÁCH HÀNG ';

WHILE @@FETCH_STATUS = 0
BEGIN
    -- In thông tin từng khách hàng
    PRINT N'Khách hàng: ' + @HoTen +
          N' | Số đơn hàng: ' + CAST(@SoDonHang AS NVARCHAR(10));

    -- Tìm khách hàng có số đơn nhiều nhất
    IF @SoDonHang > @MaxDonHang
    BEGIN
        SET @MaxDonHang = @SoDonHang;
        SET @KhachMax = @HoTen;
    END

    FETCH NEXT FROM SDH INTO @HoTen, @SoDonHang;
END

CLOSE SDH;
DEALLOCATE SDH;
PRINT N'Khách hàng có số đơn hàng lớn nhất: ' + @KhachMax +
      N' | Tổng đơn: ' + CAST(@MaxDonHang AS NVARCHAR(10));
