--Câu 1. Viết một stored procedure đặt tên là sp_ThanhTien để cập nhật trường ThanhTien
--cho bảng SP_DonHang sao cho ThanhTien = SoLuong * DonGia
alter proc sp_ThanhTien
as begin
	update SPDH
	set ThanhTien = SPDH.SoLuong * SP.DonGia
	from SP_DonHang SPDH, SanPham SP
	where SPDH.IDSanPham = SP.IDSanPham;
end
exec sp_ThanhTien;
--Câu 2. Viết một stored procedure đặt tên là sp_TongTien để cập nhật trường TongTien cho
--bảng DonHang bằng tổng ThanhTien của tất cả các sản phẩm trong đơn hàng.
alter PROC sp_TongTien
AS
BEGIN
    UPDATE DH
    SET TongTien = (
        SELECT SUM(ThanhTien)
        FROM SP_DonHang SPDH
        WHERE SPDH.IDDonHang = DH.IDDonHang
    )
    FROM DonHang DH;
END;

exec sp_TongTien;


--Câu 3. Viết một stored procedure đặt tên là sp_ThuNhap để tính thu nhập của của hàng,trong một khoảng thời gian 
--nào đó với ngày đầu và ngày cuối là tham số đầu vào của thủ tục. Viết một đoạn mã T-SQL thực hiện gọi 
--thủ tục sp_ThuNhap hai lần với hai khoảng thời gian khác nhau và thực hiện in ra màn hình khoảng thời gian 
--đạt được thu nhập lớn hơn.
create proc sp_ThuNhap
@NgayDau date, @NgayCuoi date,
@ThuNhap decimal(18,2) out
as
begin
	select @ThuNhap = sum(TongTien)
	from DonHang
	where NgayDatHang between @NgayDau and @NgayCuoi;
end
--thuc thi
DECLARE @T1 DECIMAL(18,2), @T2 DECIMAL(18,2);
EXEC sp_ThuNhap 
    @NgayDau = '2025-10-15',
    @NgayCuoi = '2025-10-16',
    @ThuNhap = @T1 OUTPUT;
EXEC sp_ThuNhap 
    @NgayDau = '2025-10-17',
    @NgayCuoi = '2025-10-18',
    @ThuNhap = @T2 OUTPUT;
IF (@T1 > @T2)
    PRINT N'Khoảng thời gian 2025-10-15 đến 2025-10-16 có thu nhập cao hơn: ' + CAST(@T1 AS NVARCHAR(50));
ELSE IF (@T2 > @T1)
    PRINT N'Khoảng thời gian 2025-10-17 đến 2025-10-18 có thu nhập cao hơn: ' + CAST(@T2 AS NVARCHAR(50));
ELSE
    PRINT N'Hai khoảng thời gian có thu nhập bằng nhau: ' + CAST(@T1 AS NVARCHAR(50));
--Câu 4. Viết một hàm func_SLSP trả về số lượng đã bán của một sản phẩm với tên sản phẩm là tham số đưa vào.
--a. Gọi hàm trên để đưa ra số lượng đã bán của ‘sữa TH’
--b. Gọi hàm trên để đưa ra tên những sản phẩm có số lượng bán ít nhất
--c. Gọi hàm trên để cập nhật lại giá bán giảm đi 10% của những sản phẩm có số lượng bán <100 
create function func_SLSP(@TenSP nchar(100))
returns int
as begin
	declare @SL int
	select @SL = count(SPDH.SoLuong)
	from SP_DonHang SPDH, SanPham SP
	where SPDH.IDSanPham = SP.IDSanPham and SP.TenSP = @TenSP
	return @SL
end
--a. Gọi hàm trên để đưa ra số lượng đã bán của ‘sữa TH’
SELECT dbo.func_SLSP(N'sữa TH') AS SoLuongBan;

--b. Gọi hàm trên để đưa ra tên những sản phẩm có số lượng bán ít nhất
SELECT TenSP, dbo.func_SLSP(TenSP) AS SoLuongBanmin
FROM SanPham
WHERE dbo.func_SLSP(TenSP) = (
    SELECT MIN(dbo.func_SLSP(TenSP)) 
    FROM SanPham
);
--c. Gọi hàm trên để cập nhật lại giá bán giảm đi 10% của những sản phẩm có số lượng bán <100 
UPDATE SanPham
SET DonGia = DonGia * 0.9
WHERE dbo.func_SLSP(TenSP) < 100;
SELECT TenSP, DonGia AS DonGiaSauGiam
FROM SanPham
WHERE dbo.func_SLSP(TenSP) < 100;

