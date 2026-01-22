begin tran 
set tran isolation level
1. shared lock(khoa chia se) : khi 1 don vi du lieu dc ap khoa SLOCK thi cac giao dich khac co the doc(select) dc du lieu do 
nhung k thay doi dc don vi du lieu do(update). Tren cung 1 dvi du lieu co the co nhieu slock 
select Tensv from SINHVIEN 
with (holdlock) where Masv = 'SV01'
--thiet lap 1 khoa chia se tren bang sinhvien

2. Xlock(khoa doc quyen): khi 1 dvi du lieu bi khoa boi xlock thi tat ca cac giao dich khac phai doi(cho)
k select + update dc cho den khi giao dich t1 ket thuc. Tai 1 thoi diem, tren 1 dvi dl chi co duy nhat 1 xlock.
select Tensv from SINHVIEN 
with (xlock) where Masv = 'SV01'

3. update lock : cho phep khi t1 thiet lap updatelock tren 1 dvdl thi cac giao dich khac dc phep select dvdl do nhung
k dc phep update
begin tran t1
select Tensv from SINHVIEN with (updlock)
update SINHVIEN ...
COMMIT TRAN

begin tran t2
select Tensv from SINHVIEN with (updlock)
update SINHVIEN ..--dung cho khi den lenh update cho den khi t1 xong
COMMIT TRAN
--nen dung read commited + updlock khi update 

begin tran t1
--chuyen 20 tu tk1 sang tk2
set tran isolation level read committed
select * from TK with (updlock, rowlock)
update TK set
sodu = sodu -20 where id=1
waitfor delay '00:00:20'
sodu = sodu +20 where id=2
waitfor delay '00:00:20'    