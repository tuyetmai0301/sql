--viet ham tra ve so luong sv thi qua 1 mon hoc bat ky
create function func1 (@Mamh char(5))
returns int
as 
begin
	declare @x int;
	select @x = count(distinct Masv) from DIEMSV
	where Mamh = @Mamh and Diem>4
	return @x
end
---
select distinct Mamh, dbo. func1(Mamh) from DIEMSV;
select * from DIEMSV;
select min(Diem)

---tra ve 1 bang co nhieu gia tri
--viet 1 ham tra ve danh sach sv cua 1 lop bat ky
create function fun2 (@Malop char(5))
returns table as 
return (select * from SINHVIEN where Malop = @Malop)
---
select * from fun2('TH1');

----BAI 1: VIET HAM TINH DO TUOI trung binh CUA SV TRONG BANG SINHVIEN
alter function TuoiTBSV (@Nssv int)
returns int
as
begin
	declare @TuoiTB int;
	select @TuoiTB = avg(year(getdate()) - @Nssv) from SINHVIEN
	return @TuoiTB
end
---
select avg(TuoiTB), dbo.TuoiTBSV(Nssv) from SINHVIEN;

--BAI 2: viet ham tra ve danh sach cac mon thi cua 1 sinh vien co diem cao hon diem TB tat ca cac mon cua sv do
create function DTB (@Masv char(5))
returns table 
as
return (select Max(Diem) )