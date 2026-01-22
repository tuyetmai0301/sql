create proc chuyentien
@id_nhan char(5),
@id_gui char(5),
@tien money
as begin 

begin tran 
if not exists (select * from taikhoan where idtk = @id_gui)
or not exists (select * from taikhoan where idtk = @id_nhan)
or (select sodu from taikhoan where idtk = @id_gui)< @tien
	begin
		rollback tran;
		return; --thoát khỏi đoạn lệnh ngay lập tức mà k thực hiện đoạn lệnh phía sau 
	end

else begin 
update taikhoan 
set sodu = sodu - @tien where idtk = @id_gui;
update taikhoan
set sodu = sodu + @tien where idtk = @id_nhan;
commit tran;
end

--1 giao dịch đc thực hiện thành coong khi toàn bộ câu lệnh trong giao dịch đc thực hiện 
--NẾU NHƯ CÓ 1 LỖI BẤT KỲ XẢY RA (lỗi phần mềm, hack..):
--câu lệnh 1 đc thực hiện thực thi thành công, câu lệnh thứ 2 k đc thực hiện => vi phạm tính toàn vẹn của dữ liệu 
--ACID 
-- ATOMICITY (NGUYÊN TỐ):
-- CONSISTENCY (NHẤT QUÁN VỀ DỮ LIỆU): đảm bảo tính toàn vẹn dữ liệu 
-- ISOLATION (CÔ LẬP): 
-- DURABILITY (BỀN VỮNG):

VD: viết 1 giao dịch để khi thêm sv vào 1 lớp thì đảm bảo số lượng sv 
của 1 lớp <= 70 và >=50 
alter  proc ThemSV
@Masv char(5),@Hosv nvarchar(50),@Tensv nvarchar(30), @Malop char(5)
as begin 
begin tran themsv
declare @dem int ;
select  @dem = count(*) from SINHVIEN where Malop =@Malop;
if not exists (select @Malop from SINHVIEN where Malop = @Malop ) 
and  ( @dem +1 < 50 or @dem +1  > 70) 
	begin
		rollback tran themsv
		print N'Huy them sinh vien'
	end
else
	begin
		INSERT INTO SINHVIEN(Masv, Hosv, Tensv, Malop) values (@Masv, @Hosv, @Tensv, @Malop);
		commit tran themsv
		print N'Them sinh vien thanh cong'
	end
end 
--thực thi 
EXEC ThemSV 'SV15',N'Triệu',N'My','TH1';
select * from SINHVIEN where Malop = 'TH1'



create table test (
	id int primary key,
	name char (10)
);
 
insert into test values (3,'C');