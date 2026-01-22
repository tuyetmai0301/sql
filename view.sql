 --tao 1 view cho phep nhin thay dc ten sv thi mon hoc nao (dua ra ten sv, ten mon hoc)
alter view V1
as 
select SINHVIEN.Masv,Hosv, Tensv, Tenmh
from SINHVIEN, MONHOC, DIEMSV
where SINHVIEN.Masv = DIEMSV.Masv and MONHOC.Mamh = DIEMSV.Mamh
select * from V1

--neu nhu trong view chua cac bieu thuc toan hoc thi bat buoc phai dat ten cho thuoc tinh do
--thong qua V1 them 1 sv moi
DELETE V1(masv, hosv, tensv)
values('SV09',N'Nguyen',N'Lan')

--tao 1 view chua danh sach cac sv thi qua tat ca cac mon o ngay lan thi 1. SD view tren de lay ra danh sach SV 
--thi qua tat ca cac mon o ngay lan thi 1 cua lop 'TH1'
--trong cau 1 thu kiem tra xem view co cho insert, delete vaf update du lieu trong bang goc day khong, vi sao
alter view V2
as
select SINHVIEN.Masv, Hosv, Tensv,Malop, Diem
from SINHVIEN, MONHOC, DIEMSV
where SINHVIEN.Masv = DIEMSV.Masv and MONHOC.Mamh = DIEMSV.Mamh and DIEMSV.Lan = '1' and DIEMSV.Diem >=4

select * from V2 
where Malop = 'TH1'

insert into V2(Masv, Hosv,Tensv,Malop,Diem)
values('SV09',N'Le',N'Son',N'PTTK','6')

--viet 1 view de lay ra danh sach sv dc phep lam tot nghiep tuoi <=25 diem trung binh cua cac lan thi cao nhat >=6,5(ho,ten,tuoi)
--sd view tren de lay ra dsach sv cua lop 'TH1'
ALTER VIEW V3
AS
SELECT Masv, Hosv, Tensv, Malop, ((year(getdate())) - Nssv) AS Tuoi
FROM SINHVIEN AS SV
WHERE ((year(getdate())) - Nssv) <= 25 AND
    (
        SELECT AVG(x.DiemMax)
        FROM
            (
                SELECT MAX(DSV.Diem) AS DiemMax
                FROM DIEMSV AS DSV
                WHERE DSV.Masv = SV.Masv
                GROUP BY DSV.Mamh
            ) AS x
    ) >= 6.5;

select * from V3 
where Malop = 'TH1'

--viet view lay ra dsach sv nhan hoc bong LeVanKiem cua moi khoa, moi khoa dc phep lay 2 sv co diem tb la 1 thi cao nhat

--trong cau 1 thu kiem tra xem view co cho insert, delete vaf update du lieu trong bang goc day khong, vif sao cho phep va vi sao k cho phep


