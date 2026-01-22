--vd1: tao 1 th tuc de hien thi ten sv
create proc PR1
AS begin
select Hosv, Tensv from SINHVIEN
end
exec PR1;
--vd2: Proc co Input
alter PROC PR2
@Malop char(5)
as begin
if exists ( select * from SINHVIEN where Malop = @Malop)
select Hosv, Tensv from SINHVIEN
where Malop = @Malop;
else print 'Khong co lop do';
end
-- THUC THI 
exec PR2 'TH1'


-- lay 1 thu tuc cho biet ho ten sv cua lop thi 1 mon
alter proc PR3
@x char(5), @y char(5)
as begin
if exists( select * from SINHVIEN A, DIEMSV B where A.Masv = B.Masv and Malop = @x and Mamh = @y)
select Hosv, Tensv, Diem from SINHVIEN A, DIEMSV B
where A.Masv = B.Masv and Malop = @x and Mamh = @y;
else print 'Khong co du lieu';
end
--THUC THI
exec PR3 'HT', 'CSDL'

--vd4: viet 1 thu tuc tra ve so sv 1 lop bat ky
create proc PR4
@x char(5), @y int out
as begin 
select @y = count(Masv) from SINHVIEN 
where Malop = @x;
end
--thuc thi
declare @SOSV int; 
exec PR4 'TH1', @SOSV out;
print @SOSV;
select Malop from SINHVIEN
group by Malop having count(Masv) > @SOSV

--THU TUC CO OUTPUT LA CON TRO
--vd5: tra ve 1 con tro chua ho ten sinh vien cua 1 lop bat ky
create proc PR5
@x char(5), @y cursor varying out
as begin
set @y = cursor
for 
select Hosv, Tensv from SINHVIEN 
where Malop = @x;
open @y;
end
--thuc thi
declare @MYCUR CURSOR
exec PR5 'TH1', @y = @MYCUR out 
fetch next from @MYCUR
while (@@FETCH_STATUS = 0)
	fetch next from @MYCUR
close @MYCUR
deallocate @MYCUR

--viet 1 thu tuc tra ve 1 con tro chua danh dach sv thi qua tat ca cac mon hoc(diem>4) duyet doc cac ban ghi cho con tro
alter proc PR6
@x char(5), @y cursor varying out
as begin
set @y = cursor
for 
select Hosv, Tensv from SINHVIEN A, DIEMSV B
where A.Masv = B.Masv and Diem = @x;
open @y;
end
--thuc thi
declare @Diem int, @MYCUR CURSOR
exec PR6 @y = @MYCUR out 
select Masv from SINHVIEN 
group by Masv having @Diem > 4 
fetch next from @MYCUR
while (@@FETCH_STATUS = 0)
	fetch next from @MYCUR
close @MYCUR
deallocate @MYCUR
