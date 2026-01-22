
CREATE FUNCTION f_KiemTraTenDangNhap (@TenDN VARCHAR(50))
RETURNS INT
AS
BEGIN
    DECLARE @TonTai INT;
    IF EXISTS (SELECT 1 FROM NhanVien WHERE TenDangNhap = @TenDN)
        SET @TonTai = 1; -- Đã tồn tại
    ELSE
        SET @TonTai = 0; -- Chưa tồn tại
    RETURN @TonTai;
END;
CREATE PROCEDURE sp_ThemNhanVienVaTaiKhoan
    @TenNV NVARCHAR(100),
    @SDT NVARCHAR(15),
    @TenDN VARCHAR(50),
    @MK VARCHAR(50),
    @CV NVARCHAR(50),
    @HSL DECIMAL(10,2)
AS
BEGIN
    -- Sử dụng hàm kiểm tra đã viết ở mục 2
    IF dbo.f_KiemTraTenDangNhap(@TenDN) = 1
    BEGIN
        PRINT N'Lỗi: Tên đăng nhập đã tồn tại trong hệ thống!';
        RETURN;
    END

    INSERT INTO NhanVien (TenNhanVien, SoDienThoai, TenDangNhap, MatKhau, ChucVu, HeSoLuong)
    VALUES (@TenNV, @SDT, @TenDN, @MK, @CV, @HSL);
END;
CREATE TRIGGER trig_NhatKyPhanQuyen
ON NhanVien
AFTER UPDATE
AS
BEGIN
    -- Kiểm tra nếu có sự thay đổi ở cột ChucVu
    IF UPDATE(ChucVu)
    BEGIN
        INSERT INTO NhatKyThayDoi (MaNhanVien, NoiDungThayDoi)
        SELECT i.MaNhanVien, 
               N'Thay đổi chức vụ từ ' + d.ChucVu + N' sang ' + i.ChucVu
        FROM inserted i
        JOIN deleted d ON i.MaNhanVien = d.MaNhanVien;
    END
END;


CREATE VIEW v_QuanLyNhanVien
AS
SELECT 
    MaNhanVien,
    TenNhanVien,
    SoDienThoai,
    ChucVu AS QuyenHan,
    HeSoLuong
FROM NhanVien;