CREATE FUNCTION fn_TriGiaChiTiet(@SoLuong INT, @DonGia DECIMAL(18,2))
RETURNS DECIMAL(18,2)
AS
BEGIN
    RETURN @SoLuong * @DonGia
END;

CREATE FUNCTION fn_TongTienPhieuNhap(@MaPN INT)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @Tong DECIMAL(18,2)
    SELECT @Tong = SUM(SoLuong * DonGia)
    FROM ChiTietPhieuNhapNL
    WHERE MaPN = @MaPN
    RETURN ISNULL(@Tong,0)
END;


CREATE VIEW v_ChiTietNhapNL
AS
SELECT pn.MaPN, pn.NgayNhap,
       nl.TenNL, ct.SoLuong, ct.DonGia,
       ct.SoLuong * ct.DonGia AS ThanhTien
FROM PhieuNhapNL pn
JOIN ChiTietPhieuNhapNL ct ON pn.MaPN = ct.MaPN
JOIN NguyenLieu nl ON ct.MaNL = nl.MaNL;


CREATE VIEW v_ThongKeNhapTheoThang
AS
SELECT 
    YEAR(pn.NgayNhap) AS Nam,
    MONTH(pn.NgayNhap) AS Thang,
    SUM(ct.SoLuong * ct.DonGia) AS TongGiaTriNhap
FROM PhieuNhapNL pn
JOIN ChiTietPhieuNhapNL ct ON pn.MaPN = ct.MaPN
GROUP BY YEAR(pn.NgayNhap), MONTH(pn.NgayNhap);

CREATE PROC proc_ThemPhieuNhap
    @MaNL INT,              -- Mã nguyên liệu cần nhập
    @SoLuong INT,           -- Số lượng nguyên liệu nhập
    @DonGia DECIMAL(18,2)   -- Đơn giá nhập nguyên liệu
AS
BEGIN
    -- 1. Kiểm tra dữ liệu đầu vào
    -- Không cho phép nhập số lượng hoặc đơn giá <= 0
    IF (@SoLuong <= 0 OR @DonGia <= 0)
    BEGIN
        RAISERROR (N'Số lượng và đơn giá phải > 0', 16, 1); -- Báo lỗi nghiệp vụ
        RETURN; -- Dừng thủ tục
    END
    -- 2. Bắt đầu Transaction để đảm bảo toàn vẹn dữ liệu
    BEGIN TRAN
    BEGIN TRY
        -- 3. Khai báo biến lưu mã phiếu nhập vừa tạo
        DECLARE @MaPN INT;
        -- 4. Thêm mới một phiếu nhập nguyên liệu
        INSERT INTO PhieuNhapNL(NgayNhap, TongTien)
        VALUES (GETDATE(), 0); -- Ngày nhập là thời điểm hiện tại, tổng tiền tạm thời là 0
        -- 5. Lấy mã phiếu nhập vừa được sinh ra (IDENTITY)
        -- SCOPE_IDENTITY() đảm bảo lấy đúng ID vừa insert trong phạm vi hiện tại
        SET @MaPN = SCOPE_IDENTITY();
        -- 6. Thêm chi tiết phiếu nhập nguyên liệu
        INSERT INTO ChiTietPhieuNhapNL(MaPN, MaNL, SoLuong, DonGia)
        VALUES (@MaPN, @MaNL, @SoLuong, @DonGia);
        -- 7. Nếu tất cả thao tác thành công thì xác nhận giao dịch
        COMMIT;
    END TRY
    BEGIN CATCH
        -- 8. Nếu xảy ra lỗi thì hoàn tác toàn bộ dữ liệu
        ROLLBACK;
        -- 9. Thông báo lỗi cho người dùng
        RAISERROR (N'Lỗi thêm phiếu nhập', 16, 1);
    END CATCH
END;

EXEC proc_ThemPhieuNhap 1, 50, 12000;
SELECT * FROM PhieuNhapNL
ORDER BY MaPN DESC;
SELECT * FROM ChiTietPhieuNhapNL ORDER BY MaPN DESC;



