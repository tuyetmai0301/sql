-- B??c 1: Khai báo bi?n ?? ch?a d? li?u t? con tr?
DECLARE @Masv CHAR(10);
DECLARE @Tensv NVARCHAR(100);
DECLARE @Mamh CHAR(10);
DECLARE @DiemCuoiCung DECIMAL(4, 2);

-- B??c 2: Khai báo Con tr? (Cursor)
DECLARE CursorDiemMax CURSOR FOR
    SELECT
        SV.Masv,
        SV.Tensv,
        D.Mamh,
        MAX(D.Diem) AS DiemCuoiCung 
    FROM
        SINHVIEN as SV
    JOIN
        DIEM as D ON SV.Masv = D.Masv
    GROUP BY
        SV.Masv,
        SV.Tensv,
        D.Mamh
    ORDER BY
        SV.Masv,
        D.Mamh;

-- B??c 3: M? Con tr?
OPEN CursorDiemMax;

-- B??c 4: L?y dòng ??u tiên
FETCH NEXT FROM CursorDiemMax INTO @Masv, @Tensv, @Mamh, @DiemCuoiCung;

-- B??c 5: L?p qua t?ng dòng cho ??n khi h?t
WHILE @@FETCH_STATUS = 0
BEGIN
    SELECT 
        'MaSV: ' + @Masv AS KetQua,
        'HoTen: ' + @Tensv AS HoTen,
        'MaMH: ' + @Mamh AS MaMonHoc,
        'Diem: ' + CAST(@DiemCuoiCung AS VARCHAR(10)) AS Diem;

    FETCH NEXT FROM CursorDiemMax INTO @Masv, @Tensv, @Mamh, @DiemCuoiCung;
END
CLOSE CursorDiemMax;
DEALLOCATE CursorDiemMax;
SELECT
    SV.Tensv
FROM
    SINHVIEN as SV
JOIN
    (
        SELECT
            Masv,
            Mamh,
            MAX(Diem) AS DiemCaoNhat
        FROM
            DIEM
        GROUP BY
            Masv, Mamh
    ) AS DiemMaxMon ON SV.Masv = DiemMaxMon.Masv
GROUP BY
    SV.Masv, SV.Tensv
HAVING
    AVG(DiemMaxMon.DiemCaoNhat) > 8;
	SELECT TOP 1 WITH TIES
    Calculated_Scores.Tensv
FROM
    (
        SELECT
            SV.Masv,
            SV.Tensv,
            -- Tính ?i?m trung bình cao nh?t (?TB c?a các DiemCaoNhat)
            AVG(DiemMaxMon.DiemCaoNhat) AS DiemTrungBinh
        FROM
            SINHVIEN SV
        JOIN
            -- B??c 1: Tìm ?i?m cao nh?t c?a m?i SV cho m?i môn h?c
            (
                SELECT
                    Masv,
                    Mamh,
                    MAX(Diem) AS DiemCaoNhat
                FROM
                    DIEM
                GROUP BY
                    Masv, Mamh
            ) AS DiemMaxMon ON SV.Masv = DiemMaxMon.Masv
        GROUP BY
            SV.Masv, SV.Tensv
    ) AS Calculated_Scores
ORDER BY
    Calculated_Scores.DiemTrungBinh DESC;
SELECT
    SV.Masv,
    SV.Tensv,
    D.Mamh,
    MAX(D.Diem) AS DiemCuoiCung
FROM
    SINHVIEN SV
JOIN
    DIEM D ON SV.Masv = D.Masv
GROUP BY
    SV.Masv,
    SV.Tensv,
    D.MaMH
ORDER BY
    SV.Masv,
    D.Mamh;