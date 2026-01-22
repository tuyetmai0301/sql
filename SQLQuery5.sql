--tao 1 con tro chua diem thi cao nhat trong so cac lan thi cua sinh vien
b1: tao con tro chua Masv, Mamh, Diemcaonhat trong cac lan thi
b2: cu con tro do tinh avg theo yeu cau roi cap nhat cho truong 
alter table SINHVIEN add DiemTB float NULL

DECLARE @Masv CHAR(8), @Mamh char(8), @Diemcaonhat FLOAT;

DECLARE cur_SV CURSOR DYNAMIC SCROLL
FOR 
    SELECT Masv, Mamh, max(Diem) 
	FROM SINHVIEN
	GROUP BY Masv, Mamh;

OPEN cur_SV;

FETCH NEXT FROM cur_SV INTO @Masv, @Mamh, @Diemcaonhat;
while (@@FETCH_STATUS = 0)
begin
	print N'Ma SV: ' + @Masv + N' | Ma MH: ' + @Mamh + N' | Diem cao nhat: ' + cast(@Diemcaonhat as nvarchar(10));
FETCH NEXT FROM cur_SV INTO 