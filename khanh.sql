.

1.HÀM
1.1.Hàm tính tổng tiền hóa đơn theo mã hóa đơn.
CREATE FUNCTION fn_TongTienHoaDon(@MaHoaDon INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Tong DECIMAL(10,2);
    SELECT @Tong = SUM(ThanhTien)
    FROM ChiTietHoaDon
    WHERE MaHoaDon = @MaHoaDon;
    RETURN ISNULL(@Tong, 0);
END;

SELECT dbo.fn_TongTienHoaDon(1) AS TongTien_HD1;

1.2. Viết hàm tính tổng doanh thu trong ngày
CREATE FUNCTION fn_DoanhThuTrongNgay (@Ngay DATE)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Tong DECIMAL(10,2);
    SELECT @Tong = SUM(dbo.fn_TongTienHoaDon(MaHoaDon))
    FROM HoaDon
    WHERE CONVERT(DATE, NgayLap) = @Ngay;

    RETURN ISNULL(@Tong, 0);
END;

SELECT dbo.fn_DoanhThuTrongNgay('2026-01-10') AS DoanhThu_Ngay10;

2.VIEW
2.1.Tạo view hiển thị chi tiết hóa đơn
CREATE VIEW v_HoaDonChiTiet
AS
SELECT 
    h.MaHoaDon,
    h.NgayLap,
    t.TenThucUong,
    c.SoLuong,
    c.DonGia,
    c.ThanhTien
FROM HoaDon h, ChiTietHoaDon c, ThucUong t
WHERE h.MaHoaDon = c.MaHoaDon
  AND c.MaThucUong = t.MaThucUong;
GO

SELECT * FROM v_HoaDonChiTiet;

2.2.View thống kê doanh thu theo tháng
CREATE VIEW v_DoanhThuTheoThang
AS
SELECT 
    MONTH(h.NgayLap) AS Thang,
    YEAR(h.NgayLap) AS Nam,
    SUM(dbo.fn_TongTienHoaDon(h.MaHoaDon)) AS TongDoanhThu
FROM HoaDon h
WHERE h.TrangThai = N'Đã thanh toán'
GROUP BY YEAR(h.NgayLap), MONTH(h.NgayLap);
GO

SELECT * FROM v_DoanhThuTheoThang;

3.THỦ TỤC (PROCEDURE)
3.1.Viết thủ tục thêm hóa đơn mới và chi tiết hóa đơn trong 1 giao dịch.
CREATE PROCEDURE sp_ThemHoaDon
    @NgayLap DATETIME,
    @MaNhanVien INT,
    @MaThucUong INT,
    @SoLuong INT,
    @DonGia DECIMAL(10,2)
AS
BEGIN
    BEGIN TRANSACTION;
    BEGIN TRY
        DECLARE @MaHoaDon INT;

        INSERT INTO HoaDon (NgayLap, MaNhanVien, TongTien)
        VALUES (@NgayLap, @MaNhanVien, 0);

        SET @MaHoaDon = SCOPE_IDENTITY();

        INSERT INTO ChiTietHoaDon (MaHoaDon, MaThucUong, SoLuong, DonGia)
        VALUES (@MaHoaDon, @MaThucUong, @SoLuong, @DonGia);

        UPDATE HoaDon
        SET TongTien = dbo.fn_TongTienHoaDon(@MaHoaDon)
        WHERE MaHoaDon = @MaHoaDon;

        COMMIT TRANSACTION;
        PRINT N'Thêm hóa đơn thành công!';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT N'Lỗi: Giao dịch thất bại!';
    END CATCH
END;
GO

-- Kiểm tra thủ tục:
EXEC sp_ThemHoaDon '2026-01-12', 1, 2, 2, 20000;
SELECT * FROM HoaDon;
SELECT * FROM ChiTietHoaDon;

3.2.Viết thủ tục xóa hóa đơn (kèm các chi tiết), nếu lỗi thì rollback
CREATE PROCEDURE sp_XoaHoaDon @MaHoaDon INT
AS
BEGIN
    BEGIN TRANSACTION;
    BEGIN TRY
        DELETE FROM ChiTietHoaDon WHERE MaHoaDon = @MaHoaDon;
        DELETE FROM HoaDon WHERE MaHoaDon = @MaHoaDon;
        COMMIT TRANSACTION;
        PRINT N'Xóa hóa đơn thành công!';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT N'Lỗi: Hủy giao dịch!';
    END CATCH
END;
GO

-- Kiểm tra thủ tục:
EXEC sp_XoaHoaDon 3;
SELECT * FROM HoaDon;

4.CON TRỎ (CURSOR)
4.1.Viết thủ tục dùng con trỏ để in tổng tiền từng hóa đơn trong ngày hôm nay
CREATE PROCEDURE sp_InTongTienHomNay
AS
BEGIN
    DECLARE @MaHoaDon INT, @Tong DECIMAL(10,2);

    DECLARE cur CURSOR FOR
    SELECT MaHoaDon FROM HoaDon 
    WHERE CONVERT(DATE, NgayLap) = CONVERT(DATE, GETDATE());

    OPEN cur;
    FETCH NEXT FROM cur INTO @MaHoaDon;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @Tong = dbo.fn_TongTienHoaDon(@MaHoaDon);
        PRINT N'Hóa đơn ' + CAST(@MaHoaDon AS NVARCHAR) +
              N' có tổng tiền: ' + CAST(@Tong AS NVARCHAR);
        FETCH NEXT FROM cur INTO @MaHoaDon;
    END

    CLOSE cur;
    DEALLOCATE cur;
END;
GO

--Kiểm tra:
EXEC sp_InTongTienHomNay;

4.2.Viết thủ tục dùng con trỏ để xóa hóa đơn cũ hơn 1 tháng (có transaction).
CREATE PROCEDURE sp_XoaHoaDonCuHon1Thang
AS
BEGIN
    BEGIN TRANSACTION;
    BEGIN TRY
        DECLARE @MaHoaDon INT;

        DECLARE cur CURSOR FOR
        SELECT MaHoaDon FROM HoaDon
        WHERE NgayLap < DATEADD(MONTH, -1, GETDATE());

        OPEN cur;
        FETCH NEXT FROM cur INTO @MaHoaDon;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            DELETE FROM ChiTietHoaDon WHERE MaHoaDon = @MaHoaDon;
            DELETE FROM HoaDon WHERE MaHoaDon = @MaHoaDon;
            FETCH NEXT FROM cur INTO @MaHoaDon;
        END

        CLOSE cur;
        DEALLOCATE cur;
        COMMIT TRANSACTION;

        PRINT N'Đã xóa các hóa đơn cũ hơn 1 tháng.';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT N'Lỗi: Hủy giao dịch.';
    END CATCH
END;
GO

-- Kiểm tra:
EXEC sp_XoaHoaDonCuHon1Thang;

----------------------------------------------------------------------------------------------
5.TRIGGER
5.1.Tạo trigger cập nhật tổng tiền hóa đơn khi thêm/sửa/xóa chi tiết.
CREATE TRIGGER trg_CapNhatTongTien
ON ChiTietHoaDon
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE HoaDon
    SET TongTien = dbo.fn_TongTienHoaDon(MaHoaDon)
    WHERE MaHoaDon IN (
        SELECT MaHoaDon FROM inserted
        UNION
        SELECT MaHoaDon FROM deleted
    );
END;
GO

--Kiểm tra trigger:
-- (Thêm chi tiết mới để xem hóa đơn tự cập nhật tổng tiền)
INSERT INTO ChiTietHoaDon (MaHoaDon, MaThucUong, SoLuong, DonGia)
VALUES (1, 4, 1, 30000);
SELECT MaHoaDon, TongTien FROM HoaDon;

5.2.Tạo trigger ghi nhật ký khi thêm hóa đơn mới.
IF OBJECT_ID('NhatKy', 'U') IS NULL
CREATE TABLE NhatKy (
    MaLog INT IDENTITY(1,1) PRIMARY KEY,
    Ngay DATETIME DEFAULT GETDATE(),
    HanhDong NVARCHAR(100),
    MaHoaDon INT
);
GO

CREATE TRIGGER trg_LogThemHoaDon
ON HoaDon
AFTER INSERT
AS
BEGIN
    INSERT INTO NhatKy (HanhDong, MaHoaDon)
    SELECT N'Thêm hóa đơn mới', MaHoaDon
    FROM HoaDon
    WHERE MaHoaDon IN (SELECT MaHoaDon FROM inserted);
END;
GO

-- 🔍 Kiểm tra trigger:
INSERT INTO HoaDon (NgayLap, MaNhanVien, TongTien)
VALUES (GETDATE(), 2, 0);
SELECT * FROM NhatKy;

6.GIAO DỊCH
6.1.Viết ví dụ về một giao dịch trong hệ thống quán cà phê, đảm bảo khi thêm hóa đơn mới thì đồng thời thêm chi tiết hóa đơn. Nếu một trong hai bước lỗi, toàn bộ giao dịch phải bị hủy.
CREATE PROCEDURE sp_ThemHoaDon_CoGiaoDich
    @NgayLap DATETIME,
    @MaNhanVien INT,
    @MaThucUong INT,
    @SoLuong INT,
    @DonGia DECIMAL(10,2)
AS
BEGIN
    BEGIN TRANSACTION;  -- Bắt đầu giao dịch
    BEGIN TRY
        DECLARE @MaHoaDon INT;

        -- 1️ Thêm hóa đơn mới
        INSERT INTO HoaDon (NgayLap, MaNhanVien, TongTien, TrangThai)
        VALUES (@NgayLap, @MaNhanVien, 0, N'Đã thanh toán');

        -- Lưu mã hóa đơn vừa thêm (IDENTITY)
        SET @MaHoaDon = SCOPE_IDENTITY();

        -- 2️ Thêm chi tiết hóa đơn
        INSERT INTO ChiTietHoaDon (MaHoaDon, MaThucUong, SoLuong, DonGia)
        VALUES (@MaHoaDon, @MaThucUong, @SoLuong, @DonGia);

        -- 3️ Cập nhật tổng tiền cho hóa đơn
        UPDATE HoaDon
        SET TongTien = dbo.fn_TongTienHoaDon(@MaHoaDon)
        WHERE MaHoaDon = @MaHoaDon;

        COMMIT TRANSACTION;  -- Xác nhận giao dịch
        PRINT N'Thêm hóa đơn và chi tiết thành công!';
    END TRY

    BEGIN CATCH
        ROLLBACK TRANSACTION;  --  Hủy toàn bộ nếu có lỗi
        PRINT N'Lỗi: Giao dịch thất bại, dữ liệu được khôi phục.';
    END CATCH
END;
GO





