DECLARE @Masv  VARCHAR(10),
        @Hosv  NVARCHAR(50),
        @Tensv NVARCHAR(50),
        @Mamh  VARCHAR(10),
        @Tenmh NVARCHAR(100),
        @HoTen NVARCHAR(100);

-- Tạo cursor duyệt từng sinh viên - môn học
DECLARE Cur_ThiLai CURSOR FOR
SELECT DISTINCT S.Masv, S.Hosv, S.Tensv, M.Mamh, M.Tenmh
FROM SINHVIEN S
JOIN DIEMSV D ON S.Masv = D.Masv
JOIN MONHOC M ON D.Mamh = M.Mamh;

OPEN Cur_ThiLai;
FETCH NEXT FROM Cur_ThiLai INTO @Masv, @Hosv, @Tensv, @Mamh, @Tenmh;

WHILE @@FETCH_STATUS = 0
BEGIN
    -- Kiểm tra xem SV có lần thi nào >=4 không
    IF NOT EXISTS (
        SELECT * FROM DIEMSV
        WHERE Masv = @Masv AND Mamh = @Mamh AND Diem >= 4
    )
    BEGIN
        SET @HoTen = @Hosv + ' ' + @Tensv;
        PRINT 'MaSV: ' + @Masv 
            + '  - Ho ten: ' + @HoTen
            + '  - Mon hoc: ' + @Tenmh;
    END;

    FETCH NEXT FROM Cur_ThiLai INTO @Masv, @Hosv, @Tensv, @Mamh, @Tenmh;
END;

CLOSE Cur_ThiLai;
DEALLOCATE Cur_ThiLai;
----------------------------------------------------------------------------------------------------------------------------------
--Bài tập 1: Viết thủ tục Sp_Update_SV có tham số dùng để:
 -- Nếu như là SV cũ thì cập nhật dữ liệu mới  cho một sinh viên khi biết   MaSV trong bảng SinhVien.
 --Nếu như đó là SV mới thì thêm SV đó vào
alter PROC Sp_Update_SV
    @Masv CHAR(10), @Hosv NVARCHAR(50), @Tensv NVARCHAR(10), @Nssv int, @Dcsv NVARCHAR(100), @Loptr BIT, @Malop CHAR(10), @GioiTinh NVARCHAR(3)
AS
BEGIN
    IF EXISTS (SELECT * FROM SINHVIEN WHERE Masv = @Masv)
    BEGIN
        UPDATE SINHVIEN
        SET 
            Hosv = @Hosv, Tensv = @Tensv, Nssv = @Nssv, Dcsv = @Dcsv, Loptr = @Loptr, Malop = @Malop, GioiTinh = @GioiTinh 
        WHERE Masv = @Masv;
    END
    ELSE
    BEGIN
        INSERT INTO SINHVIEN (Masv, Hosv, Tensv, Nssv, Dcsv, Loptr, Malop, GioiTinh)
        VALUES (@Masv, @Hosv, @Tensv, @Nssv, @Dcsv, @Loptr, @Malop, @GioiTinh);
    END
END


--Bài tập 2: Viết thủ tục dùng để lấy về điểm trung bình một môn học của cả lớp, của các SV nữ, của các sinh viên Nam với Tên môn học là tham số truyền vào.
CREATE PROCEDURE Sp_DiemTB_Theo_Mon_GioiTinh
    @TenMonHoc NVARCHAR(50)
AS
BEGIN
    DECLARE @MaMH CHAR(10);
    SELECT @MaMH = Mamh FROM MONHOC WHERE Tenmh = @TenMonHoc;
    IF @MaMH IS NULL
    BEGIN
        PRINT N'Không tìm thấy môn học: ' + @TenMonHoc;
        RETURN;
    END

    SELECT
        @TenMonHoc AS N'Tên Môn Học',
        AVG(FinalDiem.DiemCaoNhat) AS N'ĐTB Cả Lớp',
        AVG(CASE WHEN SV.GioiTinh = N'Nữ' THEN FinalDiem.DiemCaoNhat ELSE NULL END) AS N'ĐTB SV Nữ',
        AVG(CASE WHEN SV.GioiTinh = N'Nam' THEN FinalDiem.DiemCaoNhat ELSE NULL END) AS N'ĐTB SV Nam'
    FROM 
        SINHVIEN SV
    INNER JOIN 
        (
            SELECT Masv, Mamh, MAX(Diem) AS DiemCaoNhat FROM DIEMSV
            WHERE Mamh = @MaMH
            GROUP BY Masv, Mamh
        ) AS FinalDiem ON SV.Masv = FinalDiem.Masv 
END


--Bài tập 3: Viết thủ tục trả về con trỏ chứa điểm trung bình của SV nữ, điểm trung bình của SV nam cho từng môn học. Sử dụng con trỏ OUTPUT để đưa ra thống kê xem với mỗi môn học thì SV nam hay nữ học tốt hơn.