--Câu 5: Viết 1 hàm trả về tổng tiền của 1 hóa đơn bất kỳ
CREATE FUNCTION func_TongTienHD (@IDDonHang NVARCHAR(10))
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @Tong DECIMAL(18,2);
    SELECT @Tong = SUM(ThanhTien)
    FROM SP_DonHang
    WHERE IDDonHang = @IDDonHang;
    RETURN @Tong;
END;
--a. Gọi hàm trên để đưa ra tổng tiền của mỗi hóa đơn mà khách hàng KH1 đã mua
SELECT 
    DH.IDDonHang,
    dbo.func_TongTienHD(DH.IDDonHang) AS TongTien
FROM DonHang DH
WHERE DH.IDKhachHang = '1';
--b. Gọi hàm trên để đưa ra tổng tiền của tất cả các hóa đơn mà KH1 đã mua
SELECT SUM(dbo.func_TongTienHD(DH.IDDonHang)) AS TongTienCuaKH1
FROM DonHang DH
WHERE DH.IDKhachHang = '1';

--Câu 6. Viết một thủ tục sp_ThongKe để thống kê và in ra màn hình số lượng hóa đơn theo ngày trong tuần. 
--Ví dụ: Thứ hai: 0 hóa đơn Thứ ba: 1 hóa đơn …. Ví dụ: đối với Thứ Hai,đây là số lượng hóa đơn của tất cả các ngày 
--thứ 2, chứ không phải số lượng hóa đơn của một ngày thứ 2 của một tuần nào đó. Cuối cùng, in ra màn hình 
--xem ngày nào trong tuần thường có nhiều người mua hàng nhất. 
ALTER PROC sp_ThongKe
AS
BEGIN
    DECLARE 
        @Thu2 INT, @Thu3 INT, @Thu4 INT, @Thu5 INT, @Thu6 INT, @Thu7 INT, @ChuNhat INT;
    -- SQL Server: DATEPART(WEEKDAY) trả về:
    -- Chủ Nhật = 1, Thứ Hai = 2, ..., Thứ Bảy = 7
    SELECT @ChuNhat = COUNT(*) FROM DonHang WHERE DATEPART(WEEKDAY, NgayDatHang) = 1;
    SELECT @Thu2    = COUNT(*) FROM DonHang WHERE DATEPART(WEEKDAY, NgayDatHang) = 2;
    SELECT @Thu3    = COUNT(*) FROM DonHang WHERE DATEPART(WEEKDAY, NgayDatHang) = 3;
    SELECT @Thu4    = COUNT(*) FROM DonHang WHERE DATEPART(WEEKDAY, NgayDatHang) = 4;
    SELECT @Thu5    = COUNT(*) FROM DonHang WHERE DATEPART(WEEKDAY, NgayDatHang) = 5;
    SELECT @Thu6    = COUNT(*) FROM DonHang WHERE DATEPART(WEEKDAY, NgayDatHang) = 6;
    SELECT @Thu7    = COUNT(*) FROM DonHang WHERE DATEPART(WEEKDAY, NgayDatHang) = 7;

    PRINT N'Chủ Nhật: ' + CAST(@ChuNhat AS NVARCHAR(10)) + N' hóa đơn';
    PRINT N'Thứ Hai: ' + CAST(@Thu2 AS NVARCHAR(10)) + N' hóa đơn';
    PRINT N'Thứ Ba: ' + CAST(@Thu3 AS NVARCHAR(10)) + N' hóa đơn';
    PRINT N'Thứ Tư: ' + CAST(@Thu4 AS NVARCHAR(10)) + N' hóa đơn';
    PRINT N'Thứ Năm: ' + CAST(@Thu5 AS NVARCHAR(10)) + N' hóa đơn';
    PRINT N'Thứ Sáu: ' + CAST(@Thu6 AS NVARCHAR(10)) + N' hóa đơn';
    PRINT N'Thứ Bảy: ' + CAST(@Thu7 AS NVARCHAR(10)) + N' hóa đơn';

    -- Tìm ngày có nhiều hóa đơn nhất
    DECLARE @Max INT, @Ngay NVARCHAR(20);

    SELECT @Max = MAX(X.SoLuong)
    FROM (
        SELECT @ChuNhat AS SoLuong UNION ALL
        SELECT @Thu2 UNION ALL
        SELECT @Thu3 UNION ALL
        SELECT @Thu4 UNION ALL
        SELECT @Thu5 UNION ALL
        SELECT @Thu6 UNION ALL
        SELECT @Thu7
    ) X;

    SELECT @Ngay =
        CASE 
            WHEN @Max = @ChuNhat THEN N'Chủ Nhật'
            WHEN @Max = @Thu2    THEN N'Thứ Hai'
            WHEN @Max = @Thu3    THEN N'Thứ Ba'
            WHEN @Max = @Thu4    THEN N'Thứ Tư'
            WHEN @Max = @Thu5    THEN N'Thứ Năm'
            WHEN @Max = @Thu6    THEN N'Thứ Sáu'
            WHEN @Max = @Thu7    THEN N'Thứ Bảy'
        END;

    PRINT N'Ngày có nhiều hóa đơn nhất là: ' + @Ngay + N' (' + CAST(@Max AS NVARCHAR(10)) + N' hóa đơn)';
