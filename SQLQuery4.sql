--them truong dtb vao bang SINHVIEN dung con tro de cap nhat du lieu cho truong dtb(dtb = avg(diem) cua diem thi cao nhat trong so cac lan thi)
--them 1 truong diem trung binh vao bang sinh vien, dung con tro de cap nhat du lieu cho truong diem trung binh(diem trung binh bang avg(diem) cua diem thi cao nhat trong so cac lan thi)
alter table SINHVIEN add DiemTB float NULL

DECLARE @Masv CHAR(8), @DiemTB FLOAT;

DECLARE cur_SV CURSOR DYNAMIC SCROLL
FOR 
    SELECT Masv FROM SINHVIEN;

OPEN cur_SV;

FETCH NEXT FROM cur_SV INTO @Masv;

WHILE @@FETCH_STATUS = 0
BEGIN
    
    SELECT @DiemTB = AVG(MaxDiem)
    FROM (
        SELECT Mamh, MAX(Diem) AS MaxDiem
        FROM DIEMSV
        WHERE Masv = @Masv
        GROUP BY Mamh
    ) AS X;

    UPDATE SINHVIEN
    SET DiemTB = @DiemTB
    WHERE Masv = @Masv;

    PRINT N'Đã cập nhật: ' + @Masv + N' | ĐiểmTB = ' + CAST(@DiemTB AS NVARCHAR(10));

    FETCH NEXT FROM cur_SV INTO @Masv;
END

CLOSE cur_SV;
DEALLOCATE cur_SV;
