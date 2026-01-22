--tao kieu du lieu con tro de luu tru thong tin cua cac sv lop TH1 dat hoc bong xuat sac(dtb thi lan 1 >= 8,5) sau do su dung lenh print de dua ra man
-- hinh ho ten cua cac sv kem theo muc hoc bong. (<=9 : 1tr, >9: 2tr)
--neu nhu k co sv nao dat hoc bong thi in ra lop TH1 khong co sinh vien nao k co hoc bong 

declare sinhvien cursor dynamic scroll for 
select sv.Masv,sv.Hosv, sv.Tensv, avg(d.Diem)
from SINHVIEN as sv, DIEMSV as d
where sv.Masv = d.Masv and d.Lan = '1' and d.Diem>=8.5 and sv.Malop = 'TH1'
group by sv.Masv,sv.Hosv, sv.Tensv
having AVG(d.diem)>=8.5


OPEN sinhvien;

declare @masv nvarchar(100),@ho nvarchar(100),@ten nvarchar(100), @diem float
FETCH FIRST from sinhvien into @masv, @ho, @ten,@diem

WHILE (@@FETCH_STATUS = 0)
    BEGIN
		if (@diem <= 9)
			PRINT  'MaSV: ' + @masv + '. Ho Ten SV: ' + @ho + ' ' + @ten + '. Diem SV: ' + CAST(@diem as nvarchar(100)) + '. Loai hoc bong: 1 trieu'
		else
			PRINT  'MaSV: ' + @masv + '. Ho Ten SV: ' + @ho + ' ' + @ten + '. Diem SV: ' + CAST(@diem as nvarchar(100)) + '. Loai hoc bong: 2 trieu'			
        FETCH NEXT FROM sinhvien into @masv, @ho, @ten,@diem;
    END

CLOSE sinhvien;
DEALLOCATE sinhvien;