CREATE TRIGGER trig_CapNhatTonKho
ON ChiTietPhieuNhapNL
AFTER INSERT, DELETE
AS
BEGIN
    -- Cộng tồn kho khi nhập
    UPDATE nl
    SET nl.SoLuongTon = nl.SoLuongTon + i.SoLuong
    FROM NguyenLieu nl
    JOIN inserted i ON nl.MaNL = i.MaNL;

    -- Trừ tồn kho khi xóa
    UPDATE nl
    SET nl.SoLuongTon = nl.SoLuongTon - d.SoLuong
    FROM NguyenLieu nl
    JOIN deleted d ON nl.MaNL = d.MaNL;

    -- Cập nhật tổng tiền phiếu nhập
    UPDATE pn
    SET pn.TongTien = dbo.fn_TongTienPhieuNhap(pn.MaPN)
    FROM PhieuNhapNL pn
    WHERE pn.MaPN IN (
        SELECT MaPN FROM inserted
        UNION
        SELECT MaPN FROM deleted
    );
END;


CREATE PROCEDURE sp_XoaPhieuNhap
    @MaPN INT
AS
BEGIN
    BEGIN TRAN
    BEGIN TRY
		IF NOT EXISTS (SELECT 1 FROM PhieuNhapNL WHERE MaPN = @MaPN)
        BEGIN
            RAISERROR (N'Phiếu nhập không tồn tại', 16, 1);
            ROLLBACK;
            RETURN;
        END
        DELETE FROM ChiTietPhieuNhapNL WHERE MaPN = @MaPN
        DELETE FROM PhieuNhapNL WHERE MaPN = @MaPN
        COMMIT
    END TRY
    BEGIN CATCH
        ROLLBACK
		RAISERROR (N'Lỗi khi xóa phiếu nhập', 16, 1);
    END CATCH
END;

CREATE PROCEDURE sp_CanhBaoTonKhoThap
AS
BEGIN
    DECLARE cur_NguyenLieu CURSOR FOR
    SELECT TenNL, SoLuongTon
    FROM NguyenLieu
    WHERE SoLuongTon < 10;
    DECLARE @TenNL NVARCHAR(100), @SoLuong INT;
    OPEN cur_NguyenLieu;
    FETCH NEXT FROM cur_NguyenLieu INTO @TenNL, @SoLuong;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        PRINT N'Nguyên liệu cần nhập thêm: ' + @TenNL 
              + N' (Tồn kho: ' + CAST(@SoLuong AS NVARCHAR) + N')';
        FETCH NEXT FROM cur_NguyenLieu INTO @TenNL, @SoLuong;
    END
    CLOSE cur_NguyenLieu;
    DEALLOCATE cur_NguyenLieu;
END;


CREATE PROCEDURE sp_CanhBaoNguyenLieuLauKhongNhap
AS
BEGIN
    -- Con trỏ duyệt danh sách nguyên liệu và ngày nhập gần nhất
    DECLARE cur_LauNhap CURSOR FOR
    SELECT NL.TenNL, MAX(PN.NgayNhap) AS NgayNhapGanNhat
    FROM NguyenLieu NL
    LEFT JOIN ChiTietPhieuNhapNL CT ON NL.MaNL = CT.MaNL
    LEFT JOIN PhieuNhapNL PN ON CT.MaPN = PN.MaPN
    GROUP BY NL.TenNL
    HAVING MAX(PN.NgayNhap) IS NULL
        OR DATEDIFF(DAY, MAX(PN.NgayNhap), GETDATE()) > 30;
    DECLARE 
        @TenNL NVARCHAR(100),
        @NgayNhapGanNhat DATE;
    OPEN cur_LauNhap;
    FETCH NEXT FROM cur_LauNhap INTO @TenNL, @NgayNhapGanNhat;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @NgayNhapGanNhat IS NULL
            PRINT N'Nguyên liệu chưa từng được nhập: ' + @TenNL;
        ELSE
            PRINT N'Nguyên liệu lâu không nhập: ' + @TenNL
                  + N' (Lần nhập gần nhất: '
                  + CONVERT(NVARCHAR, @NgayNhapGanNhat, 103) + N')';
        FETCH NEXT FROM cur_LauNhap INTO @TenNL, @NgayNhapGanNhat;
    END
    CLOSE cur_LauNhap;
    DEALLOCATE cur_LauNhap;
END;

EXEC sp_CanhBaoNguyenLieuLauKhongNhap;
EXEC sp_CanhBaoTonKhoThap;