CREATE PROC Sp_ThongKe_DiemTB_GioiTinh_MonHoc
    @Cursor_Output CURSOR VARYING OUTPUT
AS
BEGIN
    SET @Cursor_Output = CURSOR FOR
    SELECT MH.Tenmh AS TenMon,
        -- ĐTB SV Nữ: Dùng điểm cao nhất của mỗi SV trong môn đó
        AVG(CASE WHEN SV.GioiTinh = N'Nữ' THEN FinalDiem.DiemCaoNhat ELSE NULL END) AS DTB_Nu,
        -- ĐTB SV Nam: Dùng điểm cao nhất của mỗi SV trong môn đó
        AVG(CASE WHEN SV.GioiTinh = N'Nam' THEN FinalDiem.DiemCaoNhat ELSE NULL END) AS DTB_Nam
    FROM 
        MONHOC MH
    INNER JOIN 
        (
            SELECT Masv, Mamh, MAX(Diem) AS DiemCaoNhat FROM DIEMSV
            GROUP BY Masv, Mamh
        ) AS FinalDiem ON MH.Mamh = FinalDiem.Mamh
    INNER JOIN 
        SINHVIEN SV ON FinalDiem.Masv = SV.Masv
    GROUP BY MH.Tenmh
    ORDER BY MH.Tenmh
    OPEN @Cursor_Output;
END
---thực thi
DECLARE @MyCursor CURSOR;
DECLARE @TenMon NVARCHAR(50);
DECLARE @DTB_Nu DECIMAL(4, 2);
DECLARE @DTB_Nam DECIMAL(4, 2);
DECLARE @NhanXet NVARCHAR(100);

EXEC Sp_ThongKe_DiemTB_GioiTinh_MonHoc @Cursor_Output = @MyCursor OUTPUT;

IF OBJECT_ID('tempdb..#ThongKeDiem') IS NOT NULL DROP TABLE #ThongKeDiem;
CREATE TABLE #ThongKeDiem (
    TenMon NVARCHAR(50),
    DTB_Nu DECIMAL(4, 2),
    DTB_Nam DECIMAL(4, 2),
    NhanXet NVARCHAR(100)
);
FETCH NEXT FROM @MyCursor INTO @TenMon, @DTB_Nu, @DTB_Nam;
WHILE @@FETCH_STATUS = 0
BEGIN
    IF @DTB_Nu IS NULL AND @DTB_Nam IS NULL
        SET @NhanXet = N'Không có dữ liệu điểm.';
    ELSE IF @DTB_Nu > @DTB_Nam
        SET @NhanXet = N'SV Nữ học tốt hơn (ĐTB Nữ > ĐTB Nam)';
    ELSE IF @DTB_Nam > @DTB_Nu
        SET @NhanXet = N'SV Nam học tốt hơn (ĐTB Nam > ĐTB Nữ)';
    ELSE
        SET @NhanXet = N'SV Nam và Nữ học ngang nhau (ĐTB Nữ = ĐTB Nam)';

    INSERT INTO #ThongKeDiem (TenMon, DTB_Nu, DTB_Nam, NhanXet)
    VALUES (@TenMon, @DTB_Nu, @DTB_Nam, @NhanXet);
    FETCH NEXT FROM @MyCursor INTO @TenMon, @DTB_Nu, @DTB_Nam;
END
SELECT 
    TenMon AS N'Tên Môn Học', 
    DTB_Nu AS N'ĐTB Nữ', 
    DTB_Nam AS N'ĐTB Nam', 
    NhanXet AS N'Thống Kê' 
FROM #ThongKeDiem;

CLOSE @MyCursor;
DEALLOCATE @MyCursor;


----viet 1 thu tuc de dua ra diem tb thi cua moi sinh vien, lay diem thi cao nhat trong so cac lan thi de tinh avg. Tu do in ra ho ten cua nhung sv 
--bi muc canh cao hoc tap lan 1 neu avg(diem)<4
-- Kiểm tra và xóa thủ tục cũ nếu tồn tại
ALTER PROC DiemTBCanCanhCao
AS
BEGIN
    WITH DiemCaoNhat AS (
        SELECT Masv, Mamh, MAX(Diem) AS DiemCao FROM DIEMSV
        GROUP BY Masv, Mamh
    )
 DiemTrungBinh AS (
        SELECT
            SV.Masv, SV.Tensv, AVG(DCN.DiemCao) AS DiemTB
        FROM SINHVIEN SV
        JOIN
            DiemCaoNhat DCN ON SV.Masv = DCN.Masv
        GROUP BY SV.Masv, SV.Tensv
    )
    SELECT
        Tensv AS 'SinhVienBiCanhCaoLan1'
	FROM DiemTrungBinh
    WHERE DiemTB < 4;
END

EXEC TinhDiemTBCanCanhCao;