END;

EXEC sp_ThongKe;
--Câu 7. Viết một thủ tục sp_SPCao đưa ra danh sách các sản phẩm có số lượng bán nhiều hơn một giá trị x, 
--với x là tham số đưa vào. Danh sách sản phẩm được đưa ra dưới dạng con trỏ. 
--Đọc nội dung con trỏ và hiển thị ra màn hình danh sách sản phẩm thu được.
CREATE PROC sp_SPCao
    @X INT
AS
BEGIN
    DECLARE 
        @TenSP NVARCHAR(100),
        @SL INT;
    -- Cursor duyệt danh sách sản phẩm bán > X
    DECLARE curSP CURSOR FOR
        SELECT TenSP, dbo.func_SLSP(TenSP)
        FROM SanPham
        WHERE dbo.func_SLSP(TenSP) > @X;
    OPEN curSP;
    FETCH NEXT FROM curSP INTO @TenSP, @SL;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        PRINT N'Sản phẩm: ' + @TenSP + N' — Số lượng bán: ' + CAST(@SL AS NVARCHAR(20));

        FETCH NEXT FROM curSP INTO @TenSP, @SL;
    END;

    CLOSE curSP;
    DEALLOCATE curSP;
END;
GO

--THEM COT GHI CHU VAO BANG KHACH HANG, VIET 1 THU TUC TRA VE 1 CON TRO CHUA SO LAN MUA HANG 
--CUA MOI KHACH HANG TRONG 1 NGAY BAT KY, SD CON TRO TREN DE CAP NHAT DU LIEU CHO COT GHI CHU = SO LAN MUA HANG CUA
-- NGAY BAT KY DO
ALTER TABLE KhachHang
ADD GhiChu nvarchar(100)
ALTER PROC sp_SoLanMuaHang
    @Ngay DATE,
    @curKH CURSOR VARYING OUTPUT
AS
BEGIN
    SET @curKH = CURSOR LOCAL STATIC FOR
        SELECT KH.IDKhachHang,
               (
                    SELECT COUNT(*) 
                    FROM DonHang DH
                    WHERE DH.IDKhachHang = KH.IDKhachHang
                      AND DH.NgayDatHang = @Ngay
               ) AS SoLanMua
        FROM KhachHang KH;
END

--
DECLARE @MYCUR CURSOR;
DECLARE @ID INT, @SL INT;
DECLARE @Ngay DATE = '2025-10-15';
EXEC sp_SoLanMuaHang @Ngay = @Ngay, @curKH = @MYCUR OUTPUT;
OPEN @MYCUR;
FETCH NEXT FROM @MYCUR INTO @ID, @SL;
WHILE @@FETCH_STATUS = 0
BEGIN
    UPDATE KhachHang
    SET GhiChu = N'Số lần mua trong ngày ' 
                + CONVERT(NVARCHAR(20), @Ngay)
                + N': ' + CAST(@SL AS NVARCHAR(10))
    WHERE IDKhachHang = @ID;
    FETCH NEXT FROM @MYCUR INTO @ID, @SL;
END
CLOSE @MYCUR;
DEALLOCATE @MYCUR;



 